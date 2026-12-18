/// Value for money on Log Food (item 18, PR 4): grams of protein per
/// ringgit, higher is better.
///
/// Pure Dart over foods and a [PriceBook], so it is easy to test. The
/// screen loads the foods and prices; this decides which are good value.
library;

import '../data/database.dart';
import 'pricing.dart';

/// A food counts as a protein source when at least this share of its
/// calories comes from protein. Without it, cheap carbs win: raw rice has
/// about 7 g protein per 100 g at about RM 0.30, so roughly 23 g per
/// ringgit, more than chicken. Eggs are about 35%, chicken breast 75%,
/// tempe 40%, milk 21%; rice is 8%, bread 14% and peanuts 17%.
const minProteinKcalShare = 0.20;

/// The best share of protein sources by g per RM gets the Good Value pill.
const goodValueShare = 0.25;

/// Fewer protein sources with a price than this and no food is marked: a
/// "top quarter" of two or three foods says nothing.
const minFoodsForGoodValue = 4;

/// Grams of protein bought with RM 1, or null when the food has no price,
/// no protein, or a zero price.
double? proteinPerRm(Food food, PriceQuote? quote) {
  if (quote == null || food.protein100g <= 0) return null;
  final per100g = quote.per100g;
  if (!per100g.isFinite || per100g <= 0) return null;
  return food.protein100g / per100g;
}

/// Whether at least [minProteinKcalShare] of the food's calories come from
/// protein (4 kcal per gram).
bool isProteinSource(Food food) =>
    food.kcal100g > 0 &&
    food.protein100g * 4 / food.kcal100g >= minProteinKcalShare;

/// Grams of protein per ringgit for every priced protein source, worked
/// out once per price book. Built over all foods, not the ones on screen,
/// so a food's pill doesn't come and go as the search changes.
class FoodValues {
  FoodValues._(this._values, this.goodValueFrom);

  /// Values for [foods] priced with [book].
  factory FoodValues.from(Iterable<Food> foods, PriceBook book) {
    final values = <String, double>{
      for (final f in foods.where(isProteinSource))
        f.id: ?proteinPerRm(f, book.quoteFor(f)),
    };
    return FoodValues._(values, goodValueCutOff(values.values));
  }

  /// No values: nothing is good value.
  static final empty = FoodValues._(const {}, null);

  final Map<String, double> _values;

  /// The lowest g per RM that still counts as good value, or null when
  /// too few foods have a value.
  final double? goodValueFrom;

  /// The food's g protein per RM, or null when it isn't a priced protein
  /// source.
  double? valueOf(Food food) => _values[food.id];

  /// Whether the food is in the best [goodValueShare] of protein sources.
  bool isGoodValue(Food food) {
    final v = valueOf(food);
    final from = goodValueFrom;
    return v != null && from != null && v >= from;
  }

  /// [foods] that have a value, best value first. Ties go by name.
  List<Food> bestFirst(Iterable<Food> foods) {
    final priced = [
      for (final f in foods)
        if (_values.containsKey(f.id)) f,
    ];
    return priced..sort((a, b) {
      final byValue = _values[b.id]!.compareTo(_values[a.id]!);
      return byValue != 0 ? byValue : a.name.compareTo(b.name);
    });
  }
}

/// The value at the top [goodValueShare] of [values] (the upper quartile),
/// or null with fewer than [minFoodsForGoodValue] values. Foods level with
/// the cut-off are included.
double? goodValueCutOff(Iterable<double> values) {
  if (values.length < minFoodsForGoodValue) return null;
  final sorted = values.toList()..sort((a, b) => b.compareTo(a));
  final count = (sorted.length * goodValueShare).ceil();
  return sorted[count - 1];
}
