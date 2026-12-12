import 'dart:convert';
import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pinggan_app/data/database.dart';
import 'package:pinggan_app/data/food_queries.dart';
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

  test('imports the SG FoodID local foods, blanks left empty', () async {
    await importBundledFoods(db, data);
    final kembung = (await db.foodById('sgfoodid:F03010023'))!;
    expect(kembung.source, FoodSource.sgFoodId);
    expect(kembung.protein100g, 22.05);
    expect(kembung.sodiumMg100g, isNull);
    expect(kembung.ediblePortionPct, 50);
    final bilis = (await db.foodById('sgfoodid:F03010001'))!;
    expect(bilis.sodiumMg100g, 2219);
  });

  test('item 13: chicken fillet, English names and search names', () async {
    await importBundledFoods(db, data);
    final breast = (await db.foodById('usda:171077'))!;
    expect(breast.name, 'Chicken breast fillet (boneless, skinless)');
    expect(breast.searchNames, contains('chicken fillet'));
    final foods = await db.select(db.foods).get();
    // Every bundled food can be found by another name, and the names are
    // English (Malay names are search names now).
    expect(foods.where((f) => f.searchNames == null), isEmpty);
    for (final malay in ['Kangkung', 'Bihun', 'Ikan', 'Mee kuning', 'Sawi']) {
      expect(
        foods.where((f) => f.name.startsWith(malay)),
        isEmpty,
        reason: malay,
      );
    }
    // New SG FoodID foods, per 100 g of flesh, with the edible share.
    final rambutan = (await db.foodById('sgfoodid:F04010036'))!;
    expect(rambutan.kcal100g, 59);
    expect(rambutan.ediblePortionPct, 48);
    // Wings are priced bone-in: 57% of the weight bought is eaten.
    final wings = (await db.foodById('usda:172390'))!;
    expect(wings.ediblePortionPct, 57);
    final map = await (db.select(
      db.foodPriceMaps,
    )..where((m) => m.foodId.equals('usda:172390'))).getSingle();
    expect(map.itemCode, 1804);
  });

  test(
    'item 15: 150+ more foods, incl. pork, local drinks and servings',
    () async {
      await importBundledFoods(db, data);
      final foods = await db.select(db.foods).get();
      expect(foods.length, greaterThanOrEqualTo(278));
      final names = foods.map((f) => f.name).toSet();
      for (final name in [
        'Pork belly',
        'Teh tarik',
        'Kopi O (coffee with sugar)',
        'Milo (iced)',
        '100 Plus (isotonic drink)',
        'Chocolate malt drink powder',
        'Kaya',
      ]) {
        expect(names, contains(name));
      }
      // Drinks are per 100 ml (taken as 100 g) and come with cup sizes.
      final tehTarik = (await db.foodById('sgfoodid:D09020075'))!;
      expect(tehTarik.kcal100g, 48);
      expect(tehTarik.searchNames, contains('teh'));
      final cups = await (db.select(
        db.foodServings,
      )..where((s) => s.foodId.equals('sgfoodid:D09020075'))).get();
      expect(
        cups.map((s) => (s.name, s.grams)),
        contains(('1 small cup (150 ml)', 150.0)),
      );
      // A can of cola is typed in grams, not scaled from a 1 fl oz portion.
      final cola = await (db.select(
        db.foodServings,
      )..where((s) => s.foodId.equals('usda:174852'))).get();
      expect(cola.single.grams, 340);
      // Packaged sauces and spreads are priced from PriceCatcher.
      final kaya = await (db.select(
        db.foodPriceMaps,
      )..where((m) => m.foodId.equals('sgfoodid:F10010007'))).getSingle();
      expect(kaya.itemCode, 202);
    },
  );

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

  test(
    'as-bought foods are scaled by their edible share and priced per unit',
    () async {
      await importBundledFoods(db, data);
      final fillet = (await (db.select(
        db.foods,
      )..where((f) => f.id.equals('usda:175176'))).getSingle());
      final whole = (await (db.select(
        db.foods,
      )..where((f) => f.id.equals('usda:175176:as-bought'))).getSingle());
      // FAO FTP 309: tilapia is 37% edible flesh.
      expect(fillet.ediblePortionPct, 37);
      expect(whole.ediblePortionPct, 100);
      expect(whole.kcal100g, closeTo(fillet.kcal100g * 0.37, 0.01));

      final maps = await db.select(db.foodPriceMaps).get();
      expect(maps, hasLength((data['priceMap'] as List).length));
      final eggs = maps.singleWhere((m) => m.foodId == 'usda:171287');
      expect(eggs.itemCode, 1110); // TELUR AYAM GRED B, 30 eggs
      expect(eggs.gramsPerUnit, 1875);
      expect(
        maps.where((m) => m.itemCode == 1921).map((m) => m.foodId).toSet(),
        {'usda:175176', 'usda:175176:as-bought'},
      );
    },
  );
}
