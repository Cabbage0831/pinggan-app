import '../data/database.dart';

/// Energy in one kilocalorie, for labels that print kJ only.
const kjPerKcal = 4.184;

class Macros {
  const Macros({
    required this.kcal,
    required this.proteinG,
    required this.carbG,
    required this.fatG,
  });

  static const zero = Macros(kcal: 0, proteinG: 0, carbG: 0, fatG: 0);

  final double kcal;
  final double proteinG;
  final double carbG;
  final double fatG;

  Macros operator +(Macros o) => Macros(
    kcal: kcal + o.kcal,
    proteinG: proteinG + o.proteinG,
    carbG: carbG + o.carbG,
    fatG: fatG + o.fatG,
  );

  Macros scaled(double factor) => Macros(
    kcal: kcal * factor,
    proteinG: proteinG * factor,
    carbG: carbG * factor,
    fatG: fatG * factor,
  );

  @override
  String toString() => 'Macros($kcal kcal, P$proteinG C$carbG F$fatG)';
}

/// Raw-weight equivalent of what was weighed (FR-LOG-4). Foods store raw
/// values; a cooked weight is divided by the food's cooked-yield factor.
/// Foods without a factor are taken as weighed.
double rawGrams({
  required double grams,
  required bool cooked,
  double? cookedYieldFactor,
}) => cooked && cookedYieldFactor != null ? grams / cookedYieldFactor : grams;

/// Calories and macros for [grams] of [food] (FR-LOG-3).
Macros macrosFor(Food food, {required double grams, bool cooked = false}) {
  final raw = rawGrams(
    grams: grams,
    cooked: cooked,
    cookedYieldFactor: food.cookedYieldFactor,
  );
  return Macros(
    kcal: food.kcal100g,
    proteinG: food.protein100g,
    carbG: food.carb100g,
    fatG: food.fat100g,
  ).scaled(raw / 100);
}

/// Totals for a list of logged entries (their saved snapshots).
Macros totalOf(Iterable<MealEntry> entries) => entries.fold(
  Macros.zero,
  (sum, e) =>
      sum +
      Macros(kcal: e.kcal, proteinG: e.proteinG, carbG: e.carbG, fatG: e.fatG),
);

/// Which column of a nutrition label was copied (FR-LOG-10).
enum LabelBasis { per100g, perServing }

/// Values as printed on a label, in the column the user copied.
class LabelValues {
  const LabelValues({
    required this.energy,
    required this.energyInKj,
    required this.proteinG,
    required this.carbG,
    required this.fatG,
    this.sugarG,
    this.fibreG,
    this.sodiumMg,
  });

  final double energy;
  final bool energyInKj;
  final double proteinG;
  final double carbG;
  final double fatG;
  final double? sugarG;
  final double? fibreG;
  final double? sodiumMg;
}

/// Label values converted to per 100 g, as foods are stored.
class Per100g {
  const Per100g({
    required this.kcal,
    required this.proteinG,
    required this.carbG,
    required this.fatG,
    this.sugarG,
    this.fibreG,
    this.sodiumMg,
  });

  final double kcal;
  final double proteinG;
  final double carbG;
  final double fatG;
  final double? sugarG;
  final double? fibreG;
  final double? sodiumMg;
}

/// Converts a label column to per 100 g. [servingGrams] is required when
/// [basis] is per serving.
Per100g labelToPer100g(
  LabelValues v, {
  required LabelBasis basis,
  double? servingGrams,
}) {
  if (basis == LabelBasis.perServing &&
      (servingGrams == null || servingGrams <= 0)) {
    throw ArgumentError.value(
      servingGrams,
      'servingGrams',
      'needed for a per-serving label',
    );
  }
  final f = basis == LabelBasis.per100g ? 1.0 : 100 / servingGrams!;
  double? opt(double? x) => x == null ? null : x * f;
  final kcal = v.energyInKj ? v.energy / kjPerKcal : v.energy;
  return Per100g(
    kcal: kcal * f,
    proteinG: v.proteinG * f,
    carbG: v.carbG * f,
    fatG: v.fatG * f,
    sugarG: opt(v.sugarG),
    fibreG: opt(v.fibreG),
    sodiumMg: opt(v.sodiumMg),
  );
}

/// RM per 100 g from a pack size and the price paid.
double pricePer100g({required double packGrams, required double priceRm}) =>
    priceRm / packGrams * 100;

/// Dishes eaten out are stored per 100 g of a nominal plate, so S/M/L
/// portions scale them. The weight is a convention, not a measurement.
const dishPlateGrams = 400.0;

/// Portions offered for a dish, as shares of a regular plate.
const dishPortions = [('Small', 0.75), ('Regular', 1.0), ('Large', 1.4)];

/// "Regular" for a dish entry of a regular plate's weight, "1.2 plates" for
/// one changed by hand.
String dishPortionName(double grams) {
  for (final (name, share) in dishPortions) {
    if ((grams - share * dishPlateGrams).abs() < 1) return name;
  }
  final n = (grams / dishPlateGrams).toStringAsFixed(1);
  final shown = n.endsWith('.0') ? n.substring(0, n.length - 2) : n;
  return '$shown plate${shown == '1' ? '' : 's'}';
}

/// Per 100 g of the nominal plate, from a whole plate's totals.
Per100g dishPer100g(Macros plate) {
  const f = 100 / dishPlateGrams;
  return Per100g(
    kcal: plate.kcal * f,
    proteinG: plate.proteinG * f,
    carbG: plate.carbG * f,
    fatG: plate.fatG * f,
  );
}

/// Most sodium a food can have per 100 g: pure salt, at 400 mg of sodium a
/// gram (as labels convert it).
const maxSodiumMg100g = 40000;

/// Most a quick estimate accepts for one plate.
const maxDishKcal = 3000.0;

/// Most grams of protein, carbs or fat one plate can hold: a dish is kept
/// per 100 g of a [dishPlateGrams] plate, and no food has more than 100 g
/// of one nutrient in 100 g.
const maxDishMacroG = dishPlateGrams;

/// Whether a plate's protein, carbs or fat can't fit on one plate.
bool overfullPlate(Macros plate) =>
    [plate.proteinG, plate.carbG, plate.fatG].any((g) => g > maxDishMacroG);

/// A whole plate from a quick estimate: calories and protein, with carbs and
/// fat when known. Blank ones are filled from the calories that protein
/// leaves, split as a typical hawker plate (about 50% of calories from carbs
/// and 35% from fat). Throws [ArgumentError] when the numbers can't be right,
/// including when a nutrient wouldn't fit on one plate.
({Macros plate, bool estimated}) estimateDish({
  required double kcal,
  required double proteinG,
  double? carbG,
  double? fatG,
}) {
  if (kcal <= 0 || kcal > maxDishKcal) {
    throw ArgumentError.value(kcal, 'kcal', 'must be 1 to $maxDishKcal');
  }
  if (proteinG < 0 || (carbG ?? 0) < 0 || (fatG ?? 0) < 0) {
    throw ArgumentError('Grams can\'t be negative');
  }
  // Labels round, so allow 10% over before calling the numbers impossible.
  final known = 4 * proteinG + 4 * (carbG ?? 0) + 9 * (fatG ?? 0);
  if (known > kcal * 1.1) {
    throw ArgumentError('More protein, carbs and fat than the calories allow');
  }
  final rest = (kcal - known).clamp(0.0, kcal);
  final carbs = carbG ?? (fatG == null ? rest * 50 / 85 : rest) / 4;
  final fat = fatG ?? (carbG == null ? rest * 35 / 85 : rest) / 9;
  final plate = Macros(kcal: kcal, proteinG: proteinG, carbG: carbs, fatG: fat);
  if (overfullPlate(plate)) {
    throw ArgumentError(
      'Over ${maxDishMacroG.round()} g of protein, carbs or fat on one plate. '
      'Add the carbs or fat you know',
    );
  }
  return (plate: plate, estimated: carbG == null || fatG == null);
}

/// Meal slot to suggest from the time of day.
MealSlot slotForTime(DateTime t) {
  final h = t.hour + t.minute / 60;
  if (h < 11) return MealSlot.breakfast;
  if (h < 15) return MealSlot.lunch;
  if (h < 18) return MealSlot.snack;
  return MealSlot.dinner;
}

/// Grams the amount sheet starts at for [food]: a Regular plate for a
/// dish, the first serving of the user's own food, else 100 g.
double startGrams(Food food, List<FoodServing> servings) =>
    food.kind == FoodKind.dish
    ? dishPlateGrams
    : servings.isNotEmpty && food.source == FoodSource.custom
    ? servings.first.grams
    : 100;
