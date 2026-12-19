import 'package:clock/clock.dart';
import 'package:drift/drift.dart';

import '../domain/meal_scan.dart';
import '../domain/nutrition.dart';
import 'database.dart';
import 'food_queries.dart';
import 'meal_photos.dart';
import 'price_queries.dart';
import 'queries.dart';
import 'settings_queries.dart';

/// AppMeta key for "Auto-delete meal photos": the number of days to keep
/// them ("30" or "90"), or no row for Off (the default). A user setting, so
/// it goes in backups.
const photoAutoDeleteKey = 'meal_photo_auto_delete';

/// The choices offered in Settings; null is Off.
const photoAutoDeleteChoices = <int?>[null, 30, 90];

/// Snap Meal (roadmap item 11): meals logged from a photo, Gemini's
/// estimate, saved as a dish.
extension MealScanQueries on AppDatabase {
  Stream<int?> watchPhotoAutoDeleteDays() =>
      watchMeta(photoAutoDeleteKey).map((v) => int.tryParse(v ?? ''));

  Future<int?> readPhotoAutoDeleteDays() async =>
      int.tryParse(await readMeta(photoAutoDeleteKey) ?? '');

  Future<void> savePhotoAutoDeleteDays(int? days) =>
      writeMeta(photoAutoDeleteKey, days?.toString());

  /// Logs a scanned [plate] as a dish: [dish] when it's one of the user's
  /// dishes, else a new dish called [name]. The entry keeps this photo's
  /// own numbers; the dish becomes the average of all its scans (see
  /// [refreshDishFromScans]), and the entry's amount shows this plate
  /// against that average ("Regular", "1.2 plates").
  ///
  /// [priceRm] is what was paid when eating out; it becomes the dish's
  /// price, as in Ate Out. Without one the entry has no cost (a meal
  /// cooked at home), unless the meal already has a price paid to share.
  ///
  /// With [keepDish] false, a new dish is only used for this entry: it
  /// stays out of My Dishes, My Foods and search (stored as deleted, which
  /// keeps the entry's link to it).
  Future<Food> logScannedMeal({
    required String day,
    required MealSlot slot,
    required String name,
    required Macros plate,
    Food? dish,
    double? priceRm,
    String? photo,
    bool keepDish = true,
  }) => transaction(() async {
    if (plate.kcal <= 0 || plate.kcal > maxDishKcal) {
      throw ArgumentError.value(plate.kcal, 'kcal');
    }
    if (overfullPlate(plate)) throw ArgumentError.value(plate, 'plate');
    final paid = await paymentFor(day, slot);
    var food =
        dish ?? await addDish(name: name.trim(), plate: plate, estimated: true);
    final entry = await into(mealEntries).insertReturning(
      MealEntriesCompanion.insert(
        date: day,
        slot: slot,
        foodId: Value(food.id),
        name: food.name,
        grams: dishPlateGrams,
        kcal: plate.kcal,
        proteinG: plate.proteinG,
        carbG: plate.carbG,
        fatG: plate.fatG,
        inputMethod: const Value(InputMethod.photo),
        photo: Value(photo),
        createdAt: Value(clock.now()),
      ),
    );
    food = await refreshDishFromScans(food.id);

    final plateKcal = food.kcal100g * dishPlateGrams / 100;
    final grams = plateKcal > 0
        ? dishPlateGrams * plate.kcal / plateKcal
        : dishPlateGrams;
    var columns = MealEntriesCompanion(grams: Value(grams));
    if (priceRm != null) {
      await setPersonalPrice(food.id, priceRm: priceRm, unitGrams: grams);
      columns = costColumns(
        await loadPriceBook(),
        food,
        grams: grams,
        cooked: false,
      ).copyWith(grams: Value(grams));
    }
    await (update(
      mealEntries,
    )..where((e) => e.id.equals(entry.id))).write(columns);

    if (priceRm != null && paid != null) {
      await setMealPrice(day, slot, paid.priceRm + priceRm);
    } else {
      await refreshSlotCosts(day, slot);
    }
    if (dish == null && !keepDish) await deleteMyFood(food.id);
    return food;
  });

  /// Sets a dish's Regular plate to the average of its photo-logged
  /// entries, so a dish scanned on many days settles on a typical plate.
  /// Entries keep their own numbers. A dish with no scans is left as it is.
  Future<Food> refreshDishFromScans(String foodId) async {
    final scans =
        await (select(mealEntries)..where(
              (e) =>
                  e.foodId.equals(foodId) &
                  e.deleted.equals(false) &
                  e.inputMethod.equalsValue(InputMethod.photo),
            ))
            .get();
    if (scans.isNotEmpty) {
      final v = dishPer100g(
        averagePlate([
          for (final e in scans)
            Macros(
              kcal: e.kcal,
              proteinG: e.proteinG,
              carbG: e.carbG,
              fatG: e.fatG,
            ),
        ]),
      );
      await (update(foods)..where((f) => f.id.equals(foodId))).write(
        FoodsCompanion(
          kcal100g: Value(v.kcal),
          protein100g: Value(v.proteinG),
          carb100g: Value(v.carbG),
          fat100g: Value(v.fatG),
          macrosEstimated: const Value(true),
          updatedAt: Value(clock.now()),
        ),
      );
    }
    return (await foodById(foodId))!;
  }

  /// Photo file names that entries still use.
  Future<Set<String>> usedPhotos() async {
    final rows =
        await (selectOnly(mealEntries)
              ..addColumns([mealEntries.photo])
              ..where(
                mealEntries.photo.isNotNull() &
                    mealEntries.deleted.equals(false),
              ))
            .get();
    return {for (final r in rows) r.read(mealEntries.photo)!};
  }

  /// Run when the app opens: with auto-delete on, photos of meals older
  /// than the chosen days are removed; then any photo file no entry uses
  /// (its meal was deleted) goes too. Never throws.
  Future<void> tidyMealPhotos(MealPhotoStore store, {DateTime? now}) async {
    try {
      final days = await readPhotoAutoDeleteDays();
      if (days != null) {
        final today = now ?? clock.now();
        final cutoff = isoDay(
          DateTime(today.year, today.month, today.day - days),
        );
        await (update(mealEntries)..where(
              (e) => e.photo.isNotNull() & e.date.isSmallerThanValue(cutoff),
            ))
            .write(const MealEntriesCompanion(photo: Value(null)));
      }
      final used = await usedPhotos();
      for (final name in await store.names()) {
        if (!used.contains(name)) await store.delete(name);
      }
    } on Object catch (_) {
      // Tidying again next time is fine.
    }
  }
}
