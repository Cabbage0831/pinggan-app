import 'package:drift/drift.dart';

import 'database.dart';
import 'getting_started_queries.dart';
import 'settings_queries.dart';

/// 'YYYY-MM-DD' for a calendar day, as stored in date columns.
String isoDay(DateTime d) =>
    '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

extension ProfileQueries on AppDatabase {
  Stream<Profile?> watchProfile() =>
      (select(profiles)..where((p) => p.id.equals(1))).watchSingleOrNull();

  /// The active goal: the latest by start date that isn't deleted.
  Stream<Goal?> watchActiveGoal() =>
      (select(goals)
            ..where((g) => g.deleted.equals(false))
            ..orderBy([
              (g) => OrderingTerm.desc(g.startDate),
              (g) => OrderingTerm.desc(g.updatedAt),
            ])
            ..limit(1))
          .watchSingleOrNull();

  Stream<BodyMetric?> watchLatestWeight() => _latestWeight.watchSingleOrNull();

  Future<BodyMetric?> latestWeight() => _latestWeight.getSingleOrNull();

  SimpleSelectStatement<$BodyMetricsTable, BodyMetric> get _latestWeight =>
      select(bodyMetrics)
        ..where((m) => m.deleted.equals(false))
        ..orderBy([(m) => OrderingTerm.desc(m.date)])
        ..limit(1);

  /// Saves onboarding in one go: profile, first goal and today's weight.
  /// [gettingStarted] turns on Today's Getting Started card, [reminders]
  /// the reminders asked for, each at its minute of the day.
  Future<void> saveOnboarding({
    required ProfilesCompanion profile,
    required GoalsCompanion goal,
    required BodyMetricsCompanion weight,
    bool gettingStarted = false,
    Map<ReminderKind, int> reminders = const {},
  }) => transaction(() async {
    await into(profiles)
        .insertOnConflictUpdate(profile.copyWith(id: const Value(1)));
    await into(goals).insert(goal);
    await (delete(
      bodyMetrics,
    )..where((m) => m.date.equals(weight.date.value))).go();
    await into(bodyMetrics).insert(weight);
    if (gettingStarted) await saveGettingStartedOn(true);
    for (final MapEntry(key: kind, value: minute) in reminders.entries) {
      await saveReminder(kind, null, minuteOfDay: minute, enabled: true);
    }
  });
}
