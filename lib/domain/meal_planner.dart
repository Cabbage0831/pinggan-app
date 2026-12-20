/// The budget meal planner (roadmap item 14): the cheapest week of meals
/// that meets the day's targets, from foods the app can price.
///
/// Each day is a "diet problem" solved with linear programming
/// ([minimize]): grams of each food, minimising cost, with calories,
/// protein, carbs and fat held to bands around the day's targets, at least
/// two servings of vegetables, and sensible amounts of each food. The
/// result is then rounded to real portions and split into meals.
library;

import 'dart:math' as math;

import '../data/database.dart';
import 'nutrition.dart';
import 'pricing.dart';
import 'simplex.dart';
import 'targets.dart';

/// Meals a plan can fill, in the order they're eaten.
const planSlots = [
  MealSlot.breakfast,
  MealSlot.lunch,
  MealSlot.dinner,
  MealSlot.snack,
];

/// "Cheaper elsewhere" shows when another shop is at least this much
/// cheaper (Law, 12 Dec: 15–20%).
const cheaperElsewhereShare = 0.15;

/// A food the planner may use, with its price today.
class PlanFood {
  const PlanFood({required this.food, required this.quote, this.serving});

  final Food food;
  final PriceQuote quote;

  /// One natural portion ("1 large egg", 50 g), to round to whole ones.
  final FoodServing? serving;

  String get id => food.id;

  /// RM per gram eaten.
  double get rmPerGram => quote.costFor(100) / 100;
}

/// A meal eaten out instead of cooked: its numbers are set aside from the
/// day and its price is counted apart from groceries (Law, 12 Dec, C1).
class EatingOut {
  const EatingOut({
    required this.kcal,
    required this.proteinG,
    required this.priceRm,
  });

  /// Before the user has 3 Ate Out meals to average.
  static const placeholder = EatingOut(kcal: 700, proteinG: 25, priceRm: 10);

  final double kcal;
  final double proteinG;
  final double priceRm;

  /// Carbs and fat aren't asked for: a typical plate eaten out gets about
  /// 55% of its other calories from carbs and the rest from fat.
  Macros get macros {
    final other = math.max(0.0, kcal - proteinG * 4);
    return Macros(
      kcal: kcal,
      proteinG: proteinG,
      carbG: other * 0.55 / 4,
      fatG: other * 0.45 / 9,
    );
  }

  EatingOut copyWith({double? kcal, double? proteinG, double? priceRm}) =>
      EatingOut(
        kcal: kcal ?? this.kcal,
        proteinG: proteinG ?? this.proteinG,
        priceRm: priceRm ?? this.priceRm,
      );
}

/// One line of a planned meal: a food and how much, or a meal eaten out.
class PlanItem {
  const PlanItem.food({required PlanFood this.food, required this.grams})
    : eatingOut = null;

  const PlanItem.eatingOut(EatingOut this.eatingOut) : food = null, grams = 0;

  final PlanFood? food;

  /// Raw grams eaten.
  final double grams;
  final EatingOut? eatingOut;

  bool get isEatingOut => eatingOut != null;

  String get name => food?.food.name ?? 'Eating out';

  Macros get macros => eatingOut?.macros ?? macrosFor(food!.food, grams: grams);

  /// Groceries for this line; 0 for a meal eaten out.
  double get groceryRm => food == null ? 0 : food!.quote.costFor(grams);

  double get eatingOutRm => eatingOut?.priceRm ?? 0;

  /// "3 large eggs (150 g)" or "120 g".
  String get amount {
    final s = food?.serving;
    if (s != null && grams >= s.grams * 0.75) {
      final n = (grams / s.grams).round();
      final name = s.name.replaceFirst(RegExp(r'^1\s+'), '');
      return '$n × $name (${grams.round()} g)';
    }
    return '${grams.round()} g';
  }
}

/// One planned day, Monday = 1.
class PlanDay {
  PlanDay({
    required this.weekday,
    required this.targets,
    required this.meals,
    this.problem,
  });

  final int weekday;
  final DayTargets targets;
  final Map<MealSlot, List<PlanItem>> meals;

  /// Why the day couldn't be planned or is off target, or null.
  final String? problem;

  Iterable<PlanItem> get items => meals.values.expand((m) => m);

  Macros get total => items.fold(Macros.zero, (a, i) => a + i.macros);
  double get groceryRm => items.fold(0.0, (a, i) => a + i.groceryRm);
  double get eatingOutRm => items.fold(0.0, (a, i) => a + i.eatingOutRm);

  /// The day's numbers are within the planner's bands.
  bool get onTarget => withinBands(total, targets, Bands.normal);

  PlanDay copyWith({
    Map<MealSlot, List<PlanItem>>? meals,
    String? problem,
    bool clearProblem = false,
  }) => PlanDay(
    weekday: weekday,
    targets: targets,
    meals: meals ?? this.meals,
    problem: clearProblem ? null : problem ?? this.problem,
  );
}

class WeekPlan {
  const WeekPlan(this.days);
  final List<PlanDay> days;

  double get groceriesRm => days.fold(0.0, (a, d) => a + d.groceryRm);
  double get eatingOutRm => days.fold(0.0, (a, d) => a + d.eatingOutRm);
  double get totalRm => groceriesRm + eatingOutRm;
}

/// How close to the targets a day must come (Law, 12 Dec, B3).
class Bands {
  const Bands({
    required this.kcal,
    required this.macro,
    required this.vegG,
    this.proteinShare = 1,
  });

  /// Calories within ±[kcal] of the target.
  final double kcal;

  /// Carbs and fat within ±[macro] of their targets; null for no limit.
  final double? macro;

  /// Vegetables at least this many grams (two servings).
  final double vegG;

  /// Protein at least this share of the target.
  final double proteinShare;

  static const normal = Bands(kcal: 0.05, macro: 0.15, vegG: 160);

  /// Tried in turn when the day can't be met: looser, then only calories
  /// and most of the protein.
  static const looser = Bands(kcal: 0.08, macro: 0.30, vegG: 80);
  static const loosest = Bands(
    kcal: 0.10,
    macro: null,
    vegG: 0,
    proteinShare: 0.9,
  );
}

/// Whether [m] meets [t] within [b] (vegetables aren't checked here).
bool withinBands(Macros m, DayTargets t, Bands b) {
  bool near(double v, int target, double share) =>
      (v - target).abs() <= target * share + 1;
  return near(m.kcal, t.kcal, b.kcal + 0.01) &&
      m.proteinG >= t.proteinG * b.proteinShare - 1 &&
      (b.macro == null ||
          (near(m.carbG, t.carbG, b.macro! + 0.03) &&
              near(m.fatG, t.fatG, b.macro! + 0.03)));
}

// --- Which foods, and how much of each -----------------------------------

final _seasoning = RegExp(
  r'sugar|sauce|ketchup|jam|kaya|coffee|tea|salt|garlic|ginger|chilli|'
  r'syrup|as bought|whole fish|bone-in',
  caseSensitive: false,
);
final _cookingFat = RegExp(
  r'oil|butter|margarine|ghee|coconut milk',
  caseSensitive: false,
);
final _breakfastFood = RegExp(
  r'egg|oat|bread|cereal|milk|yogurt|yoghurt|peanut butter|roti|wholemeal',
  caseSensitive: false,
);

/// Whether a food can go in a plan: priced ingredients and packaged
/// foods, not dishes (those are eaten out), seasonings or "as bought"
/// weights (the same food as its edible version).
bool plannable(Food food) =>
    !food.deleted &&
    food.kind != FoodKind.dish &&
    food.foodGroup != FoodGroup.hawker &&
    !food.name.contains(_seasoning) &&
    (food.foodGroup != FoodGroup.fatsExtras || food.name.contains(_cookingFat));

/// Most of one food a day in grams, from its group, and at most a share
/// of the day's calories (so 300 g of milk powder can't be "breakfast").
double maxGramsPerDay(Food food, double dayKcal) {
  final name = food.name.toLowerCase();
  final byGroup = switch (food.foodGroup) {
    _ when name.contains('quail') => 90.0,
    _ when name.contains('egg') => 300.0,
    _ when name.contains('oat') => 120.0,
    _ when name.contains('bread') => 200.0,
    FoodGroup.poultryEggs => 350.0,
    FoodGroup.redMeat => 250.0,
    FoodGroup.fishSeafood => 350.0,
    FoodGroup.packagedProtein => 200.0,
    FoodGroup.plantProtein => 150.0,
    FoodGroup.dairy => 400.0,
    FoodGroup.carbs => 400.0,
    FoodGroup.vegetables => 300.0,
    FoodGroup.fruit => 300.0,
    _ when name.contains('coconut milk') => 100.0,
    _ when name.contains('peanut butter') => 40.0,
    FoodGroup.fatsExtras => 30.0,
    FoodGroup.hawker || null => 300.0,
  };
  final share = switch (food.foodGroup) {
    FoodGroup.carbs => 0.55,
    FoodGroup.fatsExtras => 0.15,
    _ => 0.35,
  };
  if (food.kcal100g <= 0) return byGroup;
  return math.min(byGroup, share * dayKcal / food.kcal100g * 100);
}

/// Which of the day's cooked meals a food goes in.
List<MealSlot> slotsFor(Food food, Set<MealSlot> cooking) {
  List<MealSlot> pick(List<List<MealSlot>> prefs) {
    for (final p in prefs) {
      final open = [
        for (final s in p)
          if (cooking.contains(s)) s,
      ];
      if (open.isNotEmpty) return open;
    }
    return [
      for (final s in planSlots)
        if (cooking.contains(s)) s,
    ];
  }

  const main = [MealSlot.lunch, MealSlot.dinner];
  if (food.name.contains(_breakfastFood) || food.foodGroup == FoodGroup.dairy) {
    return pick([
      [MealSlot.breakfast],
      [MealSlot.snack],
      main,
    ]);
  }
  if (food.foodGroup == FoodGroup.fruit ||
      food.name.toLowerCase().contains('peanut')) {
    return pick([
      [MealSlot.snack],
      [MealSlot.breakfast],
      main,
    ]);
  }
  return pick([
    main,
    [MealSlot.breakfast],
    [MealSlot.snack],
  ]);
}

// --- Solving a day --------------------------------------------------------

/// What a day is planned from.
class DayRequest {
  const DayRequest({
    required this.weekday,
    required this.targets,
    required this.cooking,
    this.eatingOut = const {},
  });

  final int weekday;
  final DayTargets targets;

  /// Meals cooked at home (filled with foods).
  final Set<MealSlot> cooking;

  /// Meals eaten out, set aside from the targets.
  final Map<MealSlot, EatingOut> eatingOut;
}

/// The cheapest foods for one day, rounded and split into meals. [used]
/// counts the days each food was already picked this week: repeats cost a
/// little more in the solver, so the week varies when prices are close.
/// [atLeast] forces grams of some foods (a swap).
PlanDay planDay(
  DayRequest day,
  List<PlanFood> foods, {
  Map<String, int> used = const {},
  Set<String> leaveOut = const {},
  Map<String, double> atLeast = const {},
}) {
  final meals = <MealSlot, List<PlanItem>>{
    for (final s in planSlots)
      if (day.cooking.contains(s) || day.eatingOut.containsKey(s)) s: [],
  };
  day.eatingOut.forEach((s, e) => meals[s] = [PlanItem.eatingOut(e)]);
  final out = day.eatingOut.values.fold(Macros.zero, (a, e) => a + e.macros);
  final need = Macros(
    kcal: math.max(0, day.targets.kcal - out.kcal),
    proteinG: math.max(0, day.targets.proteinG - out.proteinG),
    carbG: math.max(0, day.targets.carbG - out.carbG),
    fatG: math.max(0, day.targets.fatG - out.fatG),
  );
  PlanDay result(String? problem) => PlanDay(
    weekday: day.weekday,
    targets: day.targets,
    meals: meals,
    problem: problem,
  );
  if (day.cooking.isEmpty) return result(null);
  if (need.kcal < 150) {
    return result('Your meals out cover the day, so nothing to cook.');
  }

  final pool = [
    for (final f in foods)
      if (!leaveOut.contains(f.id) && plannable(f.food)) f,
  ];
  if (pool.isEmpty) {
    return result('No foods with a price to plan with yet.');
  }

  // Share of the day cooked at home, for per-food limits.
  final cookedKcal = need.kcal;
  for (final bands in [Bands.normal, Bands.looser, Bands.loosest]) {
    final x = _solve(need, pool, bands, used, atLeast, cookedKcal, day.cooking);
    if (x == null) continue;
    final items = _round(pool, x);
    _split(items, day.cooking, meals);
    final planned = result(null);
    if (bands == Bands.normal && planned.onTarget) return planned;
    return planned.copyWith(
      problem: bands == Bands.normal
          ? 'Close to your targets: whole portions moved it a little.'
          : 'Not enough cheap foods to hit every target, so this day is '
                'as close as the prices allow.',
    );
  }
  return result(
    'Couldn\'t meet this day\'s targets with the foods that have prices. '
    'Add your own prices to more foods, or eat out less.',
  );
}

/// Grams of each food in [pool] (per index), or null if [bands] can't be
/// met. Variables are in 100 g units, which keeps the numbers well scaled.
List<double>? _solve(
  Macros need,
  List<PlanFood> pool,
  Bands b,
  Map<String, int> used,
  Map<String, double> atLeast,
  double dayKcal,
  Set<MealSlot> cooking,
) {
  final n = pool.length;
  Map<int, double> row(double Function(Food f) per100) => {
    for (var j = 0; j < n; j++)
      if (per100(pool[j].food) != 0) j: per100(pool[j].food),
  };
  final kcal = row((f) => f.kcal100g);
  final protein = row((f) => f.protein100g);
  final carbs = row((f) => f.carb100g);
  final fat = row((f) => f.fat100g);
  final veg = {
    for (var j = 0; j < n; j++)
      if (pool[j].food.foodGroup == FoodGroup.vegetables) j: 100.0,
  };

  // A little inside the bands, so rounding to portions afterwards stays
  // within them.
  final kcalBand = b.kcal * 0.7;
  final macroBand = b.macro == null ? null : b.macro! * 0.8;
  final rows = <LpConstraint>[
    LpConstraint.atLeast(kcal, need.kcal * (1 - kcalBand)),
    LpConstraint.atMost(kcal, need.kcal * (1 + kcalBand)),
    LpConstraint.atLeast(protein, need.proteinG * b.proteinShare * 1.03),
    // A cap so cheap protein can't crowd out everything else.
    LpConstraint.atMost(protein, need.proteinG * 1.5 + 20),
    if (macroBand != null) ...[
      LpConstraint.atLeast(carbs, need.carbG * (1 - macroBand)),
      LpConstraint.atMost(carbs, need.carbG * (1 + macroBand)),
      LpConstraint.atLeast(fat, need.fatG * (1 - macroBand)),
      LpConstraint.atMost(fat, need.fatG * (1 + macroBand)),
    ],
    if (b.vegG > 0 && veg.isNotEmpty) LpConstraint.atLeast(veg, b.vegG),
    // Each meal gets a fair share of the day (no empty breakfast, no
    // 800 kcal snack), unless only the loosest plan works.
    if (b.macro != null) ..._mealShares(pool, cooking, need.kcal),
    for (final MapEntry(key: id, value: g) in atLeast.entries)
      for (var j = 0; j < n; j++)
        if (pool[j].id == id) LpConstraint.atLeast({j: 1}, g / 100),
  ];
  final cost = [
    for (final f in pool)
      // RM per 100 g, a little more for each day it was already used.
      f.rmPerGram * 100 * (1 + 0.12 * (used[f.id] ?? 0)) + 1e-6,
  ];
  final upper = [
    for (final f in pool)
      math.max(maxGramsPerDay(f.food, dayKcal), atLeast[f.id] ?? 0) / 100,
  ];
  final r = minimize(cost, rows, upper: upper);
  if (!r.isOptimal) return null;
  return [for (final v in r.x) v * 100];
}

/// Usual share of the day's calories per meal.
const _mealShare = {
  MealSlot.breakfast: 0.25,
  MealSlot.lunch: 0.325,
  MealSlot.dinner: 0.325,
  MealSlot.snack: 0.10,
};

/// Calories for the foods that go in each meal (or pair of meals, for
/// lunch and dinner sharing their foods) between half and 1.6 times that
/// meal's usual share of the cooked calories.
List<LpConstraint> _mealShares(
  List<PlanFood> pool,
  Set<MealSlot> cooking,
  double kcal,
) {
  final total = cooking.fold(0.0, (a, s) => a + _mealShare[s]!);
  final groups = <String, (List<MealSlot>, Map<int, double>)>{};
  for (var j = 0; j < pool.length; j++) {
    final slots = slotsFor(pool[j].food, cooking);
    final key = slots.map((s) => s.name).join(',');
    final g = groups.putIfAbsent(key, () => (slots, {}));
    g.$2[j] = pool[j].food.kcal100g;
  }
  if (groups.length < 2) return const [];
  return [
    for (final (slots, row) in groups.values)
      if (slots.fold(0.0, (a, s) => a + _mealShare[s]!) / total
          case final share) ...[
        LpConstraint.atLeast(row, kcal * share * 0.5),
        LpConstraint.atMost(row, kcal * share * 1.6),
      ],
  ];
}

/// The solver's grams as real portions: whole servings where a food has
/// one (eggs), 10 g steps otherwise (5 g for fats); tiny amounts dropped.
List<PlanItem> _round(List<PlanFood> pool, List<double> grams) => [
  for (var j = 0; j < pool.length; j++)
    if (roundPortion(pool[j], grams[j]) case final g when g > 0)
      PlanItem.food(food: pool[j], grams: g),
];

/// [grams] of [food] rounded to what you'd actually eat, or 0 for none.
double roundPortion(PlanFood food, double grams) {
  final s = food.serving;
  if (s != null && s.grams >= 20 && grams >= s.grams * 0.5) {
    return (grams / s.grams).round() * s.grams;
  }
  final fat = food.food.foodGroup == FoodGroup.fatsExtras;
  final step = fat ? 5.0 : 10.0;
  final g = (grams / step).round() * step;
  return g < (fat ? 5 : 30) ? 0 : g;
}

/// Puts each food in its meals, shared evenly, keeping whole servings.
void _split(
  List<PlanItem> items,
  Set<MealSlot> cooking,
  Map<MealSlot, List<PlanItem>> meals,
) {
  for (final item in items) {
    final f = item.food!;
    final slots = slotsFor(f.food, cooking);
    final s = f.serving;
    final whole = s != null && s.grams >= 20 && item.grams >= s.grams * 0.75;
    final unit = whole
        ? s.grams
        : (f.food.foodGroup == FoodGroup.fatsExtras ? 5.0 : 10.0);
    final units = (item.grams / unit).round();
    // Each meal's share at least 30 g (or one serving, or 5 g of fat);
    // too little to share goes all in the first meal.
    final minUnits = whole || unit == 5 ? 1 : 3;
    final parts = math.max(1, math.min(slots.length, units ~/ minUnits));
    for (var i = 0; i < parts; i++) {
      final share = units ~/ parts + (i < units % parts ? 1 : 0);
      final g = parts == 1 ? item.grams : share * unit;
      if (g > 0) meals[slots[i]]!.add(PlanItem.food(food: f, grams: g));
    }
  }
}

/// A week, Monday first: each day solved in turn so repeats can be
/// nudged apart.
WeekPlan planWeek(
  List<DayRequest> days,
  List<PlanFood> foods, {
  Set<String> leaveOut = const {},
}) {
  final used = <String, int>{};
  final out = <PlanDay>[];
  for (final d in days) {
    final day = planDay(d, foods, used: used, leaveOut: leaveOut);
    for (final id in {for (final i in day.items) ?i.food?.id}) {
      used[id] = (used[id] ?? 0) + 1;
    }
    out.add(day);
  }
  return WeekPlan(out);
}

// --- Swapping a food (Law, 12 Dec, B10) -----------------------------------

/// Foods that can stand in for [food]: the same group, cheapest per gram
/// of protein (or per calorie for foods with little protein) first.
List<PlanFood> swapChoices(PlanFood food, List<PlanFood> foods) {
  final proteinFood = food.food.protein100g >= 10;
  double value(PlanFood f) => proteinFood
      ? f.food.protein100g
      : math.max(1, f.food.kcal100g).toDouble();
  return [
    for (final f in foods)
      if (f.id != food.id &&
          plannable(f.food) &&
          f.food.foodGroup == food.food.foodGroup &&
          value(f) > 0)
        f,
  ]..sort((a, b) => (a.rmPerGram / value(a)).compareTo(b.rmPerGram / value(b)));
}

/// [day] with [from] replaced by [to] in every meal, at the amount that
/// gives the same protein (or calories, for foods with little protein).
/// If that breaks the day's targets, the day is solved again without
/// [from] and with at least that amount of [to].
PlanDay swapFood(
  PlanDay day,
  PlanFood from,
  PlanFood to,
  List<PlanFood> foods, {
  Set<String> leaveOut = const {},
}) {
  final proteinFood = from.food.protein100g >= 10 && to.food.protein100g > 0;
  double per(Food f) => proteinFood ? f.protein100g : f.kcal100g;
  final ratio = per(to.food) > 0 ? per(from.food) / per(to.food) : 1.0;
  final meals = {
    for (final MapEntry(key: slot, value: items) in day.meals.entries)
      slot: [
        for (final i in items)
          if (i.food?.id == from.id)
            if (roundPortion(to, i.grams * ratio) case final g when g > 0)
              PlanItem.food(food: to, grams: g)
            else
              PlanItem.food(food: to, grams: i.grams * ratio)
          else
            i,
      ],
  };
  // The same food twice in a meal (it was already there): one line.
  for (final slot in meals.keys) {
    final merged = <PlanItem>[];
    for (final i in meals[slot]!) {
      final at = merged.indexWhere(
        (m) => m.food != null && m.food!.id == i.food?.id,
      );
      if (at < 0) {
        merged.add(i);
      } else {
        merged[at] = PlanItem.food(
          food: i.food!,
          grams: merged[at].grams + i.grams,
        );
      }
    }
    meals[slot] = merged;
  }
  final swapped = day.copyWith(meals: meals, clearProblem: true);
  if (swapped.onTarget) return swapped;

  final grams = swapped.items
      .where((i) => i.food?.id == to.id)
      .fold(0.0, (a, i) => a + i.grams);
  final eatingOut = {
    for (final MapEntry(key: s, value: items) in day.meals.entries)
      if (items.any((i) => i.isEatingOut)) s: items.first.eatingOut!,
  };
  return planDay(
    DayRequest(
      weekday: day.weekday,
      targets: day.targets,
      cooking: {
        for (final s in day.meals.keys)
          if (!eatingOut.containsKey(s)) s,
      },
      eatingOut: eatingOut,
    ),
    foods,
    leaveOut: {...leaveOut, from.id},
    atLeast: {to.id: grams},
  );
}

// --- Shopping list (Law, 12 Dec, B1, B6, B7) ------------------------------

/// One food to buy for the week.
class ShoppingLine {
  const ShoppingLine({
    required this.food,
    required this.grams,
    required this.cheaper,
  });

  final PlanFood food;

  /// Grams eaten over the week.
  final double grams;

  /// A shop near the favourite one that sells it for less, if any.
  final CheaperShop? cheaper;

  /// What the week's share costs (by grams used, B7).
  double get rm => food.quote.costFor(grams);

  /// Packs bought to have [grams] to eat (more when there are bones or
  /// peel).
  double get packs => grams * 100 / food.quote.ediblePct / food.quote.unitGrams;

  /// Whole packs to buy.
  int get packsToBuy => math.max(1, (packs - 1e-6).ceil());

  /// Whole weeks one pack lasts at this rate, or null if it lasts under 2.
  int? get weeksPerPack => packs <= 0.5 ? (1 / packs).floor() : null;
}

/// A cheaper price at another shop nearby.
class CheaperShop {
  const CheaperShop({
    required this.shop,
    required this.rm,
    required this.share,
    this.km,
  });
  final String shop;

  /// How far it is from the favourite shop, or null for the favourite shop
  /// itself.
  final double? km;

  /// Its price for the same unit as the quote.
  final double rm;

  /// How much less, 0.2 = 20%.
  final double share;
}

/// The week's foods to buy, the biggest spend first.
List<ShoppingLine> shoppingList(WeekPlan plan, PriceBook book) {
  final grams = <String, double>{};
  final foods = <String, PlanFood>{};
  for (final day in plan.days) {
    for (final i in day.items) {
      final f = i.food;
      if (f == null) continue;
      grams[f.id] = (grams[f.id] ?? 0) + i.grams;
      foods[f.id] = f;
    }
  }
  return [
    for (final MapEntry(key: id, value: g) in grams.entries)
      ShoppingLine(
        food: foods[id]!,
        grams: g,
        cheaper: cheaperElsewhere(book, foods[id]!),
      ),
  ]..sort((a, b) => b.rm.compareTo(a.rm));
}

/// The cheapest shop near the favourite one that sells [food] for at
/// least [cheaperElsewhereShare] less than the price used (B6), or null.
/// Only PriceCatcher prices are compared: the user's own price stands.
CheaperShop? cheaperElsewhere(PriceBook book, PlanFood food) {
  final q = food.quote;
  if (q.level == PriceLevel.personal || q.level == PriceLevel.receipt) {
    return null;
  }
  final map = book.maps[food.id];
  if (map == null) return null;
  CheaperShop? best;
  for (final shop in [
    if (book.premiseCode != null)
      (
        code: book.premiseCode!,
        name: book.premiseName ?? 'Your shop',
        km: null,
      ),
    ...book.nearbyShops,
  ]) {
    final s =
        book.snapshots[(map.itemCode, SnapshotLevel.premise, '${shop.code}')];
    if (s == null || shop.name == q.area) continue;
    final age = DateTime(
      book.today.year,
      book.today.month,
      book.today.day,
    ).difference(DateTime.parse(s.asOfDate)).inDays;
    if (age >= premiseMaxAgeDays) continue;
    final share = 1 - s.medianRm / q.rm;
    if (share >= cheaperElsewhereShare &&
        (best == null || share > best.share)) {
      best = CheaperShop(
        shop: shop.name,
        rm: s.medianRm,
        share: share,
        km: shop.km,
      );
    }
  }
  return best;
}

/// The Week Receipt's numbers (item 18, PR 8): what the week costs, split
/// into groceries and eating out, against the weekly budget.
class WeekReceipt {
  const WeekReceipt({
    required this.groceriesRm,
    required this.eatingOutRm,
    required this.proteinG,
    this.budgetRm,
  });

  factory WeekReceipt.of(WeekPlan plan, {double? budgetRm}) => WeekReceipt(
    groceriesRm: plan.groceriesRm,
    eatingOutRm: plan.eatingOutRm,
    proteinG: plan.days.fold(0.0, (a, d) => a + d.total.proteinG),
    budgetRm: budgetRm != null && budgetRm > 0 ? budgetRm : null,
  );

  final double groceriesRm;
  final double eatingOutRm;

  /// Protein over the 7 days, from cooking and eating out.
  final double proteinG;

  /// The weekly food budget, or null when none is set.
  final double? budgetRm;

  double get totalRm => groceriesRm + eatingOutRm;
  double get perDayRm => totalRm / 7;

  /// Grams of protein bought with RM 1 over the week, or null when the
  /// week costs nothing.
  double? get proteinPerRm => totalRm > 0 ? proteinG / totalRm : null;

  /// How far under the budget (negative when over), or null without one.
  double? get underRm => budgetRm == null ? null : budgetRm! - totalRm;

  bool get over => (underRm ?? 0) < 0;
}
