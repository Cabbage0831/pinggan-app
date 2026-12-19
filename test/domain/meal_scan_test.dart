import 'package:flutter_test/flutter_test.dart';
import 'package:pinggan_app/data/database.dart';
import 'package:pinggan_app/domain/meal_scan.dart';
import 'package:pinggan_app/domain/nutrition.dart';

import '../support/fake_meal_scan.dart';

void main() {
  test('reads the items and adds them up', () {
    final scan = nasiLemakScan();
    expect(scan.isFood, isTrue);
    expect(scan.dishName, 'Nasi lemak with fried chicken');
    expect(scan.items, hasLength(3));
    expect(scan.total.kcal, 785);
    expect(scan.total.proteinG, 34);
    expect(scan.total.carbG, 76);
    expect(scan.total.fatG, 38);
    expect(scan.confidence, ScanConfidence.medium);
    expect(scan.notes, 'Sambal amount hard to see');
  });

  test('drops empty items, treats negatives as zero, reads loose values', () {
    final scan = MealScan.fromJson({
      'isFood': true,
      'dishName': '  ',
      'items': [
        {'name': 'Air', 'grams': 0, 'kcal': 0},
        {'name': 'Egg', 'grams': '50', 'kcal': 70, 'proteinG': -3},
        'not an item',
      ],
      'confidence': 'LOW',
      'notes': 'null',
    });
    expect(scan.dishName, '');
    expect(scan.items.single.name, 'Egg');
    expect(scan.items.single.grams, 50);
    expect(scan.items.single.macros.proteinG, 0);
    expect(scan.confidence, ScanConfidence.low);
    expect(scan.notes, isNull);
  });

  test('not food', () {
    expect(
      MealScan.fromJson({'isFood': false, 'items': <Object>[]}).isFood,
      isFalse,
    );
  });

  test('a food at another weight scales its nutrition', () {
    final rice = nasiLemakScan().items.first;
    final half = rice.withGrams(100);
    expect(half.grams, 100);
    expect(half.macros.kcal, 190);
    expect(half.macros.carbG, 31);
    // No weight guessed: can't scale.
    const none = MealScanItem(
      name: 'Gravy',
      grams: 0,
      macros: Macros(kcal: 50, proteinG: 0, carbG: 2, fatG: 4),
    );
    expect(none.withGrams(30).macros.kcal, 50);
  });

  test('the lighter model is noticed from the header', () {
    expect(nasiLemakScan(model: 'gemini-3.5-flash-lite').byLiteModel, isTrue);
    expect(nasiLemakScan(model: 'gemini-3.6-flash').byLiteModel, isFalse);
    expect(nasiLemakScan().byLiteModel, isFalse);
  });

  test('average plate of several scans', () {
    final avg = averagePlate(const [
      Macros(kcal: 700, proteinG: 30, carbG: 80, fatG: 30),
      Macros(kcal: 900, proteinG: 40, carbG: 100, fatG: 40),
    ]);
    expect(avg.kcal, 800);
    expect(avg.proteinG, 35);
    expect(averagePlate(const []).kcal, 0);
  });

  test('matches one of your dishes by name, ignoring case and punctuation', () {
    const dishes = ['Chicken rice', 'Nasi Lemak Ayam'];
    String id(String d) => d;
    expect(matchDish('nasi lemak ayam', dishes, id), 'Nasi Lemak Ayam');
    expect(matchDish('Chicken-Rice!', dishes, id), 'Chicken rice');
    expect(matchDish('Char kuey teow', dishes, id), isNull);
    expect(matchDish('', dishes, id), isNull);
  });

  group('a food the user adds', () {
    Food egg({double? yieldFactor, FoodKind kind = FoodKind.ingredient}) =>
        Food(
          id: 'myfcd:egg',
          name: 'Egg, chicken',
          source: FoodSource.myfcd,
          kind: kind,
          kcal100g: 144,
          protein100g: 12.6,
          carb100g: 0.7,
          fat100g: 9.9,
          ediblePortionPct: 88,
          cookedYieldFactor: yieldFactor,
          macrosEstimated: false,
          updatedAt: DateTime(2026),
          deleted: false,
        );

    test('takes its numbers from the food, not a guess', () {
      final item = MealScanItem.fromFood(egg(), grams: 50);
      expect(item.name, 'Egg, chicken');
      expect(item.grams, 50);
      expect(item.added, isTrue);
      expect(item.macros.kcal, closeTo(72, 1e-9));
      expect(item.macros.proteinG, closeTo(6.3, 1e-9));
    });

    test('a cooked weight goes through the yield factor', () {
      // 120 g cooked at 0.6 = 200 g raw.
      final item = MealScanItem.fromFood(
        egg(yieldFactor: 0.6),
        grams: 120,
        cooked: true,
      );
      expect(item.grams, 120);
      expect(item.macros.kcal, closeTo(288, 1e-9));
    });

    test('a new weight stays added and matches the food at that weight', () {
      final food = egg(yieldFactor: 0.6);
      final item = MealScanItem.fromFood(food, grams: 120, cooked: true);
      final more = item.withGrams(180);
      expect(more.added, isTrue);
      expect(
        more.macros.kcal,
        closeTo(macrosFor(food, grams: 180, cooked: true).kcal, 1e-9),
      );
    });

    test('a dish is shown as a portion and changes like one', () {
      // BUG-028: a dish's grams are a share of the nominal plate.
      final dish = egg(kind: FoodKind.dish);
      final item = MealScanItem.fromFood(dish, grams: dishPlateGrams);
      expect(item.isDish, isTrue);
      expect(item.amountText, 'Regular');
      final small = item.withGrams(0.75 * dishPlateGrams);
      expect(small.amountText, 'Small');
      expect(small.macros.kcal, closeTo(item.macros.kcal * 0.75, 1e-9));
    });

    test('says how much: guessed, weighed, cooked or none', () {
      expect(nasiLemakScan().items.first.amountText, startsWith('~'));
      const none = MealScanItem(
        name: 'Gravy',
        grams: 0,
        macros: Macros(kcal: 50, proteinG: 0, carbG: 2, fatG: 4),
      );
      expect(none.amountText, isNull);
      expect(MealScanItem.fromFood(egg(), grams: 50).amountText, '50 g');
      final cooked = MealScanItem.fromFood(
        egg(yieldFactor: 0.6),
        grams: 120,
        cooked: true,
      );
      expect(cooked.amountText, '120 g cooked');
      // Still cooked at a new weight.
      expect(cooked.withGrams(150).amountText, '150 g cooked');
    });

    test('cooked only counts for a food with a yield factor', () {
      final item = MealScanItem.fromFood(egg(), grams: 50, cooked: true);
      expect(item.cooked, isFalse);
      expect(item.amountText, '50 g');
    });

    test('adds up with the scanned items', () {
      final items = [
        ...nasiLemakScan().items,
        MealScanItem.fromFood(egg(), grams: 50),
      ];
      expect(items.where((i) => i.added), hasLength(1));
      expect(totalOfItems(items).kcal, closeTo(785 + 72, 1e-9));
    });
  });
}
