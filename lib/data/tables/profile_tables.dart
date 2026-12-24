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

/// Weekly check-ins (item 16): what was worked out, and the targets before
/// and after. A goal's targets on a day are the latest [CheckInOutcome.accepted]
/// or [CheckInOutcome.auto] row on or before it, or the goal's own when
/// there's none, so past days keep the target they had. Added in schema 7.
class TargetAdjustments extends Table with SyncColumns {
  TextColumn get id => text().clientDefault(newId)();
  TextColumn get goalId => text().references(Goals, #id)();

  /// The day it was answered; new targets apply from this day.
  TextColumn get date => text().check(isIsoDate(date))();
  TextColumn get outcome => textEnum<CheckInOutcome>()();
  TextColumn get reason => textEnum<CheckInReason>().nullable()();

  TextColumn get windowStart => text().check(isIsoDate(windowStart))();
  TextColumn get windowEnd => text().check(isIsoDate(windowEnd))();
  IntColumn get weighIns => integer().check(weighIns.isBiggerOrEqualValue(0))();
  IntColumn get completeDays =>
      integer().check(completeDays.isBiggerOrEqualValue(0))();

  /// The working; all null when there wasn't enough data.
  RealColumn get avgIntakeKcal => real().nullable()();
  RealColumn get trendKgPerWeek => real().nullable()();
  RealColumn get trendWeightKg => real().nullable()();
  RealColumn get measuredBurnKcal => real().nullable()();
  RealColumn get previousBurnKcal => real().nullable()();
  RealColumn get burnKcal => real().nullable()();
  RealColumn get formulaBurnKcal => real().nullable()();

  IntColumn get oldKcal => integer().check(oldKcal.isBiggerThanValue(0))();
  IntColumn get oldProteinG =>
      integer().check(oldProteinG.isBiggerOrEqualValue(0))();
  IntColumn get oldCarbG => integer().check(oldCarbG.isBiggerOrEqualValue(0))();
  IntColumn get oldFatG => integer().check(oldFatG.isBiggerOrEqualValue(0))();
  IntColumn get kcalTarget =>
      integer().check(kcalTarget.isBiggerThanValue(0))();
  IntColumn get proteinG => integer().check(proteinG.isBiggerOrEqualValue(0))();
  IntColumn get carbG => integer().check(carbG.isBiggerOrEqualValue(0))();
  IntColumn get fatG => integer().check(fatG.isBiggerOrEqualValue(0))();

  @override
  Set<Column> get primaryKey => {id};
}

/// Breaks from adaptive targets (injury, travel, …). [endDate] is the last
/// paused day; null while it's still on. Added in schema 7.
class AdaptivePauses extends Table with SyncColumns {
  TextColumn get id => text().clientDefault(newId)();
  TextColumn get startDate => text().check(isIsoDate(startDate))();
  TextColumn get endDate => text().nullable().check(isIsoDate(endDate))();
  TextColumn get reason => textEnum<PauseReason>()();

  @override
  Set<Column> get primaryKey => {id};
}

/// What the user said about a day's log, for adaptive targets: main meals
/// skipped on purpose, or a day that wasn't all logged. Added in schema 7.
class DayMarks extends Table with SyncColumns {
  TextColumn get date => text().check(isIsoDate(date))();
  BoolColumn get skippedBreakfast =>
      boolean().withDefault(const Constant(false))();
  BoolColumn get skippedLunch => boolean().withDefault(const Constant(false))();
  BoolColumn get skippedDinner =>
      boolean().withDefault(const Constant(false))();
  BoolColumn get partlyLogged => boolean().withDefault(const Constant(false))();

  @override
  Set<Column> get primaryKey => {date};
}

/// Small app settings and bookkeeping, e.g. which version of the bundled
/// food list is loaded. Not synced.
class AppMeta extends Table {
  TextColumn get key => text()();
  TextColumn get value => text()();

  @override
  Set<Column> get primaryKey => {key};
}

/// Local reminders (FR-NOTIF-1, 2, 4). Times are minutes after midnight, and
/// say when the reminder comes: a workout's is an hour before the workout.
class Reminders extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get kind => textEnum<ReminderKind>()();

  /// The meal slot for a meal reminder; null otherwise.
  TextColumn get slot => textEnum<MealSlot>().nullable()();

  IntColumn get minuteOfDay =>
      integer().nullable().check(minuteOfDay.isBetweenValues(0, 1439))();
  BoolColumn get enabled => boolean().withDefault(const Constant(true))();

  /// Null for the reminder itself: its switch and usual time. 1 (Monday)
  /// to 7 for one day that differs: another workout time, or a weigh-in day
  /// turned off. Added in schema 8.
  IntColumn get weekday =>
      integer().nullable().check(weekday.isBetweenValues(1, 7))();

  // Only holds for meals: SQLite treats the NULL slots of the other kinds
  // as different, so saveReminder looks for the row first.
  @override
  List<Set<Column>> get uniqueKeys => [
    {kind, slot},
  ];
}
