import 'package:flutter_test/flutter_test.dart';
import 'package:pinggan_app/data/database.dart';
import 'package:pinggan_app/domain/meal_planner.dart';
import 'package:pinggan_app/domain/pricing.dart';
import 'package:pinggan_app/domain/targets.dart';

Food _food(
  String id,
  String name,
  FoodGroup group, {
  required double kcal,
  required double p,
  required double c,
  required double f,
  FoodKind kind = FoodKind.ingredient,
  double edible = 100,
}) => Food(
  updatedAt: DateTime(2026),
  deleted: false,
  id: id,
  name: name,
  source: FoodSource.usda,
  kind: kind,
  foodGroup: group,
  kcal100g: kcal,
  protein100g: p,
  carb100g: c,
  fat100g: f,
  ediblePortionPct: edible,
  macrosEstimated: false,
);

/// [rmPerKg] as a PriceCatcher price per kg at the district level.
PlanFood _priced(Food food, double rmPerKg, {FoodServing? serving}) => PlanFood(
  food: food,
  quote: PriceQuote(
    level: PriceLevel.district,
    rm: rmPerKg,
    unitGrams: 1000,
    unitLabel: 'kg',
    date: '2026-12-10',
    area: 'Petaling',
    ediblePct: food.ediblePortionPct,
  ),
  serving: serving,
);

final eggs = _priced(
  _food(
    'egg',
    'Eggs',
    FoodGroup.poultryEggs,
    kcal: 143,
    p: 12.6,
    c: 0.7,
    f: 9.5,
  ),
  7.6,
  serving: const FoodServing(
    id: 1,
    foodId: 'egg',
    name: '1 large egg',
    grams: 50,
  ),
);
final chicken = _priced(
  _food(
    'chicken',
    'Chicken breast fillet (boneless, skinless)',
    FoodGroup.poultryEggs,
    kcal: 120,
    p: 22.5,
    c: 0,
    f: 2.6,
  ),
  14,
);
final tilapia = _priced(
  _food(
    'tilapia',
    'Tilapia fillet',
    FoodGroup.fishSeafood,
    kcal: 96,
    p: 20,
    c: 0,
    f: 1.7,
  ),
  16,
);
final rice = _priced(
  _food(
    'rice',
    'Rice, white',
    FoodGroup.carbs,
    kcal: 365,
    p: 7.1,
    c: 80,
    f: 0.7,
  ),
  3.2,
);
final oats = _priced(
  _food('oats', 'Oats', FoodGroup.carbs, kcal: 379, p: 13, c: 68, f: 6.5),
  11,
);
final kangkung = _priced(
  _food(
    'kangkung',
    'Water spinach',
    FoodGroup.vegetables,
    kcal: 19,
    p: 2.6,
    c: 3.1,
    f: 0.2,
  ),
  5,
);
final cabbage = _priced(
  _food(
    'cabbage',
    'Cabbage',
    FoodGroup.vegetables,
    kcal: 25,
    p: 1.3,
    c: 5.8,
    f: 0.1,
  ),
  4,
);
final banana = _priced(
  _food('banana', 'Banana', FoodGroup.fruit, kcal: 89, p: 1.1, c: 23, f: 0.3),
  5,
);
final oil = _priced(
  _food(
    'oil',
    'Cooking oil (palm)',
    FoodGroup.fatsExtras,
    kcal: 884,
    p: 0,
    c: 0,
    f: 100,
  ),
  6.5,
);
final peanuts = _priced(
  _food(
    'peanuts',
    'Peanuts',
    FoodGroup.plantProtein,
    kcal: 567,
    p: 25.8,
    c: 16,
    f: 49,
  ),
  12,
);
final sugar = _priced(
  _food('sugar', 'Sugar', FoodGroup.fatsExtras, kcal: 387, p: 0, c: 100, f: 0),
  2.9,
);
final nasiLemak = _priced(
  _food(
    'nl',
    'Nasi lemak',
    FoodGroup.hawker,
    kcal: 200,
    p: 5,
    c: 25,
    f: 9,
    kind: FoodKind.dish,
  ),
  1,
);

final foods = [
  eggs,
  chicken,
  tilapia,
  rice,
  oats,
  kangkung,
  cabbage,
  banana,
  oil,
  peanuts,
  sugar,
  nasiLemak,
];

const targets = DayTargets(kcal: 2400, proteinG: 140, carbG: 290, fatG: 72);
const cooking = {
  MealSlot.breakfast,
  MealSlot.lunch,
  MealSlot.dinner,
  MealSlot.snack,
};

void main() {
  test('a day meets its targets within the bands, cheaply', () {
    final day = planDay(
      const DayRequest(weekday: 1, targets: targets, cooking: cooking),
      foods,
    );
    expect(day.problem, isNull, reason: day.problem);
    final t = day.total;
    expect(t.kcal, closeTo(2400, 2400 * 0.06));
    expect(t.proteinG, greaterThanOrEqualTo(139));
    expect(t.carbG, closeTo(290, 290 * 0.18));
    expect(t.fatG, closeTo(72, 72 * 0.18));
    // Two servings of vegetables.
    final veg = day.items
        .where((i) => i.food?.food.foodGroup == FoodGroup.vegetables)
        .fold(0.0, (a, i) => a + i.grams);
    expect(veg, greaterThanOrEqualTo(150));
    // Cheap: well under RM 20 a day with these prices.
    expect(day.groceryRm, lessThan(20));
    expect(day.eatingOutRm, 0);
  });

  test('never plans dishes, hawker food or sugar', () {
    final day = planDay(
      const DayRequest(weekday: 1, targets: targets, cooking: cooking),
      foods,
    );
    final ids = {for (final i in day.items) i.food!.id};
    expect(ids, isNot(contains('nl')));
    expect(ids, isNot(contains('sugar')));
  });

  test('eggs come in whole eggs, at breakfast', () {
    final day = planDay(
      const DayRequest(weekday: 1, targets: targets, cooking: cooking),
      foods,
    );
    for (final i in day.items.where((i) => i.food?.id == 'egg')) {
      expect(i.grams % 50, 0);
      expect(day.meals[MealSlot.breakfast], contains(i));
    }
  });

  test('a meal eaten out is set aside and priced apart', () {
    final day = planDay(
      const DayRequest(
        weekday: 2,
        targets: targets,
        cooking: {MealSlot.breakfast, MealSlot.dinner},
        eatingOut: {
          MealSlot.lunch: EatingOut(kcal: 700, proteinG: 25, priceRm: 9),
        },
      ),
      foods,
    );
    final lunch = day.meals[MealSlot.lunch]!;
    expect(lunch.single.isEatingOut, isTrue);
    expect(day.eatingOutRm, 9);
    // The whole day, lunch out included, still meets the calories.
    expect(day.total.kcal, closeTo(2400, 2400 * 0.06));
    expect(day.total.proteinG, greaterThanOrEqualTo(139));
    expect(day.meals.containsKey(MealSlot.snack), isFalse);
  });

  test('every meal out: nothing to cook', () {
    final day = planDay(
      const DayRequest(
        weekday: 3,
        targets: targets,
        cooking: {},
        eatingOut: {
          MealSlot.lunch: EatingOut.placeholder,
          MealSlot.dinner: EatingOut.placeholder,
        },
      ),
      foods,
    );
    expect(day.groceryRm, 0);
    expect(day.eatingOutRm, 20);
  });

  test('left-out foods never appear', () {
    final day = planDay(
      const DayRequest(weekday: 1, targets: targets, cooking: cooking),
      foods,
      leaveOut: {'egg', 'chicken'},
    );
    final ids = {for (final i in day.items) i.food!.id};
    expect(ids.intersection({'egg', 'chicken'}), isEmpty);
  });

  test('no priced foods: says so instead of a broken plan', () {
    final day = planDay(
      const DayRequest(weekday: 1, targets: targets, cooking: cooking),
      const [],
    );
    expect(day.items, isEmpty);
    expect(day.problem, isNotNull);
  });

  test('targets that the foods can\'t reach get the closest plan', () {
    // Only rice and kangkung: protein can't get near 140 g.
    final day = planDay(
      const DayRequest(weekday: 1, targets: targets, cooking: cooking),
      [rice, kangkung],
    );
    expect(day.problem, isNotNull);
  });

  test('a week varies its foods when prices are close', () {
    final week = planWeek([
      for (var d = 1; d <= 7; d++)
        DayRequest(weekday: d, targets: targets, cooking: cooking),
    ], foods);
    expect(week.days, hasLength(7));
    final proteins = {
      for (final d in week.days)
        for (final i in d.items)
          if (i.food!.food.protein100g >= 15) i.food!.id,
    };
    expect(proteins.length, greaterThan(1));
    expect(week.groceriesRm, greaterThan(0));
    expect(week.totalRm, week.groceriesRm);
  });

  test('swapping a food keeps the day on target', () {
    final day = planDay(
      const DayRequest(weekday: 1, targets: targets, cooking: cooking),
      foods,
    );
    final from = day.items
        .map((i) => i.food!)
        .firstWhere((f) => f.food.foodGroup == FoodGroup.poultryEggs);
    final to = swapChoices(from, foods).first;
    expect(to.food.foodGroup, from.food.foodGroup);
    final swapped = swapFood(day, from, to, foods);
    expect(swapped.items.any((i) => i.food?.id == from.id), isFalse);
    expect(swapped.items.any((i) => i.food?.id == to.id), isTrue);
    expect(
      withinBands(swapped.total, targets, Bands.looser),
      isTrue,
      reason: '${swapped.total}',
    );
  });

  test('shopping list: grams to packs and how long they last', () {
    final week = planWeek([
      for (var d = 1; d <= 7; d++)
        DayRequest(weekday: d, targets: targets, cooking: cooking),
    ], foods);
    final list = shoppingList(week, PriceBook.empty(DateTime(2026, 12, 12)));
    expect(list, isNotEmpty);
    final total = list.fold(0.0, (a, l) => a + l.rm);
    expect(total, closeTo(week.groceriesRm, 0.01));
    // Biggest spend first.
    for (var i = 1; i < list.length; i++) {
      expect(list[i - 1].rm, greaterThanOrEqualTo(list[i].rm));
    }
  });

  test('pack maths', () {
    final l = ShoppingLine(food: oil, grams: 140, cheaper: null);
    // 140 g of a 1 kg bottle: 0.14 packs, buy 1, lasts 7 weeks.
    expect(l.packs, closeTo(0.14, 1e-9));
    expect(l.packsToBuy, 1);
    expect(l.weeksPerPack, 7);
    expect(l.rm, closeTo(0.91, 1e-9));
    final big = ShoppingLine(food: rice, grams: 2500, cheaper: null);
    expect(big.packsToBuy, 3);
    expect(big.weeksPerPack, isNull);
  });

  test('portions round to servings or 10 g steps', () {
    expect(roundPortion(eggs, 130), 150);
    expect(roundPortion(chicken, 134), 130);
    expect(roundPortion(oil, 12), 10);
    expect(roundPortion(chicken, 8), 0);
  });

  group('Week Receipt', () {
    test('adds up the week from the plan', () {
      final week = planWeek([
        for (var d = 1; d <= 7; d++)
          DayRequest(weekday: d, targets: targets, cooking: cooking),
      ], foods);
      final r = WeekReceipt.of(week, budgetRm: 150);
      expect(r.totalRm, closeTo(week.totalRm, 1e-9));
      expect(r.perDayRm, closeTo(week.totalRm / 7, 1e-9));
      final protein = week.days.fold(0.0, (a, d) => a + d.total.proteinG);
      expect(r.proteinPerRm, closeTo(protein / week.totalRm, 1e-9));
      expect(r.underRm, closeTo(150 - week.totalRm, 1e-9));
      expect(r.over, isFalse);
    });

    test('over budget, no budget, nothing spent', () {
      const over = WeekReceipt(
        groceriesRm: 120,
        eatingOutRm: 42.4,
        proteinG: 1000,
        budgetRm: 150,
      );
      expect(over.totalRm, closeTo(162.4, 1e-9));
      expect(over.underRm, closeTo(-12.4, 1e-9));
      expect(over.over, isTrue);

      final week = planWeek([
        for (var d = 1; d <= 7; d++)
          DayRequest(weekday: d, targets: targets, cooking: cooking),
      ], foods);
      expect(WeekReceipt.of(week, budgetRm: 0).budgetRm, isNull);
      expect(WeekReceipt.of(week).underRm, isNull);
      expect(WeekReceipt.of(week).over, isFalse);

      const free = WeekReceipt(groceriesRm: 0, eatingOutRm: 0, proteinG: 0);
      expect(free.proteinPerRm, isNull);
    });
  });

  group('cheaperElsewhere', () {
    PriceSnapshot snap(int shop, double rm) => PriceSnapshot(
      itemCode: 1,
      level: SnapshotLevel.premise,
      areaKey: '$shop',
      medianRm: rm,
      minRm: rm,
      maxRm: rm,
      nObs: 3,
      asOfDate: '2026-12-10',
    );
    PriceBook book(List<PriceSnapshot> snaps) => PriceBook(
      today: DateTime(2026, 12, 12),
      premiseCode: 10,
      premiseName: 'MY SHOP',
      nearbyShops: const [(code: 11, name: 'NEXT DOOR', km: 3.2)],
      maps: {
        eggs.id: FoodPriceMap(
          foodId: eggs.id,
          itemCode: 1,
          gramsPerUnit: 1000,
          mappingConfidence: 1,
        ),
      },
      snapshots: {for (final s in snaps) (1, s.level, s.areaKey): s},
    );

    test('a nearby shop comes with how far it is', () {
      final c = cheaperElsewhere(book([snap(11, 6)]), eggs)!;
      expect((c.shop, c.rm, c.km), ('NEXT DOOR', 6, 3.2));
    });

    test('the favourite shop has no distance', () {
      final c = cheaperElsewhere(book([snap(10, 6)]), eggs)!;
      expect((c.shop, c.km), ('MY SHOP', null));
    });
  });

  group('cheaperElsewhere', () {
    PriceSnapshot snap(int shop, double rm) => PriceSnapshot(
      itemCode: 1,
      level: SnapshotLevel.premise,
      areaKey: '$shop',
      medianRm: rm,
      minRm: rm,
      maxRm: rm,
      nObs: 3,
      asOfDate: '2026-12-10',
    );
    PriceBook book(List<PriceSnapshot> snaps) => PriceBook(
      today: DateTime(2026, 12, 12),
      premiseCode: 10,
      premiseName: 'MY SHOP',
      nearbyShops: const [(code: 11, name: 'NEXT DOOR', km: 3.2)],
      maps: {
        eggs.id: FoodPriceMap(
          foodId: eggs.id,
          itemCode: 1,
          gramsPerUnit: 1000,
          mappingConfidence: 1,
        ),
      },
      snapshots: {for (final s in snaps) (1, s.level, s.areaKey): s},
    );

    test('a nearby shop comes with how far it is', () {
      final c = cheaperElsewhere(book([snap(11, 6)]), eggs)!;
      expect((c.shop, c.rm, c.km), ('NEXT DOOR', 6, 3.2));
    });

    test('the favourite shop has no distance', () {
      final c = cheaperElsewhere(book([snap(10, 6)]), eggs)!;
      expect((c.shop, c.km), ('MY SHOP', null));
    });
  });
}
