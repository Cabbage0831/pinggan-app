import 'package:clock/clock.dart';
import 'package:drift/drift.dart';

import '../domain/splits.dart';
import 'database.dart';
import 'queries.dart';

extension WorkoutQueries on AppDatabase {
  /// The exercise library, by ID (FR-SPLIT-3, 9). Deleted custom exercises
  /// are kept so past workouts still show their names; lists that offer
  /// exercises to pick must skip those with `deleted` set.
  Stream<Map<String, Exercise>> watchExercises() =>
      (select(exercises)..orderBy([(e) => OrderingTerm.asc(e.name)]))
          .watch()
          .map((rows) => {for (final e in rows) e.id: e});

  /// Saves the user's own exercise (FR-SPLIT-9).
  Future<Exercise> addCustomExercise({
    required String name,
    required Muscle primary,
    List<Muscle> secondary = const [],
    required Equipment equipment,
  }) => into(exercises).insertReturning(
    ExercisesCompanion.insert(
      name: name,
      primaryMuscle: primary,
      secondaryMuscles: Value(secondary.where((m) => m != primary).toList()),
      equipment: equipment,
      isCustom: const Value(true),
    ),
  );

  /// Changes the user's own exercise. Bundled exercises can't be changed.
  Future<void> updateCustomExercise(
    String id, {
    required String name,
    required Muscle primary,
    List<Muscle> secondary = const [],
    required Equipment equipment,
  }) async {
    final n =
        await (update(
          exercises,
        )..where((e) => e.id.equals(id) & e.isCustom.equals(true))).write(
          ExercisesCompanion(
            name: Value(name),
            primaryMuscle: Value(primary),
            secondaryMuscles: Value(
              secondary.where((m) => m != primary).toList(),
            ),
            equipment: Value(equipment),
            updatedAt: Value(clock.now()),
          ),
        );
    if (n == 0) throw StateError('Not a custom exercise: $id');
  }

  /// Names of the saved splits that still plan exercise [id].
  Future<List<String>> splitsUsingExercise(String id) async {
    final q =
        selectOnly(splitExercises).join([
            innerJoin(
              splitDays,
              splitDays.id.equalsExp(splitExercises.splitDayId),
            ),
            innerJoin(splits, splits.id.equalsExp(splitDays.splitId)),
          ])
          ..addColumns([splits.name])
          ..where(
            splitExercises.exerciseId.equals(id) &
                splitExercises.deleted.equals(false) &
                splitDays.deleted.equals(false) &
                splits.deleted.equals(false),
          )
          ..groupBy([splits.id]);
    return [for (final r in await q.get()) r.read(splits.name)!];
  }

  /// Removes the user's own exercise from the library. Logged sets keep
  /// pointing at it, so it is marked deleted rather than removed. Throws if
  /// a saved split still plans it.
  Future<void> deleteCustomExercise(String id) => transaction(() async {
    final used = await splitsUsingExercise(id);
    if (used.isNotEmpty) throw StateError('Used in ${used.join(', ')}');
    final n =
        await (update(
          exercises,
        )..where((e) => e.id.equals(id) & e.isCustom.equals(true))).write(
          ExercisesCompanion(
            deleted: const Value(true),
            updatedAt: Value(clock.now()),
          ),
        );
    if (n == 0) throw StateError('Not a custom exercise: $id');
  });

  /// The split in use, with its days and targets, or null before one is
  /// picked. Emits again whenever the split changes.
  Stream<SplitDraft?> watchActiveSplit() async* {
    yield await _active();
    await for (final _ in tableUpdates(
      TableUpdateQuery.onAllTables([splits, splitDays, splitExercises]),
    )) {
      yield await _active();
    }
  }

  Future<SplitDraft?> _active() async {
    final split =
        await (select(splits)
              ..where((s) => s.isActive.equals(true) & s.deleted.equals(false))
              ..limit(1))
            .getSingleOrNull();
    return split == null ? null : loadSplit(split.id);
  }

  /// A saved split as an editable draft.
  Future<SplitDraft> loadSplit(String splitId) async {
    final split = await (select(
      splits,
    )..where((s) => s.id.equals(splitId))).getSingle();
    final days =
        await (select(splitDays)
              ..where(
                (d) => d.splitId.equals(splitId) & d.deleted.equals(false),
              )
              ..orderBy([(d) => OrderingTerm.asc(d.position)]))
            .get();
    final targets =
        await (select(splitExercises)
              ..where(
                (e) =>
                    e.splitDayId.isIn([for (final d in days) d.id]) &
                    e.deleted.equals(false),
              )
              ..orderBy([(e) => OrderingTerm.asc(e.position)]))
            .get();
    return SplitDraft(
      id: split.id,
      name: split.name,
      weeks: split.weeks,
      deloadWeek: split.deloadWeek,
      startDate: split.startDate,
      rollMissedDays: split.rollMissedDays,
      queueStart: split.queueStart,
      days: [
        for (final d in days)
          DayDraft(
            id: d.id,
            name: d.name,
            weekday: d.weekday,
            isRest: d.isRest,
            exercises: [
              for (final t in targets.where((t) => t.splitDayId == d.id))
                ExerciseTarget(
                  id: t.id,
                  exerciseId: t.exerciseId,
                  sets: t.sets,
                  repMin: t.repMin,
                  repMax: t.repMax,
                  loadKg: t.loadKg,
                  rpe: t.rpe,
                  restS: t.restS,
                ),
            ],
          ),
      ],
    );
  }

  /// Saves [draft] as the active split: new days and exercises are added,
  /// changed ones updated, and removed ones marked deleted (past sessions
  /// still point at them). Fills in the draft's new IDs. Returns the
  /// split's ID.
  Future<String> saveSplit(SplitDraft draft) => transaction(() async {
    final problem = draft.problem;
    if (problem != null) throw StateError(problem);
    final now = clock.now();
    // New weekdays, or rolling just turned on: the rolling calendar
    // follows the weekdays as set from today, not from the block's start.
    // A new rolling split starts its queue today too, so the days of this
    // week before it aren't counted as missed.
    if (draft.id case final id?) {
      final before = await loadSplit(id);
      if (trainingWeekdaysChanged(before, draft) ||
          (draft.rollMissedDays && !before.rollMissedDays)) {
        draft.queueStart = isoDay(now);
      }
    } else if (draft.rollMissedDays) {
      draft.queueStart = isoDay(now);
    }

    final splitId =
        draft.id ??
        (await into(splits)
                .insertReturning(SplitsCompanion.insert(name: draft.name)))
            .id;
    draft.id = splitId;
    await (update(splits)..where((s) => s.id.equals(splitId))).write(
      SplitsCompanion(
        name: Value(draft.name.trim()),
        weeks: Value(draft.weeks),
        deloadWeek: Value(draft.deloadWeek),
        startDate: Value(draft.startDate),
        rollMissedDays: Value(draft.rollMissedDays),
        queueStart: Value(draft.queueStart),
        isActive: const Value(true),
        updatedAt: Value(now),
      ),
    );
    // Only one split is in use at a time.
    await (update(splits)
          ..where((s) => s.id.equals(splitId).not() & s.isActive.equals(true)))
        .write(
          SplitsCompanion(isActive: const Value(false), updatedAt: Value(now)),
        );

    final keptDays = <String>[];
    for (final (i, d) in draft.days.indexed) {
      final fields = SplitDaysCompanion(
        splitId: Value(splitId),
        position: Value(i),
        name: Value(d.name.trim()),
        weekday: Value(d.weekday),
        isRest: Value(d.isRest),
        updatedAt: Value(now),
      );
      if (d.id == null) {
        d.id = (await into(splitDays).insertReturning(fields)).id;
      } else {
        await (update(
          splitDays,
        )..where((x) => x.id.equals(d.id!))).write(fields);
      }
      keptDays.add(d.id!);

      final kept = <String>[];
      for (final (j, e)
          in (d.isRest ? <ExerciseTarget>[] : d.exercises).indexed) {
        final fields = SplitExercisesCompanion(
          splitDayId: Value(d.id!),
          exerciseId: Value(e.exerciseId),
          position: Value(j),
          sets: Value(e.sets),
          repMin: Value(e.repMin),
          repMax: Value(e.repMax),
          loadKg: Value(e.loadKg),
          rpe: Value(e.rpe),
          restS: Value(e.restS),
          updatedAt: Value(now),
        );
        if (e.id == null) {
          e.id = (await into(splitExercises).insertReturning(fields)).id;
        } else {
          await (update(
            splitExercises,
          )..where((x) => x.id.equals(e.id!))).write(fields);
        }
        kept.add(e.id!);
      }
      await (update(splitExercises)..where(
            (x) =>
                x.splitDayId.equals(d.id!) &
                x.id.isNotIn(kept) &
                x.deleted.equals(false),
          ))
          .write(
            SplitExercisesCompanion(
              deleted: const Value(true),
              updatedAt: Value(now),
            ),
          );
    }
    await (update(splitDays)..where(
          (x) =>
              x.splitId.equals(splitId) &
              x.id.isNotIn(keptDays) &
              x.deleted.equals(false),
        ))
        .write(
          SplitDaysCompanion(deleted: const Value(true), updatedAt: Value(now)),
        );
    return splitId;
  });

  /// Starts the block again from [monday] (FR-SPLIT-7): its weeks count
  /// from there. The rolling calendar starts again from today, so days of
  /// this week before today aren't counted as missed.
  Future<void> startNewBlock(String splitId, String monday) =>
      (update(splits)..where((s) => s.id.equals(splitId))).write(
        SplitsCompanion(
          startDate: Value(monday),
          queueStart: Value(isoDay(clock.now())),
          updatedAt: Value(clock.now()),
        ),
      );
}
