// Drift column checks refer to their own column (e.g. `real().check(grams.isBiggerThanValue(0))`),
// which the linter misreads as a getter calling itself.
// ignore_for_file: recursive_getters

import 'package:drift/drift.dart';

import '../enums.dart';
import 'common.dart';

/// Nutrition per 100 g. Bundled foods use stable IDs from their source
/// (e.g. `usda:171077`, `myfcd:...`) so app updates can upsert them; custom
/// foods get a random ID and sync (SRS 6.1).
class Foods extends Table with SyncColumns {
  TextColumn get id => text().clientDefault(newId)();
  TextColumn get name => text().withLength(min: 1, max: 120)();

  /// Maker of a packaged food, e.g. "Gardenia" (FR-LOG-10).
  TextColumn get brand => text().nullable().withLength(max: 60)();
  TextColumn get source => textEnum<FoodSource>()();
  TextColumn get kind => textEnum<FoodKind>()();

  /// Null for the user's own foods unless they pick one.
  TextColumn get foodGroup => textEnum<FoodGroup>().nullable()();

  RealColumn get kcal100g => real().check(kcal100g.isBetweenValues(0, 900))();
  RealColumn get protein100g =>
      real().check(protein100g.isBetweenValues(0, 100))();
  RealColumn get carb100g => real().check(carb100g.isBetweenValues(0, 100))();
  RealColumn get fat100g => real().check(fat100g.isBetweenValues(0, 100))();

  // Optional extras printed on nutrition labels (FR-LOG-10).
  RealColumn get sugar100g =>
      real().nullable().check(sugar100g.isBetweenValues(0, 100))();
  RealColumn get fibre100g =>
      real().nullable().check(fibre100g.isBetweenValues(0, 100))();

  /// Milligrams per 100 g (labels print sodium in mg).
  RealColumn get sodiumMg100g =>
      real().nullable().check(sodiumMg100g.isBetweenValues(0, 100000))();

  /// Share of the bought weight that is eaten (bones, shells, peel).
  RealColumn get ediblePortionPct => real()
      .withDefault(const Constant(100.0))
      .check(
        ediblePortionPct.isBiggerThanValue(0) &
            ediblePortionPct.isSmallerOrEqualValue(100),
      )();

  /// Cooked weight ÷ raw weight, where the source gives one (FR-LOG-4).
  RealColumn get cookedYieldFactor =>
      real().nullable().check(cookedYieldFactor.isBiggerThanValue(0))();

  /// Grams per millilitre, for foods logged in ml (FR-LOG-2).
  RealColumn get densityGPerMl =>
      real().nullable().check(densityGPerMl.isBiggerThanValue(0))();

  /// Carbs and fat were filled in from the calories, not entered (a quick
  /// estimate of a dish eaten out). Added in schema 2.
  BoolColumn get macrosEstimated =>
      boolean().withDefault(const Constant(false))();

  /// Other names search also matches, comma-separated, e.g. "chicken fillet,
  /// isi ayam" for chicken breast. Set for bundled foods. Added in schema 4.
  TextColumn get searchNames => text().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

/// Named servings, e.g. "1 egg" = 50 g (FR-LOG-2).
class FoodServings extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get foodId =>
      text().references(Foods, #id, onDelete: KeyAction.cascade)();
  TextColumn get name => text().withLength(min: 1, max: 60)();
  RealColumn get grams => real().check(grams.isBiggerThanValue(0))();

  @override
  List<Set<Column>> get uniqueKeys => [
    {foodId, name},
  ];
}

/// Barcodes the user has scanned, each opening one food (FR-LOG-13). A food
/// can have several, e.g. a single bar and its box. Added in schema 9.
class FoodBarcodes extends Table {
  /// 13 digits, as `productBarcode` writes them.
  TextColumn get barcode => text().withLength(min: 13, max: 13)();
  TextColumn get foodId =>
      text().references(Foods, #id, onDelete: KeyAction.cascade)();
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();

  @override
  Set<Column> get primaryKey => {barcode};
}

/// Recipes from ingredients (FR-LOG-6).
class Recipes extends Table with SyncColumns {
  TextColumn get id => text().clientDefault(newId)();
  TextColumn get name => text().withLength(min: 1, max: 120)();
  RealColumn get cookedWeightG =>
      real().check(cookedWeightG.isBiggerThanValue(0))();
  IntColumn get servings => integer().check(servings.isBiggerThanValue(0))();

  @override
  Set<Column> get primaryKey => {id};
}

class RecipeItems extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get recipeId =>
      text().references(Recipes, #id, onDelete: KeyAction.cascade)();
  TextColumn get foodId => text().references(Foods, #id)();
  RealColumn get grams => real().check(grams.isBiggerThanValue(0))();
}

/// Meals saved for one-tap re-logging (FR-LOG-7). Not in the SRS entity
/// list, but needed for the "Save as a meal" button.
class SavedMeals extends Table with SyncColumns {
  TextColumn get id => text().clientDefault(newId)();
  TextColumn get name => text().withLength(min: 1, max: 120)();

  @override
  Set<Column> get primaryKey => {id};
}

class SavedMealItems extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get savedMealId =>
      text().references(SavedMeals, #id, onDelete: KeyAction.cascade)();
  TextColumn get foodId => text().nullable().references(Foods, #id)();
  TextColumn get recipeId => text().nullable().references(Recipes, #id)();
  RealColumn get grams => real().check(grams.isBiggerThanValue(0))();
  BoolColumn get isCooked => boolean().withDefault(const Constant(false))();

  @override
  List<String> get customConstraints => [
    'CHECK ((food_id IS NULL) <> (recipe_id IS NULL))',
  ];
}

/// The price paid for a meal eaten out (FR-COST-13). Its entries point here
/// and share the price by calories (FR-COST-14).
class MealPayments extends Table with SyncColumns {
  TextColumn get id => text().clientDefault(newId)();
  TextColumn get date => text().check(isIsoDate(date))();
  TextColumn get slot => textEnum<MealSlot>()();
  RealColumn get priceRm => real().check(priceRm.isBiggerOrEqualValue(0))();

  @override
  Set<Column> get primaryKey => {id};
}

/// One logged food or recipe. Nutrition and cost are SNAPSHOTTED when saved,
/// so past days don't change when prices or foods update (SRS 6.1).
@DataClassName('MealEntry')
@TableIndex(name: 'meal_entries_date', columns: {#date})
class MealEntries extends Table with SyncColumns {
  TextColumn get id => text().clientDefault(newId)();
  TextColumn get date => text().check(isIsoDate(date))();
  TextColumn get slot => textEnum<MealSlot>()();

  TextColumn get foodId => text().nullable().references(Foods, #id)();
  TextColumn get recipeId => text().nullable().references(Recipes, #id)();

  /// Name at save time, so the entry still reads right if the food changes.
  TextColumn get name => text()();

  RealColumn get grams => real().check(grams.isBiggerThanValue(0))();
  BoolColumn get isCooked => boolean().withDefault(const Constant(false))();

  RealColumn get kcal => real().check(kcal.isBiggerOrEqualValue(0))();
  RealColumn get proteinG => real().check(proteinG.isBiggerOrEqualValue(0))();
  RealColumn get carbG => real().check(carbG.isBiggerOrEqualValue(0))();
  RealColumn get fatG => real().check(fatG.isBiggerOrEqualValue(0))();

  /// Null when no price could be found and the user skipped entering one.
  RealColumn get costRm =>
      real().nullable().check(costRm.isBiggerOrEqualValue(0))();
  TextColumn get priceLevel => textEnum<PriceLevel>().nullable()();
  TextColumn get priceDate => text().nullable().check(isIsoDate(priceDate))();

  TextColumn get costMethod => textEnum<CostMethod>().withDefault(
    Constant(CostMethod.ingredients.name),
  )();
  TextColumn get mealPaymentId => text().nullable().references(
    MealPayments,
    #id,
    onDelete: KeyAction.setNull,
  )();
  TextColumn get inputMethod =>
      textEnum<InputMethod>().withDefault(Constant(InputMethod.manual.name))();

  /// File name of the meal's photo in the app's photo folder, for meals
  /// logged with Snap Meal (roadmap item 11). Null when there's none or it
  /// was auto-deleted. Added in schema 3.
  TextColumn get photo => text().nullable()();

  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();

  @override
  Set<Column> get primaryKey => {id};

  @override
  List<String> get customConstraints => [
    'CHECK ((food_id IS NULL) <> (recipe_id IS NULL))',
  ];
}
