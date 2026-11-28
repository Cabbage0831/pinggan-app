import 'package:drift/drift.dart';

import '../domain/progress.dart';
import 'database.dart';

extension ProgressQueries on AppDatabase {
  /// Weigh-ins from [from] to [to] ('YYYY-MM-DD', both included), oldest
  /// first.
  Stream<List<BodyMetric>> watchWeightsBetween(String from, String to) =>
      (select(bodyMetrics)
            ..where(
              (m) => m.date.isBetweenValues(from, to) & m.deleted.equals(false),
            )
            ..orderBy([(m) => OrderingTerm.asc(m.date)]))
          .watch();

  /// Saves the weight for [date] (FR-ACC-8): one per day, so weighing in
  /// again that day replaces it.
  Future<void> saveWeight({required String date, required double kg}) =>
      transaction(() async {
        final existing = await (select(
          bodyMetrics,
        )..where((m) => m.date.equals(date))).getSingleOrNull();
        if (existing == null) {
          await into(bodyMetrics)
              .insert(BodyMetricsCompanion.insert(date: date, weightKg: kg));
        } else {
          await (update(
            bodyMetrics,
          )..where((m) => m.id.equals(existing.id))).write(
            BodyMetricsCompanion(
              weightKg: Value(kg),
              deleted: const Value(false),
              updatedAt: Value(DateTime.now()),
            ),
          );
        }
      });

  /// Every finished session with its sets, newest first. Exercises are in
  /// the order they were first done; sets by number. Sessions with no
  /// sets are left out.
  Stream<List<SessionLog>> watchWorkoutHistory() {
    final q =
        select(setLogs).join([
            innerJoin(
              workoutSessions,
              workoutSessions.id.equalsExp(setLogs.sessionId),
            ),
            leftOuterJoin(
              splitDays,
              splitDays.id.equalsExp(workoutSessions.splitDayId),
            ),
          ])
          ..where(
            setLogs.deleted.equals(false) &
                workoutSessions.deleted.equals(false) &
                workoutSessions.finishedAt.isNotNull(),
          )
          ..orderBy([
            OrderingTerm.desc(workoutSessions.date),
            OrderingTerm.desc(workoutSessions.startedAt),
            OrderingTerm.asc(setLogs.loggedAt),
          ]);
    return q.watch().map((rows) {
      final order = <String>[];
      final sessions = <String, WorkoutSession>{};
      final names = <String, String?>{};
      final sets = <String, Map<String, List<SetLog>>>{};
      for (final r in rows) {
        final s = r.readTable(workoutSessions);
        final set = r.readTable(setLogs);
        if (!sessions.containsKey(s.id)) {
          order.add(s.id);
          sessions[s.id] = s;
          names[s.id] = r.readTableOrNull(splitDays)?.name;
        }
        // Maps keep insertion order: exercises by their first set.
        (sets.putIfAbsent(s.id, () => {})[set.exerciseId] ??= []).add(set);
      }
      return [
        for (final id in order)
          (
            session: sessions[id]!,
            dayName: names[id],
            exercises: [
              for (final MapEntry(:key, :value) in sets[id]!.entries)
                (
                  exerciseId: key,
                  sets: value..sort((a, b) => a.setNo.compareTo(b.setNo)),
                ),
            ],
          ),
      ];
    });
  }

  /// Every set logged in finished sessions since [from] ('YYYY-MM-DD'),
  /// with its session's day (FR-DASH-3).
  Stream<List<DatedSet>> watchSetsSince(String from) {
    final q =
        select(setLogs).join([
          innerJoin(
            workoutSessions,
            workoutSessions.id.equalsExp(setLogs.sessionId),
          ),
        ])..where(
          setLogs.deleted.equals(false) &
              workoutSessions.deleted.equals(false) &
              workoutSessions.finishedAt.isNotNull() &
              workoutSessions.date.isBiggerOrEqualValue(from),
        );
    return q.watch().map(
      (rows) => [
        for (final r in rows)
          (
            exerciseId: r.readTable(setLogs).exerciseId,
            date: r.readTable(workoutSessions).date,
            loadKg: r.readTable(setLogs).loadKg,
            reps: r.readTable(setLogs).reps,
          ),
      ],
    );
  }
}
