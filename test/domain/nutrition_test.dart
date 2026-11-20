import 'package:flutter_test/flutter_test.dart';
import 'package:pinggan_app/data/database.dart';
import 'package:pinggan_app/domain/nutrition.dart';

Food food({double? yieldFactor}) => Food(
  id: 'usda:171077',
  name: 'Chicken breast',
  source: FoodSource.usda,
  kind: FoodKind.ingredient,
  kcal100g: 120,
  protein100g: 22.5,
  carb100g: 0,
  fat100g: 2.62,
  ediblePortionPct: 100,
  cookedYieldFactor: yieldFactor,
  updatedAt: DateTime(2026),
  deleted: false,
);

void main() {
  group('macrosFor', () {
    test(
      '200 g raw chicken breast: 240 kcal, 45 g protein (SRS 6.3 example)',
      () {
        final m = macrosFor(food(yieldFactor: 0.725), grams: 200);
        expect(m.kcal, closeTo(240, 1e-9));
        expect(m.proteinG, closeTo(45, 1e-9));
        expect(m.fatG, closeTo(5.24, 1e-9));
      },
    );

    test('cooked weight is turned back into raw weight', () {
      // 145 g cooked ÷ 0.725 = 200 g raw.
      final m = macrosFor(food(yieldFactor: 0.725), grams: 145, cooked: true);
      expect(m.kcal, closeTo(240, 1e-9));
    });

    test('"cooked" does nothing for a food without a yield factor', () {
      expect(macrosFor(food(), grams: 100, cooked: true).kcal, 120);
    });
  });

  test('Macros add up and scale', () {
    const a = Macros(kcal: 100, proteinG: 10, carbG: 5, fatG: 2);
    final sum = a + a.scaled(0.5);
    expect(sum.kcal, 150);
    expect(sum.proteinG, 15);
    expect((Macros.zero + a).carbG, 5);
  });

  group('labelToPer100g', () {
    const slice = LabelValues(
      energy: 81,
      energyInKj: false,
      proteinG: 3.5,
      carbG: 13.5,
      fatG: 1.3,
      sugarG: 1.1,
      sodiumMg: 125,
    );

    test('per serving: 1 slice of 32 g -> per 100 g', () {
      final p = labelToPer100g(
        slice,
        basis: LabelBasis.perServing,
        servingGrams: 32,
      );
      expect(p.kcal, closeTo(253.1, 0.1));
      expect(p.proteinG, closeTo(10.9, 0.1));
      expect(p.carbG, closeTo(42.2, 0.1));
      expect(p.fatG, closeTo(4.1, 0.1));
      expect(p.sodiumMg, closeTo(390.6, 0.1));
      expect(p.fibreG, isNull);
    });

    test('per 100 g is copied as is', () {
      final p = labelToPer100g(slice, basis: LabelBasis.per100g);
      expect(p.kcal, 81);
      expect(p.sugarG, 1.1);
    });

    test('kJ is converted to kcal', () {
      const kj = LabelValues(
        energy: 1046,
        energyInKj: true,
        proteinG: 0,
        carbG: 0,
        fatG: 0,
      );
      expect(
        labelToPer100g(kj, basis: LabelBasis.per100g).kcal,
        closeTo(250, 0.1),
      );
    });

    test('per serving without a serving size is refused', () {
      expect(
        () => labelToPer100g(slice, basis: LabelBasis.perServing),
        throwsArgumentError,
      );
    });
  });

  test('price per 100 g from pack size: RM 4.20 for 400 g = RM 1.05', () {
    expect(pricePer100g(packGrams: 400, priceRm: 4.20), closeTo(1.05, 1e-9));
  });

  test('suggested meal slot follows the clock', () {
    expect(slotForTime(DateTime(2026, 1, 1, 8)), MealSlot.breakfast);
    expect(slotForTime(DateTime(2026, 1, 1, 12, 30)), MealSlot.lunch);
    expect(slotForTime(DateTime(2026, 1, 1, 16)), MealSlot.snack);
    expect(slotForTime(DateTime(2026, 1, 1, 20)), MealSlot.dinner);
  });
}
