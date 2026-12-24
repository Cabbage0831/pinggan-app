import 'package:clock/clock.dart';
import 'package:drift/drift.dart';

import '../domain/food_search.dart';
import '../domain/food_value.dart';
import '../domain/nutrition.dart';
import '../domain/pricing.dart';
import 'barcode_queries.dart';
import 'database.dart';
import 'meal_scan_queries.dart';
import 'price_queries.dart';

/// What the Log food filter chips show.
enum FoodFilter { all, myFoods, recent }

/// The amount a food was last logged at (Log Food's quick-add).
typedef LastLog = ({double grams, bool cooked});

/// A saved meal with its items, for one-tap re-logging (FR-LOG-7).
class SavedMealWithItems {
  const SavedMealWithItems(this.meal, this.items);
  final SavedMeal meal;
  final List<SavedMealItem> items;
}

extension FoodQueries on AppDatabase {
  /// Foods matching [query] by name, brand or other names (e.g. "isi
  /// ayam"), best match first and the user's own foods before bundled ones
  /// (FR-LOG-1, FR-LOG-11). Words can come in any order, in English or
  /// Malay, plural or with a small typo (item 15). An empty query lists
  /// everything in the filter.
  Future<List<Food>> searchFoods(
    String query, {
    FoodFilter filter = FoodFilter.all,
    int limit = 50,
  }) async =>
      (await searchFoodsRanked(query, filter: filter, limit: limit)).items;

  /// [searchFoods] with how it matched: `closest` is true when no food
  /// matched every word, so the list holds the nearest foods instead.
  Future<FoodSearchResult<Food>> searchFoodsRanked(
    String query, {
    FoodFilter filter = FoodFilter.all,
    int limit = 50,
  }) async {
    if (filter == FoodFilter.recent) {
      return FoodSearchResult([
        for (final f in await recentFoods(query: query, limit: limit))
          FoodMatch(f, 1),
      ]);
    }

    final q = query.trim();
    final own = foods.source.equalsValue(FoodSource.custom);
    final select = this.select(foods)
      ..where((f) {
        var w = f.deleted.equals(false);
        if (filter == FoodFilter.myFoods) w &= own;
        return w;
      })
      ..orderBy([
        (f) => OrderingTerm.desc(own),
        (f) => OrderingTerm.asc(f.name),
      ]);
    if (q.isEmpty) {
      select.limit(limit);
      return FoodSearchResult([
        for (final f in await select.get()) FoodMatch(f, 1),
      ]);
    }
    // A few hundred foods at most, so they are ranked in Dart.
    return rankFoods(
      await select.get(),
      q,
      text: searchableFood,
      own: (f) => f.source == FoodSource.custom,
      limit: limit,
    );
  }

  /// Foods logged most recently, newest first.
  Future<List<Food>> recentFoods({String query = '', int limit = 30}) async {
    final rows =
        await (select(mealEntries)
              ..where((e) => e.deleted.equals(false) & e.foodId.isNotNull())
              ..orderBy([(e) => OrderingTerm.desc(e.createdAt)])
              ..limit(300))
            .get();
    final ids = <String>[];
    for (final r in rows) {
      if (!ids.contains(r.foodId)) ids.add(r.foodId!);
    }
    if (ids.isEmpty) return const [];
    final byId = {
      for (final f in await (select(
        foods,
      )..where((f) => f.id.isIn(ids) & f.deleted.equals(false))).get())
        f.id: f,
    };
    final q = query.trim();
    final matches = foodMatcher(q);
    return [
      for (final id in ids)
        if (byId[id] case final f? when q.isEmpty || matches(f)) f,
    ].take(limit).toList();
  }

  Future<List<FoodServing>> servingsFor(String foodId) =>
      (select(foodServings)
            ..where((s) => s.foodId.equals(foodId))
            ..orderBy([(s) => OrderingTerm.asc(s.grams)]))
          .get();

  Future<Food?> foodById(String id) =>
      (select(foods)..where((f) => f.id.equals(id))).getSingleOrNull();

  /// The user's standing price for a food, if any (FR-COST-8).
  Future<PriceOverride?> priceOverrideFor(String foodId) =>
      (select(priceOverrides)
            ..where((p) => p.foodId.equals(foodId) & p.deleted.equals(false)))
          .getSingleOrNull();

  Stream<List<MealEntry>> watchEntriesForDay(String day) =>
      (select(mealEntries)
            ..where((e) => e.date.equals(day) & e.deleted.equals(false))
            ..orderBy([(e) => OrderingTerm.asc(e.createdAt)]))
          .watch();

  /// Entries from [from] to [to], both 'YYYY-MM-DD' and included.
  Stream<List<MealEntry>> watchEntriesBetween(String from, String to) =>
      (select(mealEntries)..where(
            (e) => e.date.isBetweenValues(from, to) & e.deleted.equals(false),
          ))
          .watch();

  /// Logs [grams] of [food], saving its nutrition and cost as they are now
  /// (FR-COST-2, 3). Pass [book] when logging several foods at once.
  /// Returns the new entry's ID, e.g. for Undo.
  Future<String> logFood({
    required Food food,
    required String day,
    required MealSlot slot,
    required double grams,
    bool cooked = false,
    InputMethod inputMethod = InputMethod.manual,
    PriceBook? book,
  }) => transaction(() async {
    final m = macrosFor(food, grams: grams, cooked: cooked);
    final cost = costColumns(
      book ?? await loadPriceBook(),
      food,
      grams: grams,
      cooked: cooked,
    );
    final entry = await into(mealEntries).insertReturning(
      MealEntriesCompanion.insert(
        date: day,
        slot: slot,
        foodId: Value(food.id),
        name: food.name,
        grams: grams,
        isCooked: Value(cooked && food.cookedYieldFactor != null),
        kcal: m.kcal,
        proteinG: m.proteinG,
        carbG: m.carbG,
        fatG: m.fatG,
        costRm: cost.costRm,
        priceLevel: cost.priceLevel,
        priceDate: cost.priceDate,
        inputMethod: Value(inputMethod),
        // Set here, not by SQLite's clock, which only keeps whole seconds.
        createdAt: Value(clock.now()),
      ),
    );
    // A meal eaten out shares its price with the new item (FR-COST-14).
    await refreshSlotCosts(day, slot);
    return entry.id;
  });

  /// The amount the food was last logged at, for Log Food's quick-add, or
  /// null when it was never logged (or every entry was deleted).
  Future<LastLog?> lastLogFor(String foodId) async {
    final e =
        await (select(mealEntries)
              ..where((e) => e.foodId.equals(foodId) & e.deleted.equals(false))
              ..orderBy([(e) => OrderingTerm.desc(e.createdAt)])
              ..limit(1))
            .getSingleOrNull();
    return e == null ? null : (grams: e.grams, cooked: e.isCooked);
  }

  /// Grams of protein per ringgit for every food, priced with [book]
  /// (Log Food's Good Value pill and Best Value list).
  Future<FoodValues> foodValues(PriceBook book) async => FoodValues.from(
    await (select(foods)..where((f) => f.deleted.equals(false))).get(),
    book,
  );

  /// Priced protein sources matching [query], best value first (the Best
  /// Value chip).
  Future<List<Food>> bestValueFoods(
    FoodValues values, {
    String query = '',
    int limit = 50,
  }) async {
    final q = query.trim();
    final matches = foodMatcher(q);
    final all = await (select(
      foods,
    )..where((f) => f.deleted.equals(false))).get();
    return values
        .bestFirst([
          for (final f in all)
            if (q.isEmpty || matches(f)) f,
        ])
        .take(limit)
        .toList();
  }

  /// Changes an entry's amount (FR-LOG-8), recomputed from its food. An
  /// item priced by hand keeps its price per raw gram, so switching between
  /// raw and cooked weights doesn't change what the food cost.
  Future<void> updateEntryAmount(
    MealEntry entry, {
    required double grams,
    required bool cooked,
  }) => transaction(() async {
    final food = entry.foodId == null ? null : await foodById(entry.foodId!);
    if (food == null) return;
    final m = macrosFor(food, grams: grams, cooked: cooked);
    final cost =
        entry.priceLevel == PriceLevel.personal &&
            entry.costRm != null &&
            entry.costMethod == CostMethod.ingredients
        ? MealEntriesCompanion(
            costRm: Value(
              roundSen(
                entry.costRm! *
                    rawGrams(
                      grams: grams,
                      cooked: cooked,
                      cookedYieldFactor: food.cookedYieldFactor,
                    ) /
                    rawGrams(
                      grams: entry.grams,
                      cooked: entry.isCooked,
                      cookedYieldFactor: food.cookedYieldFactor,
                    ),
              ),
            ),
          )
        : costColumns(
            await loadPriceBook(),
            food,
            grams: grams,
            cooked: cooked,
          );
    await (update(mealEntries)..where((e) => e.id.equals(entry.id))).write(
      cost.copyWith(
        grams: Value(grams),
        isCooked: Value(cooked && food.cookedYieldFactor != null),
        kcal: Value(m.kcal),
        proteinG: Value(m.proteinG),
        carbG: Value(m.carbG),
        fatG: Value(m.fatG),
        updatedAt: Value(clock.now()),
      ),
    );
    await refreshSlotCosts(entry.date, entry.slot);
  });

  /// Copies an entry, by default into the same day and slot (FR-LOG-8).
  Future<void> duplicateEntry(MealEntry entry, {String? day, MealSlot? slot}) =>
      transaction(() async {
        final toDay = day ?? entry.date;
        final toSlot = slot ?? entry.slot;
        await into(mealEntries).insert(
          entry
              .toCompanion(false)
              .copyWith(
                id: const Value.absent(),
                date: Value(toDay),
                slot: Value(toSlot),
                createdAt: Value(clock.now()),
                updatedAt: Value(clock.now()),
              ),
        );
        await refreshSlotCosts(toDay, toSlot);
      });

  /// Moves entries to another day and/or meal. Both meals' costs are
  /// worked out again (a price paid is shared over what's left in it).
  Future<void> moveEntries(
    Iterable<String> ids, {
    required String day,
    required MealSlot slot,
  }) => transaction(() async {
    final moving = await (select(
      mealEntries,
    )..where((e) => e.id.isIn(ids))).get();
    await (update(mealEntries)..where((e) => e.id.isIn(ids))).write(
      MealEntriesCompanion(
        date: Value(day),
        slot: Value(slot),
        updatedAt: Value(clock.now()),
      ),
    );
    // A food that shared its old meal's price paid is costed from its own
    // price again; the new meal's price paid, if any, takes over below.
    final book = await loadPriceBook();
    for (final e in moving.where((e) => e.mealPaymentId != null)) {
      final food = e.foodId == null ? null : await foodById(e.foodId!);
      await (update(mealEntries)..where((x) => x.id.equals(e.id))).write(
        food == null
            ? const MealEntriesCompanion(
                costRm: Value(null),
                priceLevel: Value(null),
                priceDate: Value(null),
                mealPaymentId: Value(null),
              )
            : costColumns(book, food, grams: e.grams, cooked: e.isCooked),
      );
    }
    for (final (d, s) in {
      for (final e in moving) (e.date, e.slot),
      (day, slot),
    }) {
      await refreshAfterItemsLeft(d, s);
    }
  });

  /// Deletes a food the user added (FR-LOG-11) and their price for it.
  /// Meals already logged with it keep their numbers: entries store their
  /// own kcal, macros and cost. Saved meals skip deleted foods.
  Future<void> deleteMyFood(String id) => transaction(() async {
    final now = clock.now();
    await (update(foods)..where(
          (f) => f.id.equals(id) & f.source.equalsValue(FoodSource.custom),
        ))
        .write(
          FoodsCompanion(deleted: const Value(true), updatedAt: Value(now)),
        );
    await (update(priceOverrides)..where((o) => o.foodId.equals(id))).write(
      PriceOverridesCompanion(
        deleted: const Value(true),
        updatedAt: Value(now),
      ),
    );
  });

  /// Marks entries deleted, kept as tombstones for sync (FR-SYNC-3).
  Future<void> deleteEntries(Iterable<String> ids) => transaction(() async {
    final gone = await (select(
      mealEntries,
    )..where((e) => e.id.isIn(ids))).get();
    await (update(mealEntries)..where((e) => e.id.isIn(ids))).write(
      MealEntriesCompanion(
        deleted: const Value(true),
        updatedAt: Value(clock.now()),
      ),
    );
    for (final (day, slot) in {for (final e in gone) (e.date, e.slot)}) {
      await refreshAfterItemsLeft(day, slot);
    }
    // A deleted scan no longer counts in its dish's average (Snap Meal).
    for (final id in {
      for (final e in gone)
        if (e.inputMethod == InputMethod.photo && e.foodId != null) e.foodId!,
    }) {
      await refreshDishFromScans(id);
    }
  });

  /// Saves food entries as a named meal (FR-LOG-7). Recipe entries are skipped.
  Future<void> saveAsMeal(String name, List<MealEntry> entries) =>
      transaction(() async {
        final meal = await into(savedMeals)
            .insertReturning(SavedMealsCompanion.insert(name: name));
        for (final e in entries.where((e) => e.foodId != null)) {
          await into(savedMealItems).insert(
            SavedMealItemsCompanion.insert(
              savedMealId: meal.id,
              foodId: Value(e.foodId),
              grams: e.grams,
              isCooked: Value(e.isCooked),
            ),
          );
        }
      });

  Future<List<SavedMealWithItems>> savedMealsWithItems({
    String query = '',
  }) async {
    final q = query.trim().toLowerCase();
    final meals =
        await (select(savedMeals)
              ..where((m) => m.deleted.equals(false))
              ..orderBy([(m) => OrderingTerm.asc(m.name)]))
            .get();
    final result = <SavedMealWithItems>[];
    for (final m in meals.where(
      (m) => q.isEmpty || m.name.toLowerCase().contains(q),
    )) {
      final items = await (select(
        savedMealItems,
      )..where((i) => i.savedMealId.equals(m.id))).get();
      result.add(SavedMealWithItems(m, items));
    }
    return result;
  }

  /// Logs every item of a saved meal at today's food values (FR-LOG-7).
  Future<void> logSavedMeal(
    SavedMealWithItems meal, {
    required String day,
    required MealSlot slot,
  }) => transaction(() async {
    final book = await loadPriceBook(); // today's prices (FR-COST-6)
    for (final item in meal.items) {
      final food = item.foodId == null ? null : await foodById(item.foodId!);
      if (food == null || food.deleted) continue;
      await logFood(
        food: food,
        day: day,
        slot: slot,
        grams: item.grams,
        cooked: item.isCooked,
        inputMethod: InputMethod.savedMeal,
        book: book,
      );
    }
  });

  /// Saves a packaged food copied from its label (FR-LOG-10), with its
  /// serving and, when given, the price paid as a standing price and the
  /// [barcode] that opens it from then on.
  Future<Food> addLabelFood({
    required String name,
    String? brand,
    required Per100g values,
    String? servingName,
    double? servingGrams,
    double? packGrams,
    double? priceRm,
    String? barcode,
  }) => transaction(() async {
    final food = await into(foods).insertReturning(
      FoodsCompanion.insert(
        name: name,
        brand: Value(brand),
        source: FoodSource.custom,
        kind: FoodKind.packaged,
        kcal100g: values.kcal,
        protein100g: values.proteinG,
        carb100g: values.carbG,
        fat100g: values.fatG,
        sugar100g: Value(values.sugarG),
        fibre100g: Value(values.fibreG),
        sodiumMg100g: Value(values.sodiumMg),
      ),
    );
    if (servingName != null && servingName.isNotEmpty && servingGrams != null) {
      await into(foodServings).insert(
        FoodServingsCompanion.insert(
          foodId: food.id,
          name: servingName,
          grams: servingGrams,
        ),
      );
    }
    if (barcode != null) await linkBarcode(barcode, food.id);
    if (packGrams != null && priceRm != null) {
      await into(priceOverrides).insertOnConflictUpdate(
        PriceOverridesCompanion.insert(
          foodId: food.id,
          priceRm: priceRm,
          unitGrams: packGrams,
          deleted: const Value(false),
          updatedAt: Value(clock.now()),
        ),
      );
    }
    return food;
  });

  /// Saves a dish eaten out from a whole plate's totals, with Small,
  /// Regular and Large portions (FR-COST-13).
  Future<Food> addDish({
    required String name,
    required Macros plate,
    bool estimated = false,
  }) => transaction(() async {
    final v = dishPer100g(plate);
    final food = await into(foods).insertReturning(
      FoodsCompanion.insert(
        name: name,
        source: FoodSource.custom,
        kind: FoodKind.dish,
        kcal100g: v.kcal,
        protein100g: v.proteinG,
        carb100g: v.carbG,
        fat100g: v.fatG,
        macrosEstimated: Value(estimated),
      ),
    );
    for (final (portion, share) in dishPortions) {
      await into(foodServings).insert(
        FoodServingsCompanion.insert(
          foodId: food.id,
          name: portion,
          grams: share * dishPlateGrams,
        ),
      );
    }
    return food;
  });

  /// The user's dishes eaten out, most recently logged first.
  Future<List<Food>> myDishes() async {
    final dishes =
        await (select(foods)
              ..where(
                (f) =>
                    f.kind.equalsValue(FoodKind.dish) &
                    f.source.equalsValue(FoodSource.custom) &
                    f.deleted.equals(false),
              )
              ..orderBy([(f) => OrderingTerm.asc(f.name)]))
            .get();
    final recent = [for (final f in await recentFoods(limit: 300)) f.id];
    int rank(Food f) {
      final i = recent.indexOf(f.id);
      return i < 0 ? recent.length : i;
    }

    return dishes..sort((a, b) => rank(a).compareTo(rank(b)));
  }

  /// IDs of all dishes, so their entries can show a portion, not grams.
  Stream<Set<String>> watchDishIds() =>
      (selectOnly(foods)
            ..addColumns([foods.id])
            ..where(foods.kind.equalsValue(FoodKind.dish)))
          .watch()
          .map((rows) => {for (final r in rows) r.read(foods.id)!});

  /// Logs [grams] of a dish bought for [priceRm], which becomes the dish's
  /// price next time. On its own the dish costs what was paid; in a meal
  /// that already has a price paid, the price is added to it and the
  /// total shared by calories (FR-COST-13, 14).
  Future<void> logDishEatenOut({
    required Food dish,
    required String day,
    required MealSlot slot,
    required double grams,
    required double priceRm,
  }) => transaction(() async {
    await setPersonalPrice(dish.id, priceRm: priceRm, unitGrams: grams);
    final paid = await paymentFor(day, slot);
    await logFood(food: dish, day: day, slot: slot, grams: grams);
    if (paid != null) await setMealPrice(day, slot, paid.priceRm + priceRm);
  });
}

/// Whether a food matches every word of the search [q], as
/// [FoodQueries.searchFoods] does. Build it once per search.
bool Function(Food) foodMatcher(String q) =>
    fullMatcher(q, text: searchableFood);

/// The text of [food] that search looks at.
SearchableFood searchableFood(Food food) => SearchableFood(
  name: food.name,
  brand: food.brand,
  searchNames: food.searchNames,
);

/// Longest food name, brand and serving name the foods and food_servings
/// tables accept, for forms to check before saving.
const maxFoodNameLength = 120;
const maxBrandLength = 60;
const maxServingNameLength = 60;
