/// The plan's shopping list as a till roll (item 18, PR 8): grouped by
/// where each price comes from, what the week's share costs, what the
/// till will charge for whole packs, and the best protein for the money.
///
/// Pure Dart over a [WeekPlan] and a [PriceBook], so it is easy to test.
library;

import '../data/database.dart';
import 'food_value.dart';
import 'meal_planner.dart';
import 'pricing.dart';

/// Where the prices in one group of the till roll come from.
enum PriceSourceKind {
  /// Prices you set, or from your receipts.
  yours,

  /// Your favourite PriceCatcher shop.
  yourShop,

  /// Another PriceCatcher shop near yours.
  nearbyShop,

  /// District, state or national medians: no one shop.
  median,
}

/// One group of the till roll and its lines.
class TillGroup {
  const TillGroup({
    required this.kind,
    required this.lines,
    this.shop,
    this.km,
  });
  final PriceSourceKind kind;

  /// The shop's name, for [PriceSourceKind.yourShop] and
  /// [PriceSourceKind.nearbyShop].
  final String? shop;

  /// How far a nearby shop is from yours.
  final double? km;
  final List<ShoppingLine> lines;
}

/// The order foods come in inside a group: roughly the way round a shop,
/// protein first since it's most of the bill.
const _aisle = [
  FoodGroup.poultryEggs,
  FoodGroup.redMeat,
  FoodGroup.fishSeafood,
  FoodGroup.packagedProtein,
  FoodGroup.plantProtein,
  FoodGroup.dairy,
  FoodGroup.carbs,
  FoodGroup.vegetables,
  FoodGroup.fruit,
  FoodGroup.fatsExtras,
  FoodGroup.hawker,
];

/// The plan's [shoppingList] in groups: your prices, your shop, nearby
/// shops nearest first, then medians. Inside a group, aisle order, then
/// the biggest spend first.
List<TillGroup> tillRoll(List<ShoppingLine> lines, PriceBook book) {
  final km = {for (final s in book.nearbyShops) s.name: s.km};
  final groups = <(PriceSourceKind, String?), List<ShoppingLine>>{};
  for (final l in lines) {
    final q = l.food.quote;
    final key = switch (q.level) {
      PriceLevel.personal ||
      PriceLevel.receipt ||
      PriceLevel.mealPrice => (PriceSourceKind.yours, null),
      PriceLevel.premise => (PriceSourceKind.yourShop, q.area),
      PriceLevel.nearbyShop => (PriceSourceKind.nearbyShop, q.area),
      PriceLevel.district ||
      PriceLevel.state ||
      PriceLevel.national => (PriceSourceKind.median, null),
    };
    (groups[key] ??= []).add(l);
  }
  // Foods with no group go last.
  int aisle(ShoppingLine l) => switch (l.food.food.foodGroup) {
    final g? => _aisle.indexOf(g),
    null => _aisle.length,
  };

  final result = [
    for (final MapEntry(key: (kind, shop), value: ls) in groups.entries)
      TillGroup(
        kind: kind,
        shop: shop,
        km: shop == null ? null : km[shop],
        lines: [...ls]
          ..sort((a, b) {
            final byAisle = aisle(a).compareTo(aisle(b));
            return byAisle != 0 ? byAisle : b.rm.compareTo(a.rm);
          }),
      ),
  ];
  return result..sort((a, b) {
    final byKind = a.kind.index.compareTo(b.kind.index);
    if (byKind != 0) return byKind;
    return (a.km ?? double.infinity).compareTo(b.km ?? double.infinity);
  });
}

/// Whether the food is weighed out at the till rather than bought in
/// packs: your own prices (their unit is how you priced it, not a pack)
/// and PriceCatcher's per-kg items, like chicken, except the ones sold in
/// a sealed 1 kg pack, like sugar.
bool soldLoose(PriceQuote q) =>
    q.level == PriceLevel.personal ||
    q.level == PriceLevel.receipt ||
    (q.unitLabel == 'kg' && !q.packed);

/// What the till charges for [line]: whole packs, or the weight used when
/// it's [soldLoose].
double tillRm(ShoppingLine line) =>
    soldLoose(line.food.quote) ? line.rm : line.packsToBuy * line.food.quote.rm;

/// The till roll's totals: the week's share, what the shop trip costs,
/// and what's left once [ticked] foods are bought.
({double share, double till, double left}) tillTotals(
  List<ShoppingLine> lines, {
  Set<String> ticked = const {},
}) {
  var share = 0.0, till = 0.0, left = 0.0;
  for (final l in lines) {
    final t = tillRm(l);
    share += l.rm;
    till += t;
    if (!ticked.contains(l.food.id)) left += t;
  }
  return (share: share, till: till, left: left);
}

/// The [n] protein sources on the list with the most protein per ringgit,
/// best first: the same measure and rule as Log Food and Progress, so
/// cheap carbs don't top a protein list.
List<(PlanFood, double)> bestProteinPerRm(
  List<ShoppingLine> lines, {
  int n = 5,
}) {
  final ranked = [
    for (final l in lines)
      if (isProteinSource(l.food.food))
        if (proteinPerRm(l.food.food, l.food.quote) case final v?) (l.food, v),
  ]..sort((a, b) => b.$2.compareTo(a.$2));
  return ranked.take(n).toList();
}
