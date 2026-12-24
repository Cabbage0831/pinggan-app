import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

import 'enums.dart';
import 'tables/common.dart';
import 'tables/food_tables.dart';
import 'tables/plan_tables.dart';
import 'tables/price_tables.dart';
import 'tables/profile_tables.dart';
import 'tables/workout_tables.dart';

export 'enums.dart';
export 'tables/common.dart' show newId;

part 'database.g.dart';

/// The app's local SQLite database: the main copy of all user data (SRS 3.10).
///
/// After changing any table, run:
///   dart run build_runner build
/// then bump [schemaVersion] and add a step to [migration]: phones already
/// hold real data.
@DriftDatabase(
  tables: [
    // Profile and goals
    Profiles,
    Goals,
    BodyMetrics,
    Reminders,
    AppMeta,
    // Adaptive targets (item 16)
    TargetAdjustments,
    AdaptivePauses,
    DayMarks,
    // Food and logging
    Foods,
    FoodServings,
    FoodBarcodes,
    Recipes,
    RecipeItems,
    SavedMeals,
    SavedMealItems,
    MealPayments,
    MealEntries,
    // Prices
    PcItems,
    PcPremises,
    FoodPriceMaps,
    PriceSnapshots,
    PriceOverrides,
    Receipts,
    ReceiptLines,
    // Training
    Exercises,
    Splits,
    SplitDays,
    SplitExercises,
    WorkoutSessions,
    SetLogs,
    // Meal plans (item 14)
    MealPlans,
    MealPlanItems,
  ],
)
class AppDatabase extends _$AppDatabase {
  /// Opens the database file on the phone. Tests pass an in-memory executor.
  AppDatabase([QueryExecutor? executor])
    : super(executor ?? driftDatabase(name: 'pinggan'));

  @override
  int get schemaVersion => 9;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) => m.createAll(),
    onUpgrade: (m, from, to) async {
      // 2: dishes eaten out can have estimated carbs and fat.
      if (from < 2) await m.addColumn(foods, foods.macrosEstimated);
      // 3: a meal logged from a photo keeps the photo (Snap Meal).
      if (from < 3) await m.addColumn(mealEntries, mealEntries.photo);
      // 4: bundled foods have other names to search by (food list v5).
      if (from < 4) await m.addColumn(foods, foods.searchNames);
      // 5: meal plans, and more calories on training days (item 14).
      if (from < 5) {
        await m.addColumn(profiles, profiles.moreOnTrainingDays);
        await m.createTable(mealPlans);
        await m.createTable(mealPlanItems);
        await m.createIndex(mealPlanItemsPlan);
      }
      // 6: moving training days to other weekdays restarts the rolling
      // calendar.
      if (from < 6) await m.addColumn(splits, splits.queueStart);
      // 7: weekly check-ins, pauses and day marks (item 16).
      if (from < 7) {
        await m.createTable(targetAdjustments);
        await m.createTable(adaptivePauses);
        await m.createTable(dayMarks);
      }
      // 8: reminders can differ by weekday (item 12).
      if (from < 8) await m.addColumn(reminders, reminders.weekday);
      // 9: foods can be found by barcode (FR-LOG-13).
      if (from < 9) await m.createTable(foodBarcodes);
    },
    beforeOpen: (details) async {
      // SQLite leaves foreign keys off unless asked, per connection.
      await customStatement('PRAGMA foreign_keys = ON');
    },
  );
}
