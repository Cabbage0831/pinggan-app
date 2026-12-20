import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:pinggan_app/data/database.dart';
import 'package:pinggan_app/domain/meal_planner.dart';
import 'package:pinggan_app/domain/pricing.dart';
import 'package:pinggan_app/domain/shopping.dart';

Food _food(
  String id,
  FoodGroup group, {
  double kcal = 150,
  double protein = 20,
  double edible = 100,
}) => Food(
  updatedAt: DateTime(2026),
  deleted: false,
  id: id,
  name: id,
  source: FoodSource.usda,
  kind: FoodKind.ingredient,
  foodGroup: group,
  kcal100g: kcal,
  protein100g: protein,
  carb100g: 0,
  fat100g: 0,
  ediblePortionPct: edible,
  macrosEstimated: false,
);

ShoppingLine _line(
  Food food,
  double grams, {
  PriceLevel level = PriceLevel.personal,
  double rm = 10,
  double unitGrams = 1000,
  String unitLabel = 'kg',
  String? area,
  bool packed = false,
}) => ShoppingLine(
  food: PlanFood(
    food: food,
    quote: PriceQuote(
      level: level,
      rm: rm,
      unitGrams: unitGrams,
      unitLabel: unitLabel,
      date: '2026-12-10',
      area: area,
      ediblePct: food.ediblePortionPct,
      packed: packed,
    ),
  ),
  grams: grams,
  cheaper: null,
);

void main() {
  final book = PriceBook(
    today: DateTime(2026, 12, 12),
    premiseCode: 10,
    premiseName: 'MY SHOP',
    nearbyShops: const [
      (code: 11, name: 'NEAR', km: 2.1),
      (code: 12, name: 'FURTHER', km: 6.4),
    ],
  );

  group('till roll', () {
    test('groups by where the price is from, in shopping order', () {
      final groups = tillRoll([
        _line(_food('median', FoodGroup.carbs), 100, level: PriceLevel.state),
        _line(
          _food('further', FoodGroup.carbs),
          100,
          level: PriceLevel.nearbyShop,
          area: 'FURTHER',
        ),
        _line(
          _food('near', FoodGroup.carbs),
          100,
          level: PriceLevel.nearbyShop,
          area: 'NEAR',
        ),
        _line(
          _food('shop', FoodGroup.carbs),
          100,
          level: PriceLevel.premise,
          area: 'MY SHOP',
        ),
        _line(_food('own', FoodGroup.carbs), 100),
        _line(
          _food('district', FoodGroup.carbs),
          100,
          level: PriceLevel.district,
        ),
      ], book);
      expect(
        [for (final g in groups) (g.kind, g.shop, g.km)],
        [
          (PriceSourceKind.yours, null, null),
          (PriceSourceKind.yourShop, 'MY SHOP', null),
          (PriceSourceKind.nearbyShop, 'NEAR', 2.1),
          (PriceSourceKind.nearbyShop, 'FURTHER', 6.4),
          (PriceSourceKind.median, null, null),
        ],
      );
      // District and state medians share one "any shop" group.
      expect(groups.last.lines.map((l) => l.food.id), ['median', 'district']);
    });

    test('inside a group: aisle order, then the biggest spend', () {
      final groups = tillRoll([
        _line(_food('banana', FoodGroup.fruit), 900),
        _line(_food('rice', FoodGroup.carbs), 100),
        _line(_food('tofu', FoodGroup.plantProtein), 100),
        _line(_food('chicken', FoodGroup.poultryEggs), 100),
        _line(_food('oats', FoodGroup.carbs), 500),
      ], book);
      expect(groups.single.lines.map((l) => l.food.id), [
        'chicken',
        'tofu',
        'oats',
        'rice',
        'banana',
      ]);
    });
  });

  group('at the till', () {
    test('your own price is weighed out: the till is the share', () {
      final l = _line(_food('soy', FoodGroup.plantProtein), 1050, rm: 9);
      expect(soldLoose(l.food.quote), isTrue);
      expect(tillRm(l), closeTo(l.rm, 1e-9));
      expect(tillRm(l), closeTo(9.45, 1e-9));
    });

    test('PriceCatcher per-kg items are weighed out too', () {
      final l = _line(
        _food('chicken', FoodGroup.poultryEggs, edible: 80),
        800,
        level: PriceLevel.district,
      );
      expect(tillRm(l), closeTo(l.rm, 1e-9));
    });

    test('packs are bought whole, bones and shells included', () {
      // 30 eggs (1,875 g) at RM 14.19; 88% edible, so 1,800 g eaten needs
      // 2,045 g as bought: two trays.
      final l = _line(
        _food('eggs', FoodGroup.poultryEggs, edible: 88),
        1800,
        level: PriceLevel.district,
        rm: 14.19,
        unitGrams: 1875,
        unitLabel: '30 eggs',
      );
      expect(soldLoose(l.food.quote), isFalse);
      expect(l.packsToBuy, 2);
      expect(tillRm(l), closeTo(28.38, 1e-9));
      expect(tillRm(l), greaterThan(l.rm));

      // A pack that lasts weeks still costs one pack this week.
      final oil = _line(
        _food('oil', FoodGroup.fatsExtras),
        140,
        level: PriceLevel.national,
        rm: 6.5,
        unitLabel: '1 l',
      );
      expect(tillRm(oil), 6.5);
    });

    test('a per-kg item sold in a sealed 1 kg pack is bought whole', () {
      // Packet cooking oil is priced per kg, but nobody weighs out 140 g.
      final oil = _line(
        _food('cooking_oil', FoodGroup.fatsExtras),
        140,
        level: PriceLevel.district,
        rm: 2.5,
        packed: true,
      );
      expect(soldLoose(oil.food.quote), isFalse);
      expect(oil.packsToBuy, 1);
      expect(tillRm(oil), 2.5);
    });

    test('DOSM\'s groups say which per-kg foods come in a pack', () {
      // The bundled per-kg items, by DOSM's item group: fresh food and dry
      // goods are weighed out; packaged goods and Quaker Oats aren't.
      final data = jsonDecode(
        File('assets/data/starter_foods.json').readAsStringSync(),
      ) as Map<String, dynamic>;
      final perKg = {
        for (final m in data['priceMap'] as List<dynamic>)
          if ((m as Map<String, dynamic>)['gramsPerUnit'] == 1000)
            m['itemCode'] as int,
      };
      final packed = {
        for (final i in data['pcItems'] as List<dynamic>)
          if (perKg.contains((i as Map<String, dynamic>)['itemCode']) &&
              soldInPack(i['itemGroup'] as String))
            i['itemCode'] as int,
      };
      // Sugar, packet cooking oil, glutinous rice, Quaker Oats.
      expect(packed, {1589, 918, 1492, 1964});
      expect(soldInPack('BARANGAN SEGAR'), isFalse); // chicken, vegetables
      expect(soldInPack('BARANGAN KERING'), isFalse); // onions, mung beans
      expect(soldInPack(null), isFalse);
      expect(soldInPack(''), isFalse);
      expect(soldInPack('  '), isFalse);
    });

    test('totals: the share, the till, and what is left once ticked', () {
      final lines = [
        _line(_food('soy', FoodGroup.plantProtein), 1000, rm: 9),
        _line(
          _food('eggs', FoodGroup.poultryEggs),
          1000,
          level: PriceLevel.district,
          rm: 14,
          unitGrams: 1875,
          unitLabel: '30 eggs',
        ),
      ];
      final all = tillTotals(lines);
      expect(all.share, closeTo(9 + 14 * 1000 / 1875, 1e-9));
      expect(all.till, closeTo(23, 1e-9));
      expect(all.left, closeTo(23, 1e-9));
      // A ticked food is bought; a tick for a food no longer on the list
      // (swapped out) changes nothing.
      final ticked = tillTotals(lines, ticked: {'eggs', 'gone'});
      expect(ticked.left, closeTo(9, 1e-9));
      expect(ticked.till, all.till);
    });
  });

  group('best protein per ringgit', () {
    test('protein sources only, best first, at most n', () {
      final lines = [
        // 7 g protein in 360 kcal: 8%, cheap but not a protein source.
        _line(
          _food('rice', FoodGroup.carbs, kcal: 360, protein: 7),
          500,
          rm: 3,
        ),
        _line(_food('tofu', FoodGroup.plantProtein, protein: 12), 300, rm: 6),
        _line(
          _food('chicken', FoodGroup.poultryEggs, protein: 22),
          300,
          rm: 12,
        ),
        _line(_food('eggs', FoodGroup.poultryEggs, protein: 13), 300, rm: 8),
      ];
      final best = bestProteinPerRm(lines, n: 2);
      // Tofu: 12 g per RM 0.60 → 20 g/RM; chicken 22 / 1.20 → 18.3.
      expect(best.map((b) => b.$1.id), ['tofu', 'chicken']);
      expect(best.first.$2, closeTo(20, 1e-9));
      expect(bestProteinPerRm(lines).map((b) => b.$1.id), [
        'tofu',
        'chicken',
        'eggs',
      ]);
    });
  });
}
