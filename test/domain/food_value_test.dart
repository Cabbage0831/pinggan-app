import 'package:flutter_test/flutter_test.dart';
import 'package:pinggan_app/data/database.dart';
import 'package:pinggan_app/domain/food_value.dart';
import 'package:pinggan_app/domain/pricing.dart';

Food food(String name, {required double kcal, required double protein}) => Food(
  id: name,
  name: name,
  source: FoodSource.usda,
  kind: FoodKind.ingredient,
  kcal100g: kcal,
  protein100g: protein,
  carb100g: 0,
  fat100g: 0,
  ediblePortionPct: 100,
  macrosEstimated: false,
  updatedAt: DateTime(2026),
  deleted: false,
);

/// The user's own prices: RM [rmPerKg] for 1 kg of each food.
PriceBook book(Map<Food, double> rmPerKg) => PriceBook(
  today: DateTime(2026, 12, 18),
  overrides: {
    for (final MapEntry(key: f, value: rm) in rmPerKg.entries)
      f.id: PriceOverride(
        updatedAt: DateTime(2026),
        deleted: false,
        foodId: f.id,
        priceRm: rm,
        unitGrams: 1000,
      ),
  },
);

void main() {
  final chicken = food('Chicken breast', kcal: 120, protein: 22.5);
  final egg = food('Egg', kcal: 143, protein: 12.6);
  final tempe = food('Tempe', kcal: 192, protein: 20.3);
  final dhal = food('Dhal', kcal: 352, protein: 24.6);
  final milk = food('Milk', kcal: 61, protein: 3.2);
  final rice = food('Rice', kcal: 365, protein: 7.1);

  group('proteinPerRm', () {
    test('protein per 100 g over RM per 100 g', () {
      // RM 12 a kg is RM 1.20 per 100 g; 22.5 g ÷ 1.20 = 18.75 g per RM.
      final b = book({chicken: 12});
      expect(proteinPerRm(chicken, b.quoteFor(chicken)), closeTo(18.75, 1e-9));
    });

    test('null without a price, a zero price or protein', () {
      expect(proteinPerRm(chicken, null), isNull);
      expect(
        proteinPerRm(chicken, book({chicken: 0}).quoteFor(chicken)),
        isNull,
      );
      final water = food('Water', kcal: 0, protein: 0);
      expect(proteinPerRm(water, book({water: 1}).quoteFor(water)), isNull);
    });
  });

  group('isProteinSource', () {
    test('needs 20% of calories from protein', () {
      expect(isProteinSource(chicken), isTrue); // 75%
      expect(isProteinSource(egg), isTrue); // 35%
      expect(isProteinSource(milk), isTrue); // 21%, just in
      expect(isProteinSource(rice), isFalse); // 8%
      expect(isProteinSource(food('Water', kcal: 0, protein: 0)), isFalse);
    });
  });

  group('FoodValues', () {
    test('rice is never good value for protein, however cheap', () {
      // RM 3 a kg: 23.7 g protein per RM, more than any food below.
      final values = FoodValues.from([
        chicken,
        egg,
        tempe,
        dhal,
        rice,
      ], book({chicken: 12, egg: 14, tempe: 10, dhal: 8, rice: 3}));
      expect(values.valueOf(rice), isNull);
      expect(values.isGoodValue(rice), isFalse);
      expect(values.bestFirst([rice, chicken]), [chicken]);
    });

    test('the top quarter of priced protein sources is good value', () {
      // g per RM: dhal 30.75, tempe 20.3, chicken 18.75, egg 9.0.
      final values = FoodValues.from([
        chicken,
        egg,
        tempe,
        dhal,
        milk,
      ], book({chicken: 12, egg: 14, tempe: 10, dhal: 8}));
      expect(values.isGoodValue(dhal), isTrue);
      expect(values.isGoodValue(tempe), isFalse);
      expect(values.isGoodValue(milk), isFalse); // no price
      expect(values.bestFirst([egg, chicken, milk, dhal, tempe]), [
        dhal,
        tempe,
        chicken,
        egg,
      ]);
    });

    test('no pill with fewer than 4 priced protein sources', () {
      final values = FoodValues.from([
        chicken,
        egg,
        tempe,
      ], book({chicken: 12, egg: 14, tempe: 10}));
      expect(values.goodValueFrom, isNull);
      expect(values.isGoodValue(tempe), isFalse);
      // They are still listed best first.
      expect(values.bestFirst([egg, chicken, tempe]), [tempe, chicken, egg]);
    });

    test('empty has no values', () {
      expect(FoodValues.empty.valueOf(chicken), isNull);
      expect(FoodValues.empty.bestFirst([chicken]), isEmpty);
    });
  });

  group('goodValueCutOff', () {
    test('the value at the top 25%, rounded up to a whole food', () {
      expect(goodValueCutOff([1, 2, 3]), isNull);
      expect(goodValueCutOff([4, 1, 3, 2]), 4);
      // 5 foods: the top 2 (25% of 5 = 1.25, rounded up).
      expect(goodValueCutOff([5, 4, 3, 2, 1]), 4);
    });

    test('foods level with the cut-off count too', () {
      expect(goodValueCutOff([9, 9, 1, 1]), 9);
    });
  });
}
