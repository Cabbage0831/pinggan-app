import 'dart:typed_data';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pinggan_app/data/database.dart';
import 'package:pinggan_app/data/food_queries.dart';
import 'package:pinggan_app/data/meal_scan_queries.dart';
import 'package:pinggan_app/data/price_queries.dart';
import 'package:pinggan_app/domain/nutrition.dart';

import '../support/fake_meal_scan.dart';

void main() {
  late AppDatabase db;
  const day = '2026-12-12';
  const plate = Macros(kcal: 800, proteinG: 35, carbG: 90, fatG: 32);

  setUp(() => db = AppDatabase(NativeDatabase.memory()));
  tearDown(() => db.close());

  Future<List<MealEntry>> entries([String d = day]) =>
      db.watchEntriesForDay(d).first;

  test('a new scan saves a dish and logs this plate as it is', () async {
    final dish = await db.logScannedMeal(
      day: day,
      slot: MealSlot.lunch,
      name: ' Nasi lemak ',
      plate: plate,
      photo: 'abc.jpg',
    );
    expect(dish.name, 'Nasi lemak');
    expect(dish.kind, FoodKind.dish);
    expect(dish.macrosEstimated, isTrue);
    expect(macrosFor(dish, grams: dishPlateGrams).kcal, closeTo(800, 1e-9));

    final [e] = await entries();
    expect(e.foodId, dish.id);
    expect(e.kcal, 800);
    expect(e.proteinG, 35);
    expect(e.grams, closeTo(dishPlateGrams, 1e-9));
    expect(dishPortionName(e.grams), 'Regular');
    expect(e.inputMethod, InputMethod.photo);
    expect(e.photo, 'abc.jpg');
    // Home-cooked: no price.
    expect(e.costRm, isNull);
    expect(await db.myDishes(), hasLength(1));
  });

  test('the same dish again: each day keeps its own plate, the dish '
      'becomes the average', () async {
    final dish = await db.logScannedMeal(
      day: '2026-12-10',
      slot: MealSlot.lunch,
      name: 'Nasi lemak',
      plate: plate,
    );
    await db.logScannedMeal(
      day: day,
      slot: MealSlot.lunch,
      name: 'ignored',
      dish: dish,
      plate: const Macros(kcal: 1000, proteinG: 45, carbG: 110, fatG: 42),
    );
    final updated = (await db.foodById(dish.id))!;
    final regular = macrosFor(updated, grams: dishPlateGrams);
    expect(regular.kcal, closeTo(900, 1e-9));
    expect(regular.proteinG, closeTo(40, 1e-9));

    final [today] = await entries();
    expect(today.name, 'Nasi lemak');
    expect(today.kcal, 1000);
    expect(today.grams, closeTo(dishPlateGrams * 1000 / 900, 1e-9));
    final [first] = await entries('2026-12-10');
    expect(first.kcal, 800, reason: 'earlier days don\'t change');

    // Deleting a scan takes it out of the average.
    await db.deleteEntries([today.id]);
    expect(
      macrosFor((await db.foodById(dish.id))!, grams: dishPlateGrams).kcal,
      closeTo(800, 1e-9),
    );
  });

  test('not saved to My Dishes: logged, but kept out of the lists', () async {
    final dish = await db.logScannedMeal(
      day: day,
      slot: MealSlot.lunch,
      name: 'Birthday cake',
      plate: const Macros(kcal: 450, proteinG: 5, carbG: 55, fatG: 22),
      keepDish: false,
    );
    final [e] = await entries();
    expect(e.foodId, dish.id);
    expect(e.kcal, 450);
    expect(await db.myDishes(), isEmpty);
    expect(await db.searchFoods('cake'), isEmpty);
  });

  test('eaten out with a price: it becomes the dish\'s price', () async {
    final dish = await db.logScannedMeal(
      day: day,
      slot: MealSlot.dinner,
      name: 'Chicken rice',
      plate: const Macros(kcal: 600, proteinG: 30, carbG: 70, fatG: 22),
      priceRm: 9.5,
    );
    final [e] = await entries();
    expect(e.costRm, 9.5);
    expect(e.priceLevel, PriceLevel.personal);
    expect((await db.loadPriceBook()).quoteFor(dish)!.rm, 9.5);
  });

  test('in a meal with a price paid, the price adds to it', () async {
    final other = await db.addDish(name: 'Teh tarik', plate: plate);
    await db.logFood(
      food: other,
      day: day,
      slot: MealSlot.dinner,
      grams: dishPlateGrams,
    );
    await db.setMealPrice(day, MealSlot.dinner, 3);
    await db.logScannedMeal(
      day: day,
      slot: MealSlot.dinner,
      name: 'Roti canai',
      plate: const Macros(kcal: 300, proteinG: 6, carbG: 40, fatG: 12),
      priceRm: 2,
    );
    expect((await db.paymentFor(day, MealSlot.dinner))!.priceRm, 5);
  });

  test('refuses an impossible plate', () {
    expect(
      () => db.logScannedMeal(
        day: day,
        slot: MealSlot.lunch,
        name: 'Feast',
        plate: const Macros(kcal: 5000, proteinG: 0, carbG: 0, fatG: 0),
      ),
      throwsArgumentError,
    );
  });

  test(
    'refuses a plate with more carbs than fit on it, and logs nothing',
    () async {
      await expectLater(
        db.logScannedMeal(
          day: day,
          slot: MealSlot.lunch,
          name: 'Rice mountain',
          plate: const Macros(kcal: 2000, proteinG: 0, carbG: 450, fatG: 20),
        ),
        throwsArgumentError,
      );
      expect(await db.watchEntriesForDay(day).first, isEmpty);
    },
  );

  group('photos', () {
    late MemoryMealPhotoStore store;
    final bytes = Uint8List.fromList([1, 2, 3]);

    setUp(() => store = MemoryMealPhotoStore());

    Future<void> scanWithPhoto(String d, String photo) async {
      await store.save(photo, bytes);
      await db.logScannedMeal(
        day: d,
        slot: MealSlot.lunch,
        name: 'Laksa',
        plate: plate,
        photo: photo,
      );
    }

    test('auto-delete is off by default and keeps every photo', () async {
      expect(await db.readPhotoAutoDeleteDays(), isNull);
      await scanWithPhoto('2026-01-01', 'old.jpg');
      await db.tidyMealPhotos(store, now: DateTime(2026, 12, 12));
      expect(store.photos.keys, ['old.jpg']);
      expect((await entries('2026-01-01')).single.photo, 'old.jpg');
    });

    test('after 30 days: older photos go, the meals stay', () async {
      await scanWithPhoto('2026-11-01', 'old.jpg');
      await scanWithPhoto('2026-12-01', 'new.jpg');
      await db.savePhotoAutoDeleteDays(30);
      await db.tidyMealPhotos(store, now: DateTime(2026, 12, 12));
      expect(store.photos.keys, ['new.jpg']);
      final [old] = await entries('2026-11-01');
      expect(old.photo, isNull);
      expect(old.kcal, 800);
      await db.savePhotoAutoDeleteDays(null);
      expect(await db.readPhotoAutoDeleteDays(), isNull);
    });

    test('a deleted meal\'s photo is removed', () async {
      await scanWithPhoto(day, 'gone.jpg');
      await store.save('stray.jpg', bytes);
      await db.deleteEntries([(await entries()).single.id]);
      await db.tidyMealPhotos(store);
      expect(store.photos, isEmpty);
    });
  });
}
