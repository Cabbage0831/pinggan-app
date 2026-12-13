// Drift column checks refer to their own column (e.g. `real().check(grams.isBiggerThanValue(0))`),
// which the linter misreads as a getter calling itself.
// ignore_for_file: recursive_getters

import 'package:drift/drift.dart';

import '../enums.dart';
import 'common.dart';
import 'food_tables.dart';

/// A saved meal plan (roadmap item 14): a 7-day template the user can
/// follow any week. At most one is [followed] at a time.
class MealPlans extends Table with SyncColumns {
  TextColumn get id => text().clientDefault(newId)();
  TextColumn get name => text().withLength(min: 1, max: 60)();
  BoolColumn get followed => boolean().withDefault(const Constant(false))();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();

  @override
  Set<Column> get primaryKey => {id};
}

/// One line of a plan: grams of a food in a meal on a weekday, or a meal
/// eaten out with what it's expected to be. Prices aren't stored: a plan
/// is costed with the prices of the day it's opened (Law, 12 Dec, C5).
@TableIndex(name: 'meal_plan_items_plan', columns: {#planId})
class MealPlanItems extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get planId =>
      text().references(MealPlans, #id, onDelete: KeyAction.cascade)();

  /// 1 = Monday … 7 = Sunday.
  IntColumn get weekday => integer().check(weekday.isBetweenValues(1, 7))();
  TextColumn get slot => textEnum<MealSlot>()();

  /// Order within the meal.
  IntColumn get position => integer().withDefault(const Constant(0))();

  TextColumn get foodId => text().nullable().references(Foods, #id)();

  /// Raw grams eaten; 0 for a meal eaten out.
  RealColumn get grams => real().check(grams.isBiggerOrEqualValue(0))();

  /// A meal eaten out: what it's expected to be (C1).
  RealColumn get eatingOutKcal => real().nullable()();
  RealColumn get eatingOutProteinG => real().nullable()();
  RealColumn get eatingOutPriceRm => real().nullable()();

  @override
  List<String> get customConstraints => [
    'CHECK ((food_id IS NULL) <> (eating_out_kcal IS NULL))',
  ];
}
