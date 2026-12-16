// Drift column checks refer to their own column (e.g. `real().check(grams.isBiggerThanValue(0))`),
// which the linter misreads as a getter calling itself.
// ignore_for_file: recursive_getters

import 'package:drift/drift.dart';

import '../enums.dart';
import 'common.dart';

/// Stores a list of muscles as comma-separated names.
class MuscleListConverter extends TypeConverter<List<Muscle>, String> {
  const MuscleListConverter();

  @override
  List<Muscle> fromSql(String fromDb) => fromDb.isEmpty
      ? const []
      : fromDb.split(',').map(Muscle.values.byName).toList();

  @override
  String toSql(List<Muscle> value) => value.map((m) => m.name).join(',');
}

/// Exercise library (FR-SPLIT-3, 9). Bundled exercises use stable IDs
/// (e.g. `ex:bench_press`); custom ones get a random ID and sync.
class Exercises extends Table with SyncColumns {
  TextColumn get id => text().clientDefault(newId)();
  TextColumn get name => text().withLength(min: 1, max: 80)();
  TextColumn get primaryMuscle => textEnum<Muscle>()();
  TextColumn get secondaryMuscles =>
      text().map(const MuscleListConverter()).withDefault(const Constant(''))();
  TextColumn get equipment => textEnum<Equipment>()();
  BoolColumn get isCustom => boolean().withDefault(const Constant(false))();

  @override
  Set<Column> get primaryKey => {id};
}

/// A split, with an optional 4–8 week mesocycle (FR-SPLIT-7).
class Splits extends Table with SyncColumns {
  TextColumn get id => text().clientDefault(newId)();
  TextColumn get name => text().withLength(min: 1, max: 80)();
  IntColumn get weeks =>
      integer().nullable().check(weeks.isBetweenValues(4, 8))();
  IntColumn get deloadWeek =>
      integer().nullable().check(deloadWeek.isBetweenValues(1, 8))();
  BoolColumn get isActive => boolean().withDefault(const Constant(false))();
  TextColumn get startDate => text().nullable().check(isIsoDate(startDate))();

  /// Roll missed days forward instead of skipping them (FR-SPLIT-6).
  BoolColumn get rollMissedDays =>
      boolean().withDefault(const Constant(false))();

  /// 'YYYY-MM-DD' the rolling calendar counts from, when later than
  /// [startDate]: the day training days last moved to other weekdays.
  TextColumn get queueStart => text().nullable().check(isIsoDate(queueStart))();

  @override
  Set<Column> get primaryKey => {id};
}

/// One day of a split, training or named rest day (FR-SPLIT-2, 6).
class SplitDays extends Table with SyncColumns {
  TextColumn get id => text().clientDefault(newId)();
  TextColumn get splitId =>
      text().references(Splits, #id, onDelete: KeyAction.cascade)();
  IntColumn get position => integer()();
  TextColumn get name => text().withLength(min: 1, max: 40)();

  /// 1 = Monday … 7 = Sunday (Dart's DateTime.weekday); null = unscheduled.
  IntColumn get weekday =>
      integer().nullable().check(weekday.isBetweenValues(1, 7))();
  BoolColumn get isRest => boolean().withDefault(const Constant(false))();

  @override
  Set<Column> get primaryKey => {id};
}

/// An exercise's targets on a split day (FR-SPLIT-4).
class SplitExercises extends Table with SyncColumns {
  TextColumn get id => text().clientDefault(newId)();
  TextColumn get splitDayId =>
      text().references(SplitDays, #id, onDelete: KeyAction.cascade)();
  TextColumn get exerciseId => text().references(Exercises, #id)();
  IntColumn get position => integer()();
  IntColumn get sets => integer().check(sets.isBetweenValues(1, 20))();
  IntColumn get repMin => integer().check(repMin.isBiggerThanValue(0))();
  IntColumn get repMax => integer().check(repMax.isBiggerThanValue(0))();
  RealColumn get loadKg =>
      real().nullable().check(loadKg.isBiggerOrEqualValue(0))();
  RealColumn get rpe => real().nullable().check(rpe.isBetweenValues(1, 10))();
  IntColumn get restS => integer()
      .withDefault(const Constant(120))
      .check(restS.isBiggerOrEqualValue(0))();

  @override
  List<String> get customConstraints => ['CHECK (rep_min <= rep_max)'];

  @override
  Set<Column> get primaryKey => {id};
}

/// A logged workout (FR-WLOG-1). Synced as one document with its sets.
class WorkoutSessions extends Table with SyncColumns {
  TextColumn get id => text().clientDefault(newId)();
  TextColumn get date => text().check(isIsoDate(date))();
  TextColumn get splitDayId => text().nullable().references(SplitDays, #id)();
  DateTimeColumn get startedAt => dateTime()();
  DateTimeColumn get finishedAt => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

@TableIndex(name: 'set_logs_exercise', columns: {#exerciseId})
class SetLogs extends Table with SyncColumns {
  TextColumn get id => text().clientDefault(newId)();
  TextColumn get sessionId =>
      text().references(WorkoutSessions, #id, onDelete: KeyAction.cascade)();
  TextColumn get exerciseId => text().references(Exercises, #id)();
  IntColumn get setNo => integer().check(setNo.isBiggerThanValue(0))();
  IntColumn get reps => integer().check(reps.isBiggerOrEqualValue(0))();
  RealColumn get loadKg => real().check(loadKg.isBiggerOrEqualValue(0))();
  RealColumn get rpe => real().nullable().check(rpe.isBetweenValues(1, 10))();
  DateTimeColumn get loggedAt => dateTime().withDefault(currentDateAndTime)();

  @override
  Set<Column> get primaryKey => {id};

  @override
  List<Set<Column>> get uniqueKeys => [
    {sessionId, exerciseId, setNo},
  ];
}
