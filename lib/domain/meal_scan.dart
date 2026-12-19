import '../data/database.dart';
import 'nutrition.dart';

/// How sure Gemini is about a meal photo (Snap Meal, roadmap item 11).
enum ScanConfidence { high, medium, low }

/// One food on the plate: one Gemini saw, with its guess of the cooked
/// weight and what that weight holds, or one the user [added] from their
/// own food list.
class MealScanItem {
  const MealScanItem({
    required this.name,
    required this.grams,
    required this.macros,
    this.food,
    this.cooked = false,
  });

  /// [grams] of [food], picked by the user to add something Gemini missed.
  /// Its numbers come from the food's own per-100 g values, as in Log Food,
  /// not from Gemini.
  factory MealScanItem.fromFood(
    Food food, {
    required double grams,
    bool cooked = false,
  }) {
    final isCooked = cooked && food.cookedYieldFactor != null;
    return MealScanItem(
      name: food.name,
      grams: grams,
      macros: macrosFor(food, grams: grams, cooked: isCooked),
      food: food,
      cooked: isCooked,
    );
  }

  factory MealScanItem.fromJson(Map<String, dynamic> j) => MealScanItem(
    name: _text(j['name']) ?? 'Food',
    grams: _nonNegative(j['grams']),
    macros: Macros(
      kcal: _nonNegative(j['kcal']),
      proteinG: _nonNegative(j['proteinG']),
      carbG: _nonNegative(j['carbG']),
      fatG: _nonNegative(j['fatG']),
    ),
  );

  final String name;

  /// For a dish, the weight of its portion of the nominal plate
  /// ([dishPlateGrams]), not a weighed amount.
  final double grams;
  final Macros macros;

  /// The user's food this item was added from; null for one Gemini saw.
  final Food? food;

  /// [grams] is a cooked weight, counted through the food's yield factor.
  final bool cooked;

  /// Added by the user from their foods, not seen by Gemini. Its weight is
  /// what the user entered, not a guess.
  bool get added => food != null;

  /// One of the user's dishes: its amount is a portion, not grams.
  bool get isDish => food?.kind == FoodKind.dish;

  /// How much is on the plate, for the review list: "Regular" for a dish,
  /// "50 g" or "120 g cooked" for a food the user added, "~150 g" for
  /// Gemini's guess. Null when Gemini gave no weight.
  String? get amountText {
    if (isDish) return dishPortionName(grams);
    if (grams <= 0) return null;
    final g = '${grams.round()} g';
    if (!added) return '~$g';
    return cooked ? '$g cooked' : g;
  }

  /// The same food at another weight: its nutrition scales with it. An item
  /// Gemini gave no weight for can't be scaled and stays as it is.
  MealScanItem withGrams(double newGrams) {
    final source = food;
    if (newGrams < 0) return this;
    if (source != null) {
      return MealScanItem.fromFood(source, grams: newGrams, cooked: cooked);
    }
    if (grams <= 0) return this;
    final f = newGrams / grams;
    return MealScanItem(
      name: name,
      grams: newGrams,
      macros: Macros(
        kcal: macros.kcal * f,
        proteinG: macros.proteinG * f,
        carbG: macros.carbG * f,
        fatG: macros.fatG * f,
      ),
    );
  }
}

/// What Gemini made of a meal photo.
class MealScan {
  const MealScan({
    this.isFood = true,
    this.dishName = '',
    this.items = const [],
    this.confidence = ScanConfidence.medium,
    this.notes,
    this.model,
  });

  /// Reads the JSON the meal prompt asks for. Items with no name, no weight
  /// and no calories are dropped; numbers below zero count as zero.
  factory MealScan.fromJson(Map<String, dynamic> j, {String? model}) =>
      MealScan(
        isFood: j['isFood'] != false,
        dishName: _text(j['dishName']) ?? '',
        items: [
          for (final i in (j['items'] as List?) ?? const [])
            if (i is Map<String, dynamic>) MealScanItem.fromJson(i),
        ].where((i) => i.grams > 0 || i.macros.kcal > 0).toList(),
        confidence: switch ('${j['confidence']}'.toLowerCase()) {
          'high' => ScanConfidence.high,
          'low' => ScanConfidence.low,
          _ => ScanConfidence.medium,
        },
        notes: _text(j['notes']),
        model: model,
      );

  final bool isFood;
  final String dishName;
  final List<MealScanItem> items;
  final ScanConfidence confidence;
  final String? notes;

  /// The Gemini model that answered (the Worker's X-Pinggan-Model header),
  /// e.g. "gemini-3.5-flash-lite" when Flash was used up for the day.
  final String? model;

  /// Answered by the lighter fallback model.
  bool get byLiteModel => model?.contains('lite') ?? false;

  /// The whole plate: the items added up (the app doesn't trust Gemini's own
  /// total, so editing an item changes it).
  Macros get total => totalOfItems(items);
}

Macros totalOfItems(Iterable<MealScanItem> items) => items.fold(
  Macros.zero,
  (sum, i) => Macros(
    kcal: sum.kcal + i.macros.kcal,
    proteinG: sum.proteinG + i.macros.proteinG,
    carbG: sum.carbG + i.macros.carbG,
    fatG: sum.fatG + i.macros.fatG,
  ),
);

/// The average plate of several scans of the same dish. A dish scanned
/// again keeps each day's own numbers in that day's entry, while the dish
/// itself (used when it's logged without a photo) becomes the average, which
/// also evens out Gemini's guessing.
Macros averagePlate(Iterable<Macros> plates) {
  final list = plates.toList();
  if (list.isEmpty) return Macros.zero;
  final sum = list.fold(
    Macros.zero,
    (s, m) => Macros(
      kcal: s.kcal + m.kcal,
      proteinG: s.proteinG + m.proteinG,
      carbG: s.carbG + m.carbG,
      fatG: s.fatG + m.fatG,
    ),
  );
  final n = list.length;
  return Macros(
    kcal: sum.kcal / n,
    proteinG: sum.proteinG / n,
    carbG: sum.carbG / n,
    fatG: sum.fatG / n,
  );
}

/// The user's dish that a scanned dish name stands for: the same name,
/// ignoring case, spaces and punctuation. Gemini is given the user's dish
/// names and asked to reuse one when it fits, so a match is usually exact.
T? matchDish<T>(String scanned, Iterable<T> dishes, String Function(T) name) {
  final key = _key(scanned);
  if (key.isEmpty) return null;
  for (final d in dishes) {
    if (_key(name(d)) == key) return d;
  }
  return null;
}

String _key(String s) => s.toLowerCase().replaceAll(RegExp(r'[^a-z0-9]'), '');

double _nonNegative(Object? v) {
  final n = switch (v) {
    final num n when n.isFinite => n.toDouble(),
    final String s => double.tryParse(s.trim()) ?? 0,
    _ => 0.0,
  };
  return n < 0 ? 0 : n;
}

String? _text(Object? v) {
  if (v is! String) return null;
  final s = v.trim();
  return s.isEmpty || s.toLowerCase() == 'null' ? null : s;
}
