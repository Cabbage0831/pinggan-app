import 'package:flutter_test/flutter_test.dart';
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
}
