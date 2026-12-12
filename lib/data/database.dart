import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

import 'enums.dart';
import 'tables/common.dart';
import 'tables/food_tables.dart';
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
    // Food and logging
    Foods,
    FoodServings,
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
  ],
)
class AppDatabase extends _$AppDatabase {
  /// Opens the database file on the phone. Tests pass an in-memory executor.
  AppDatabase([QueryExecutor? executor])
    : super(executor ?? driftDatabase(name: 'pinggan'));

  @override
  int get schemaVersion => 4;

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
    },
    beforeOpen: (details) async {
      // SQLite leaves foreign keys off unless asked, per connection.
      await customStatement('PRAGMA foreign_keys = ON');
    },
  );
}
