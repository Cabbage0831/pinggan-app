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
  macrosEstimated: false,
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
  group('quick estimate of a dish eaten out', () {
    test('blank carbs and fat split what protein leaves 50:35', () {
      final r = estimateDish(kcal: 600, proteinG: 30);
      expect(r.estimated, isTrue);
      const rest = 600 - 4 * 30;
      expect(r.plate.carbG, closeTo(rest * 50 / 85 / 4, 1e-9));
      expect(r.plate.fatG, closeTo(rest * 35 / 85 / 9, 1e-9));
      // The filled-in macros add back up to the calories.
      final total = 4 * r.plate.proteinG + 4 * r.plate.carbG + 9 * r.plate.fatG;
      expect(total, closeTo(600, 1e-9));
    });

    test('one known macro: the other takes the remaining calories', () {
      final c = estimateDish(kcal: 600, proteinG: 30, carbG: 70);
      expect(c.plate.carbG, 70);
      expect(c.plate.fatG, closeTo((600 - 120 - 280) / 9, 1e-9));
      expect(c.estimated, isTrue);

      final f = estimateDish(kcal: 600, proteinG: 30, fatG: 20);
      expect(f.plate.fatG, 20);
      expect(f.plate.carbG, closeTo((600 - 120 - 180) / 4, 1e-9));
    });

    test('all four given: kept as entered, not estimated', () {
      final r = estimateDish(kcal: 600, proteinG: 30, carbG: 70, fatG: 22);
      expect(r.estimated, isFalse);
      expect(r.plate.carbG, 70);
      expect(r.plate.fatG, 22);
    });

    test('a known macro over the calories leaves nothing, not negatives', () {
      final r = estimateDish(kcal: 400, proteinG: 20, carbG: 85);
      expect(r.plate.fatG, 0);
    });

    test('rejects numbers that can\'t be right', () {
      expect(() => estimateDish(kcal: 0, proteinG: 10), throwsArgumentError);
      expect(
        () => estimateDish(kcal: maxDishKcal + 1, proteinG: 10),
        throwsArgumentError,
      );
      expect(() => estimateDish(kcal: 300, proteinG: 90), throwsArgumentError);
      expect(() => estimateDish(kcal: 300, proteinG: -1), throwsArgumentError);
    });

    test('rejects a plate with more of a nutrient than fits on it', () {
      // Fat 0 leaves 1,800 kcal to carbs: 450 g, over 100 g per 100 g.
      expect(
        () => estimateDish(kcal: 2000, proteinG: 50, fatG: 0),
        throwsArgumentError,
      );
      expect(
        () => estimateDish(kcal: 2500, proteinG: 500, carbG: 0, fatG: 0),
        throwsArgumentError,
      );
      // At the limit is fine.
      expect(
        estimateDish(kcal: 1800, proteinG: 50, fatG: 0).plate.carbG,
        maxDishMacroG,
      );
    });
  });

  test('dish portions are named, other amounts counted in plates', () {
    expect(dishPortionName(300), 'Small');
    expect(dishPortionName(dishPlateGrams), 'Regular');
    expect(dishPortionName(560), 'Large');
    expect(dishPortionName(800), '2 plates');
    expect(dishPortionName(401.5), '1 plate');
    expect(dishPortionName(400 * 1.2), '1.2 plates');
  });

  test('a dish is stored per 100 g of its nominal plate', () {
    final v = dishPer100g(
      const Macros(kcal: 600, proteinG: 30, carbG: 70, fatG: 22),
    );
    expect(v.kcal * dishPlateGrams / 100, closeTo(600, 1e-9));
    expect(v.proteinG * dishPlateGrams / 100, closeTo(30, 1e-9));
  });

  group('startGrams', () {
    FoodServing serving(double g) =>
        FoodServing(id: 1, foodId: 'f', name: 'Bowl', grams: g);
    Food make({FoodKind kind = FoodKind.ingredient, FoodSource? source}) =>
        food().copyWith(kind: kind, source: source ?? FoodSource.usda);

    test('a dish starts at a Regular plate', () {
      expect(startGrams(make(kind: FoodKind.dish), const []), dishPlateGrams);
    });
    test("the user's own food starts at its first serving", () {
      expect(startGrams(make(source: FoodSource.custom), [serving(250)]), 250);
    });
    test('anything else starts at 100 g', () {
      expect(startGrams(make(), [serving(250)]), 100);
      expect(startGrams(make(source: FoodSource.custom), const []), 100);
    });
  });
}
