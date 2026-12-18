import 'dart:convert';
import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pinggan_app/data/database.dart';
import 'package:pinggan_app/data/food_queries.dart';
import 'package:pinggan_app/data/price_queries.dart';
import 'package:pinggan_app/data/seed/bundled_foods.dart';
import 'package:pinggan_app/domain/nutrition.dart';

void main() {
  late AppDatabase db;
  const day = '2026-11-20';

  setUp(() async {
    db = AppDatabase(NativeDatabase.memory());
    final data = jsonDecode(
      File('assets/data/starter_foods.json').readAsStringSync(),
    );
    await importBundledFoods(db, data as Map<String, dynamic>);
  });
  tearDown(() => db.close());

  Future<Food> labelFood(String name) => db.addLabelFood(
    name: name,
    values: const Per100g(kcal: 148, proteinG: 24, carbG: 2, fatG: 5),
  );

  group('search', () {
    test('finds foods by part of the name, ignoring case', () async {
      final hits = await db.searchFoods('CHICKEN');
      expect(
        hits.map((f) => f.name),
        contains('Chicken breast fillet (boneless, skinless)'),
      );
    });

    test('finds bundled foods by other names (item 13)', () async {
      // Chicken fillet is the boneless breast; Malay names work too.
      for (final q in ['chicken fillet', 'Isi Ayam', 'dada ayam']) {
        final hits = await db.searchFoods(q);
        expect(hits.map((f) => f.id), contains('usda:171077'), reason: q);
      }
      expect((await db.searchFoods('kangkung')).map((f) => f.name), [
        'Water spinach',
      ]);
      expect((await db.searchFoods('tenggiri')).map((f) => f.name), [
        'Spanish mackerel',
      ]);
    });

    test('recent foods match other names too', () async {
      final breast = (await db.foodById('usda:171077'))!;
      await db.logFood(
        food: breast,
        day: day,
        slot: MealSlot.lunch,
        grams: 100,
      );
      final hits = await db.searchFoods('isi ayam', filter: FoodFilter.recent);
      expect(hits.map((f) => f.id), ['usda:171077']);
    });

    test('the user\'s own foods come first (FR-LOG-11)', () async {
      await labelFood('Marinated chicken breast');
      final hits = await db.searchFoods('chicken');
      expect(hits.first.name, 'Marinated chicken breast');
      expect(hits.length, greaterThan(1));
    });

    test('My foods shows only the user\'s own foods', () async {
      await labelFood('Granola');
      final mine = await db.searchFoods('', filter: FoodFilter.myFoods);
      expect(mine.map((f) => f.name), ['Granola']);
    });

    test('also matches on brand', () async {
      await db.addLabelFood(
        name: 'Wholemeal bread',
        brand: 'Bakery Co',
        values: const Per100g(
          kcal: 253,
          proteinG: 10.9,
          carbG: 42.2,
          fatG: 4.1,
        ),
      );
      expect((await db.searchFoods('bakery')).single.brand, 'Bakery Co');
    });

    test('% and _ in a search are plain characters, not wildcards', () async {
      expect((await db.searchFoods('%')).map((f) => f.name), [
        'Minced beef (85% lean)',
        'Minced beef (95% lean)',
      ]);
      expect(await db.searchFoods('_'), isEmpty);
    });
  });

  group('logging', () {
    Future<Food> breast() async => (await db.foodById('usda:171077'))!;

    test('logs a food with its nutrition saved on the entry', () async {
      await db.logFood(
        food: await breast(),
        day: day,
        slot: MealSlot.dinner,
        grams: 200,
      );
      final entry = (await db.watchEntriesForDay(day).first).single;
      expect(entry.kcal, closeTo(240, 1e-6));
      expect(entry.proteinG, closeTo(45, 1e-6));
      expect(entry.name, 'Chicken breast fillet (boneless, skinless)');
    });

    test('cooked weight is logged through the yield factor', () async {
      await db.logFood(
        food: await breast(),
        day: day,
        slot: MealSlot.dinner,
        grams: 145,
        cooked: true,
      );
      final entry = (await db.watchEntriesForDay(day).first).single;
      expect(entry.isCooked, isTrue);
      expect(entry.kcal, closeTo(240, 0.2));
    });

    test('edit, duplicate and delete (FR-LOG-8)', () async {
      await db.logFood(
        food: await breast(),
        day: day,
        slot: MealSlot.lunch,
        grams: 100,
      );
      var entry = (await db.watchEntriesForDay(day).first).single;

      await db.updateEntryAmount(entry, grams: 300, cooked: false);
      entry = (await db.watchEntriesForDay(day).first).single;
      expect(entry.kcal, closeTo(360, 1e-6));

      await db.duplicateEntry(entry);
      expect(await db.watchEntriesForDay(day).first, hasLength(2));

      await db.deleteEntries([entry.id]);
      final left = await db.watchEntriesForDay(day).first;
      expect(left, hasLength(1));
      expect(left.single.id, isNot(entry.id));
    });

    test('recent foods are newest first, without repeats', () async {
      final egg = (await db.foodById('usda:171287'))!;
      await db.logFood(
        food: await breast(),
        day: day,
        slot: MealSlot.lunch,
        grams: 100,
      );
      await Future<void>.delayed(const Duration(milliseconds: 5));
      await db.logFood(food: egg, day: day, slot: MealSlot.lunch, grams: 50);
      await Future<void>.delayed(const Duration(milliseconds: 5));
      await db.logFood(food: egg, day: day, slot: MealSlot.dinner, grams: 50);

      final recent = await db.searchFoods('', filter: FoodFilter.recent);
      expect(recent.map((f) => f.id), ['usda:171287', 'usda:171077']);
    });
  });

  group('quick-add (item 18)', () {
    test('the last amount logged, newest first, skipping deleted', () async {
      final egg = (await db.foodById('usda:171287'))!;
      expect(await db.lastLogFor(egg.id), isNull);

      await db.logFood(food: egg, day: day, slot: MealSlot.lunch, grams: 50);
      await Future<void>.delayed(const Duration(milliseconds: 5));
      final id = await db.logFood(
        food: egg,
        day: day,
        slot: MealSlot.dinner,
        grams: 100,
      );
      expect((await db.lastLogFor(egg.id))?.grams, 100);

      // Undo deletes the new entry: the amount before it is used again.
      await db.deleteEntries([id]);
      expect((await db.lastLogFor(egg.id))?.grams, 50);
    });
  });

  group('best value (item 18)', () {
    Future<Food> priced(String name, double protein, double rmPerKg) async {
      final f = await db.addLabelFood(
        name: name,
        values: Per100g(kcal: 150, proteinG: protein, carbG: 5, fatG: 5),
        packGrams: 1000,
        priceRm: rmPerKg,
      );
      return f;
    }

    test('priced protein sources, best first, filtered by search', () async {
      await priced('Test tofu', 12, 8); // 15 g per RM
      await priced('Test fish', 20, 20); // 10 g per RM
      await priced('Test bun', 2, 1); // 5% protein: not a protein source
      final values = await db.foodValues(await db.loadPriceBook());

      final all = await db.bestValueFoods(values, query: 'test');
      expect(all.map((f) => f.name), ['Test tofu', 'Test fish']);
      final fish = await db.bestValueFoods(values, query: 'fish');
      expect(fish.map((f) => f.name), ['Test fish']);
    });

    test('a deleted food is left out', () async {
      final tofu = await priced('Test tofu', 12, 8);
      await db.deleteMyFood(tofu.id);
      final values = await db.foodValues(await db.loadPriceBook());
      expect(await db.bestValueFoods(values, query: 'test'), isEmpty);
    });
  });

  test('saved meals re-log all their items (FR-LOG-7)', () async {
    final egg = (await db.foodById('usda:171287'))!;
    final oats = (await db.foodById('usda:173904'))!;
    await db.logFood(food: egg, day: day, slot: MealSlot.breakfast, grams: 150);
    await db.logFood(food: oats, day: day, slot: MealSlot.breakfast, grams: 60);
    await db.saveAsMeal(
      'Usual breakfast',
      await db.watchEntriesForDay(day).first,
    );

    final saved = (await db.savedMealsWithItems()).single;
    expect(saved.meal.name, 'Usual breakfast');
    expect(saved.items, hasLength(2));

    await db.logSavedMeal(saved, day: '2026-11-21', slot: MealSlot.breakfast);
    final next = await db.watchEntriesForDay('2026-11-21').first;
    expect(next, hasLength(2));
    expect(next.every((e) => e.inputMethod == InputMethod.savedMeal), isTrue);
  });

  test('a label food keeps its serving and price (FR-LOG-10)', () async {
    final food = await db.addLabelFood(
      name: 'Wholemeal bread',
      values: const Per100g(kcal: 253, proteinG: 10.9, carbG: 42.2, fatG: 4.1),
      servingName: '1 slice',
      servingGrams: 32,
      packGrams: 400,
      priceRm: 4.20,
    );
    expect(food.source, FoodSource.custom);
    expect((await db.servingsFor(food.id)).single.grams, 32);
    final price = (await db.priceOverrideFor(food.id))!;
    expect(
      pricePer100g(packGrams: price.unitGrams, priceRm: price.priceRm),
      closeTo(1.05, 1e-9),
    );
  });
  group('dishes eaten out', () {
    const plate = Macros(kcal: 600, proteinG: 30, carbG: 70, fatG: 22);

    test('a dish gets Small, Regular and Large portions', () async {
      final dish = await db.addDish(name: 'Chicken rice', plate: plate);
      expect(dish.kind, FoodKind.dish);
      expect(dish.source, FoodSource.custom);
      expect(dish.macrosEstimated, isFalse);
      final m = macrosFor(dish, grams: dishPlateGrams);
      expect(m.kcal, closeTo(600, 1e-9));
      expect(m.proteinG, closeTo(30, 1e-9));
      expect(
        [for (final s in await db.servingsFor(dish.id)) (s.name, s.grams)],
        [('Small', 300.0), ('Regular', 400.0), ('Large', 560.0)],
      );
    });

    test('on its own, a dish costs what was paid, and remembers it', () async {
      final dish = await db.addDish(
        name: 'Nasi lemak ayam',
        plate: plate,
        estimated: true,
      );
      await db.logDishEatenOut(
        dish: dish,
        day: day,
        slot: MealSlot.lunch,
        grams: 560,
        priceRm: 12.5,
      );
      final [entry] = await db.watchEntriesForDay(day).first;
      expect(entry.costRm, 12.5);
      expect(entry.priceLevel, PriceLevel.personal);
      expect(entry.kcal, closeTo(600 * 1.4, 1e-9));
      expect(await db.paymentFor(day, MealSlot.lunch), isNull);

      final last = (await db.loadPriceBook()).quoteFor(dish)!;
      expect(last.rm, 12.5);
      expect((await db.foodById(dish.id))!.macrosEstimated, isTrue);
    });

    test('in a meal with a price paid, the price adds to it', () async {
      final eggs = (await db.foodById('usda:171287'))!;
      await db.logFood(food: eggs, day: day, slot: MealSlot.dinner, grams: 100);
      await db.setMealPrice(day, MealSlot.dinner, 3);
      final dish = await db.addDish(name: 'Teh tarik', plate: plate);
      await db.logDishEatenOut(
        dish: dish,
        day: day,
        slot: MealSlot.dinner,
        grams: dishPlateGrams,
        priceRm: 2,
      );
      expect((await db.paymentFor(day, MealSlot.dinner))!.priceRm, 5);
      final entries = await db.watchEntriesForDay(day).first;
      expect(entries, hasLength(2));
      expect(entries.fold(0.0, (a, e) => a + e.costRm!), closeTo(5, 1e-9));
      expect(
        entries.every((e) => e.priceLevel == PriceLevel.mealPrice),
        isTrue,
      );
    });

    test('My dishes: only dishes, most recently eaten first', () async {
      await labelFood('Granola');
      final a = await db.addDish(name: 'A dish', plate: plate);
      final b = await db.addDish(name: 'B dish', plate: plate);
      expect(
        [for (final d in await db.myDishes()) d.name],
        ['A dish', 'B dish'],
      );
      await db.logDishEatenOut(
        dish: b,
        day: day,
        slot: MealSlot.lunch,
        grams: dishPlateGrams,
        priceRm: 8,
      );
      expect(
        [for (final d in await db.myDishes()) d.name],
        ['B dish', 'A dish'],
      );
      expect(await db.watchDishIds().first, {a.id, b.id});
    });
  });
}
