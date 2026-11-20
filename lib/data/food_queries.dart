import 'package:drift/drift.dart';

import '../domain/nutrition.dart';
import 'database.dart';

/// What the Log food filter chips show.
enum FoodFilter { all, myFoods, recent }

/// A saved meal with its items, for one-tap re-logging (FR-LOG-7).
class SavedMealWithItems {
  const SavedMealWithItems(this.meal, this.items);
  final SavedMeal meal;
  final List<SavedMealItem> items;
}

extension FoodQueries on AppDatabase {
  /// Foods matching [query] by name or brand; the user's own foods first
  /// (FR-LOG-1, FR-LOG-11). An empty query lists everything in the filter.
  Future<List<Food>> searchFoods(
    String query, {
    FoodFilter filter = FoodFilter.all,
    int limit = 50,
  }) async {
    if (filter == FoodFilter.recent) {
      return recentFoods(query: query, limit: limit);
    }

    final q = query.trim().toLowerCase();
    final own = foods.source.equalsValue(FoodSource.custom);
    // instr() matches plain text, so % and _ in a search aren't wildcards.
    Expression<bool> has(Expression<String> column) =>
        FunctionCallExpression<int>('instr', [
          column.lower(),
          Variable(q),
        ]).isBiggerThanValue(0);

    final select = this.select(foods)
      ..where((f) {
        var w = f.deleted.equals(false);
        if (q.isNotEmpty) w &= has(f.name) | has(f.brand);
        if (filter == FoodFilter.myFoods) w &= own;
        return w;
      })
      ..orderBy([
        (f) => OrderingTerm.desc(own),
        (f) => OrderingTerm.asc(f.name),
      ])
      ..limit(limit);
    return select.get();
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
    final q = query.trim().toLowerCase();
    return [
      for (final id in ids)
        if (byId[id] case final f?
            when q.isEmpty || f.name.toLowerCase().contains(q))
          f,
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

  /// Logs [grams] of [food], saving its nutrition as it is now.
  Future<void> logFood({
    required Food food,
    required String day,
    required MealSlot slot,
    required double grams,
    bool cooked = false,
    InputMethod inputMethod = InputMethod.manual,
  }) {
    final m = macrosFor(food, grams: grams, cooked: cooked);
    return into(mealEntries).insert(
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
        inputMethod: Value(inputMethod),
        // Set here, not by SQLite's clock, which only keeps whole seconds.
        createdAt: Value(DateTime.now()),
      ),
    );
  }

  /// Changes an entry's amount (FR-LOG-8), recomputed from its food.
  Future<void> updateEntryAmount(
    MealEntry entry, {
    required double grams,
    required bool cooked,
  }) async {
    final food = entry.foodId == null ? null : await foodById(entry.foodId!);
    if (food == null) return;
    final m = macrosFor(food, grams: grams, cooked: cooked);
    await (update(mealEntries)..where((e) => e.id.equals(entry.id))).write(
      MealEntriesCompanion(
        grams: Value(grams),
        isCooked: Value(cooked && food.cookedYieldFactor != null),
        kcal: Value(m.kcal),
        proteinG: Value(m.proteinG),
        carbG: Value(m.carbG),
        fatG: Value(m.fatG),
        updatedAt: Value(DateTime.now()),
      ),
    );
  }

  /// Copies an entry, by default into the same day and slot (FR-LOG-8).
  Future<void> duplicateEntry(MealEntry entry, {String? day, MealSlot? slot}) =>
      into(mealEntries).insert(
        entry
            .toCompanion(false)
            .copyWith(
              id: const Value.absent(),
              date: Value(day ?? entry.date),
              slot: Value(slot ?? entry.slot),
              createdAt: Value(DateTime.now()),
              updatedAt: Value(DateTime.now()),
            ),
      );

  /// Marks entries deleted, kept as tombstones for sync (FR-SYNC-3).
  Future<void> deleteEntries(Iterable<String> ids) =>
      (update(mealEntries)..where((e) => e.id.isIn(ids))).write(
        MealEntriesCompanion(
          deleted: const Value(true),
          updatedAt: Value(DateTime.now()),
        ),
      );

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
      );
    }
  });

  /// Saves a packaged food copied from its label (FR-LOG-10), with its
  /// serving and, when given, the price paid as a standing price.
  Future<Food> addLabelFood({
    required String name,
    String? brand,
    required Per100g values,
    String? servingName,
    double? servingGrams,
    double? packGrams,
    double? priceRm,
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
    if (packGrams != null && priceRm != null) {
      await into(priceOverrides).insertOnConflictUpdate(
        PriceOverridesCompanion.insert(
          foodId: food.id,
          priceRm: priceRm,
          unitGrams: packGrams,
        ),
      );
    }
    return food;
  });
}
