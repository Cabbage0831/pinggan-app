import 'package:clock/clock.dart';
import 'package:drift/drift.dart';

import '../domain/splits.dart';
import '../domain/training.dart';
import 'database.dart';

extension SessionLoggedSet on SetLog {
  LoggedSet get logged => (setNo: setNo, reps: reps, loadKg: loadKg, rpe: rpe);
}

extension SessionQueries on AppDatabase {
  /// Starts a session of [splitDayId] (FR-WLOG-1), or returns the session
  /// already open, so a double tap never starts two.
  Future<String> startSession({
    required String splitDayId,
    required String date,
  }) => transaction(() async {
    final open = await _openSession();
    if (open != null) return open.id;
    return (await into(workoutSessions).insertReturning(
      WorkoutSessionsCompanion.insert(
        date: date,
        splitDayId: Value(splitDayId),
        startedAt: clock.now(),
      ),
    )).id;
  });

  Future<WorkoutSession?> _openSession() =>
      (select(workoutSessions)
            ..where((s) => s.finishedAt.isNull() & s.deleted.equals(false))
            ..orderBy([(s) => OrderingTerm.desc(s.startedAt)])
            ..limit(1))
          .getSingleOrNull();

  /// The session not finished yet, if any (to resume it).
  Stream<WorkoutSession?> watchOpenSession() =>
      (select(workoutSessions)
            ..where((s) => s.finishedAt.isNull() & s.deleted.equals(false))
            ..orderBy([(s) => OrderingTerm.desc(s.startedAt)])
            ..limit(1))
          .watchSingleOrNull();

  Stream<WorkoutSession?> watchSession(String id) => (select(
    workoutSessions,
  )..where((s) => s.id.equals(id))).watchSingleOrNull();

  /// Finished sessions from [from] to [to], both 'YYYY-MM-DD' and included.
  Stream<List<WorkoutSession>> watchFinishedSessions(String from, String to) =>
      (select(workoutSessions)..where(
            (s) =>
                s.date.isBetweenValues(from, to) &
                s.finishedAt.isNotNull() &
                s.deleted.equals(false),
          ))
          .watch();

  /// Every session started, finished or still open, for reminders: started
  /// counts as done there. A discarded one doesn't.
  Stream<List<DoneSession>> watchAllSessions() => _allSessions().watch();

  /// [watchAllSessions], as they are now.
  Future<List<DoneSession>> allSessions() => _allSessions().get();

  Selectable<DoneSession> _allSessions() =>
      (select(workoutSessions)..where((s) => s.deleted.equals(false))).map(
        (s) => (date: s.date, dayId: s.splitDayId),
      );

  /// [loadDay], again whenever a split is edited, so an open session
  /// follows changes to its day.
  Stream<DayDraft?> watchDay(String splitDayId) async* {
    yield await loadDay(splitDayId);
    await for (final _ in tableUpdates(
      TableUpdateQuery.onAllTables([splitDays, splitExercises]),
    )) {
      yield await loadDay(splitDayId);
    }
  }

  /// A split day as planned, even one deleted since (an old session still
  /// shows what it was).
  Future<DayDraft?> loadDay(String splitDayId) async {
    final d = await (select(
      splitDays,
    )..where((x) => x.id.equals(splitDayId))).getSingleOrNull();
    if (d == null) return null;
    final targets =
        await (select(splitExercises)
              ..where(
                (e) => e.splitDayId.equals(d.id) & e.deleted.equals(false),
              )
              ..orderBy([(e) => OrderingTerm.asc(e.position)]))
            .get();
    return DayDraft(
      id: d.id,
      name: d.name,
      weekday: d.weekday,
      isRest: d.isRest,
      exercises: [
        for (final t in targets)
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
    );
  }

  /// A session's sets, in the order they were done.
  Stream<List<SetLog>> watchSets(String sessionId) =>
      _setsOf(sessionId).watch();

  /// A session's sets now, as [watchSets] lists them.
  Future<List<SetLog>> setsOf(String sessionId) => _setsOf(sessionId).get();

  SimpleSelectStatement<$SetLogsTable, SetLog> _setsOf(String sessionId) =>
      select(setLogs)
        ..where((s) => s.sessionId.equals(sessionId) & s.deleted.equals(false))
        ..orderBy([
          (s) => OrderingTerm.asc(s.exerciseId),
          (s) => OrderingTerm.asc(s.setNo),
        ]);

  /// Saves one set (FR-WLOG-1). Logging a set number again changes it.
  Future<void> logSet({
    required String sessionId,
    required String exerciseId,
    required int setNo,
    required int reps,
    required double loadKg,
    double? rpe,
  }) => transaction(() async {
    final existing =
        await (select(setLogs)..where(
              (s) =>
                  s.sessionId.equals(sessionId) &
                  s.exerciseId.equals(exerciseId) &
                  s.setNo.equals(setNo),
            ))
            .getSingleOrNull();
    final values = SetLogsCompanion(
      reps: Value(reps),
      loadKg: Value(loadKg),
      rpe: Value(rpe),
      deleted: const Value(false),
      updatedAt: Value(clock.now()),
    );
    if (existing == null) {
      await into(setLogs).insert(
        values.copyWith(
          sessionId: Value(sessionId),
          exerciseId: Value(exerciseId),
          setNo: Value(setNo),
          loggedAt: Value(clock.now()),
        ),
      );
    } else {
      await (update(
        setLogs,
      )..where((s) => s.id.equals(existing.id))).write(values);
    }
  });

  /// Removes a set, kept as a tombstone for sync.
  Future<void> deleteSet(String id) =>
      (update(setLogs)..where((s) => s.id.equals(id))).write(
        SetLogsCompanion(
          deleted: const Value(true),
          updatedAt: Value(clock.now()),
        ),
      );

  /// The sets of [exerciseId] in the latest finished session, by set
  /// number; before [excludeSession], if given (FR-WLOG-2).
  Future<List<SetLog>> previousSets(
    String exerciseId, {
    String? excludeSession,
  }) async {
    final q =
        select(setLogs).join([
            innerJoin(
              workoutSessions,
              workoutSessions.id.equalsExp(setLogs.sessionId),
            ),
          ])
          ..where(
            setLogs.exerciseId.equals(exerciseId) &
                setLogs.deleted.equals(false) &
                (excludeSession == null
                    ? const Constant(true)
                    : workoutSessions.id.equals(excludeSession).not()) &
                workoutSessions.finishedAt.isNotNull() &
                workoutSessions.deleted.equals(false),
          )
          ..orderBy([
            OrderingTerm.desc(workoutSessions.date),
            OrderingTerm.desc(workoutSessions.startedAt),
            OrderingTerm.asc(setLogs.setNo),
          ]);
    final rows = await q.get();
    if (rows.isEmpty) return const [];
    final latest = rows.first.readTable(workoutSessions).id;
    return [
      for (final r in rows)
        if (r.readTable(workoutSessions).id == latest) r.readTable(setLogs),
    ];
  }

  /// The best estimated 1RM for [exerciseId] across finished sessions other
  /// than [excludeSession] (FR-WLOG-4).
  Future<double?> best1RmBefore(
    String exerciseId, {
    required String excludeSession,
  }) async {
    final q =
        select(setLogs).join([
          innerJoin(
            workoutSessions,
            workoutSessions.id.equalsExp(setLogs.sessionId),
          ),
        ])..where(
          setLogs.exerciseId.equals(exerciseId) &
              setLogs.deleted.equals(false) &
              workoutSessions.id.equals(excludeSession).not() &
              workoutSessions.finishedAt.isNotNull() &
              workoutSessions.deleted.equals(false),
        );
    return best1Rm([
      for (final r in await q.get()) r.readTable(setLogs).logged,
    ]);
  }

  Future<void> finishSession(String id) =>
      (update(workoutSessions)..where((s) => s.id.equals(id))).write(
        WorkoutSessionsCompanion(
          finishedAt: Value(clock.now()),
          updatedAt: Value(clock.now()),
        ),
      );

  /// Drops a session and its sets (kept as tombstones for sync).
  Future<void> discardSession(String id) => transaction(() async {
    final now = clock.now();
    await (update(setLogs)..where((s) => s.sessionId.equals(id))).write(
      SetLogsCompanion(deleted: const Value(true), updatedAt: Value(now)),
    );
    await (update(workoutSessions)..where((s) => s.id.equals(id))).write(
      WorkoutSessionsCompanion(
        deleted: const Value(true),
        updatedAt: Value(now),
      ),
    );
  });
}
