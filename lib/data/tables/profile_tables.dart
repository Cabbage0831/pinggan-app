// Drift column checks refer to their own column (e.g. `real().check(grams.isBiggerThanValue(0))`),
// which the linter misreads as a getter calling itself.
// ignore_for_file: recursive_getters

import 'package:drift/drift.dart';

import '../enums.dart';
import 'common.dart';

/// The phone's single user: SRS `user` and `profile` merged, since Phase 1
/// has one local user. Always row id 1.
class Profiles extends Table with SyncColumns {
  IntColumn get id => integer().check(id.equals(1))();

  /// Firebase user ID once signed in (Phase 2).
  TextColumn get authUid => text().nullable()();

  TextColumn get sex => textEnum<Sex>()();
  IntColumn get birthYear =>
      integer().check(birthYear.isBetweenValues(1900, 2100))();
  RealColumn get heightCm => real().check(heightCm.isBetweenValues(100, 250))();
  TextColumn get activityLevel => textEnum<ActivityLevel>()();
  IntColumn get trainingDaysPerWeek =>
      integer().check(trainingDaysPerWeek.isBetweenValues(0, 7))();
  TextColumn get unitSystem =>
      textEnum<UnitSystem>().withDefault(Constant(UnitSystem.metric.name))();

  /// Location used to pick local prices (FR-ACC-7).
  TextColumn get state => text()();
  TextColumn get district => text()();
  IntColumn get favouritePremiseCode => integer().nullable()();

  /// Weekly food budget (FR-COST-12); null = no budget.
  RealColumn get weeklyBudgetRm => real().nullable()();

  /// "More on Training Days": training days of the split get 10% more
  /// calories and the other days fewer (item 14). Added in schema 5.
  BoolColumn get moreOnTrainingDays =>
      boolean().withDefault(const Constant(false))();

  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();

  @override
  Set<Column> get primaryKey => {id};
}

/// Goal history. The active goal is the one with the latest [startDate]
/// that isn't deleted ("one active goal", SRS 6.1).
class Goals extends Table with SyncColumns {
  TextColumn get id => text().clientDefault(newId)();
  TextColumn get type => textEnum<GoalType>()();

  /// Size of the weekly change, always ≥ 0; [type] gives the direction.
  RealColumn get rateKgPerWeek =>
      real().check(rateKgPerWeek.isBiggerOrEqualValue(0))();

  IntColumn get kcalTarget =>
      integer().check(kcalTarget.isBiggerThanValue(0))();
  IntColumn get proteinG => integer().check(proteinG.isBiggerOrEqualValue(0))();
  IntColumn get carbG => integer().check(carbG.isBiggerOrEqualValue(0))();
  IntColumn get fatG => integer().check(fatG.isBiggerOrEqualValue(0))();
  TextColumn get startDate => text().check(isIsoDate(startDate))();

  /// The user confirmed the warning to go past a safety limit (FR-ACC-11).
  BoolColumn get limitOverrideAck =>
      boolean().withDefault(const Constant(false))();

  @override
  Set<Column> get primaryKey => {id};
}

/// Body weight log (FR-ACC-8). One entry per day.
class BodyMetrics extends Table with SyncColumns {
  TextColumn get id => text().clientDefault(newId)();
  TextColumn get date => text().check(isIsoDate(date))();
  RealColumn get weightKg => real().check(weightKg.isBetweenValues(20, 400))();
  RealColumn get bodyFatPct =>
      real().nullable().check(bodyFatPct.isBetweenValues(2, 70))();

  @override
  Set<Column> get primaryKey => {id};

  @override
  List<Set<Column>> get uniqueKeys => [
    {date},
  ];
}

/// Small app settings and bookkeeping, e.g. which version of the bundled
/// food list is loaded. Not synced.
class AppMeta extends Table {
  TextColumn get key => text()();
  TextColumn get value => text()();

  @override
  Set<Column> get primaryKey => {key};
}

/// Local reminders (FR-NOTIF-1, 2, 4). Times are minutes after midnight.
class Reminders extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get kind => textEnum<ReminderKind>()();

  /// The meal slot for a meal reminder; null otherwise.
  TextColumn get slot => textEnum<MealSlot>().nullable()();

  IntColumn get minuteOfDay =>
      integer().nullable().check(minuteOfDay.isBetweenValues(0, 1439))();
  BoolColumn get enabled => boolean().withDefault(const Constant(true))();

  @override
  List<Set<Column>> get uniqueKeys => [
    {kind, slot},
  ];
}
