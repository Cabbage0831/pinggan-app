import 'dart:convert';
import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pinggan_app/data/database.dart';
import 'package:pinggan_app/data/seed/bundled_foods.dart';

void main() {
  late AppDatabase db;
  late Map<String, dynamic> data;

  setUpAll(() {
    data = jsonDecode(
      File('assets/data/starter_foods.json').readAsStringSync(),
    ) as Map<String, dynamic>;
  });
  setUp(() => db = AppDatabase(NativeDatabase.memory()));
  tearDown(() => db.close());

  test('imports every bundled food with its USDA values', () async {
    expect(await importBundledFoods(db, data), isTrue);

    final foods = await db.select(db.foods).get();
    expect(foods, hasLength((data['foods'] as List).length));

    // USDA FDC 171077: raw chicken breast. SRS 6.3 uses 200 g of it.
    final breast = foods.singleWhere((f) => f.id == 'usda:171077');
    expect(breast.kcal100g, 120);
    expect(breast.protein100g, 22.5);
    expect(breast.foodGroup, FoodGroup.poultryEggs);
    expect(breast.cookedYieldFactor, closeTo(0.725, 0.001));
  });

  test('imports servings, e.g. a large egg is 50 g', () async {
    await importBundledFoods(db, data);
    final servings = await (db.select(
      db.foodServings,
    )..where((s) => s.foodId.equals('usda:171287'))).get();
    expect(
      servings.map((s) => (s.name, s.grams)),
      contains(('1 large egg', 50.0)),
    );
  });

  test('a second import of the same version does nothing', () async {
    await importBundledFoods(db, data);
    expect(await importBundledFoods(db, data), isFalse);
    expect(await db.select(db.foodServings).get(), isNotEmpty);
  });

  test(
    'a newer version updates values and leaves the user\'s own foods alone',
    () async {
      await db
          .into(db.foods)
          .insert(
            FoodsCompanion.insert(
              name: 'My granola',
              source: FoodSource.custom,
              kind: FoodKind.packaged,
              kcal100g: 450,
              protein100g: 10,
              carb100g: 60,
              fat100g: 18,
            ),
          );
      await importBundledFoods(db, data);

      final changed = jsonDecode(jsonEncode(data)) as Map<String, dynamic>;
      changed['version'] = (data['version'] as int) + 1;
      final egg = (changed['foods'] as List)
          .cast<Map<String, dynamic>>()
          .singleWhere((f) => f['id'] == 'usda:171287');
      egg['kcal100g'] = 144.0;
      expect(await importBundledFoods(db, changed), isTrue);

      final eggRow = await (db.select(
        db.foods,
      )..where((f) => f.id.equals('usda:171287'))).getSingle();
      expect(eggRow.kcal100g, 144.0);
      final mine = await (db.select(
        db.foods,
      )..where((f) => f.source.equalsValue(FoodSource.custom))).get();
      expect(mine.single.name, 'My granola');
    },
  );
}
