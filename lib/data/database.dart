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
///   dart run build_runner build --delete-conflicting-outputs
/// and, once the app has shipped, bump [schemaVersion] and add a migration.
@DriftDatabase(
  tables: [
    // Profile and goals
    Profiles,
    Goals,
    BodyMetrics,
    Reminders,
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
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    beforeOpen: (details) async {
      // SQLite leaves foreign keys off unless asked, per connection.
      await customStatement('PRAGMA foreign_keys = ON');
    },
  );
}
