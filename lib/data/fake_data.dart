import 'dart:math' as math;

import 'package:clock/clock.dart';
import 'package:drift/drift.dart';

import '../domain/adaptive.dart';
import '../domain/progress.dart';
import 'database.dart';
import 'queries.dart';
import 'settings_queries.dart';

/// AppMeta key while the fake month is on: "day added|goal ID|the goal's
/// real start date".
const _fakeKey = 'fake_month';

/// Fake rows' IDs start with this, so they can all be found again.
const _fakeId = 'fake-';

/// Made-up data for trying weekly check-ins in the dev build (item 16).
/// Only empty days are filled, and only fake rows are removed.
extension FakeData on AppDatabase {
  Stream<bool> watchFakeMonthOn() => watchMeta(_fakeKey).map((v) => v != null);

  /// Four weeks of someone eating to their target but losing only 0.2 kg
  /// a week, up to yesterday. The goal is moved back so it's old enough.
  Future<void> addFakeMonth() => transaction(() async {
    if (await readMeta(_fakeKey) != null) return;
    final goal = await watchActiveGoal().first;
    final food = await (select(foods)..limit(1)).getSingleOrNull();
    if (goal == null || food == null) return;
    final today = isoDay(clock.now());
    final from = addDays(today, -adaptiveWindowDays);
    final latestKg = (await watchLatestWeight().first)?.weightKg ?? 70;
    // Tombstones count: a date can have only one weigh-in row.
    final weighed = {for (final w in await select(bodyMetrics).get()) w.date};
    final logged = {
      for (final e in await (select(
        mealEntries,
      )..where((e) => e.deleted.equals(false))).get())
        e.date,
    };
    final rnd = math.Random(7);
    for (var i = 0; i < adaptiveWindowDays; i++) {
      final date = addDays(from, i);
      if (i % 4 != 3 && !weighed.contains(date)) {
        final kg =
            latestKg +
            0.2 / 7 * (adaptiveWindowDays - i) +
            (rnd.nextDouble() - 0.5);
        await into(bodyMetrics).insert(
          BodyMetricsCompanion.insert(
            id: Value('$_fakeId$date'),
            date: date,
            weightKg: (kg * 10).round() / 10,
          ),
        );
      }
      if (i % 7 == 5 || logged.contains(date)) continue;
      final day = 0.94 + rnd.nextDouble() * 0.12;
      for (final slot in mainMeals) {
        await into(mealEntries).insert(
          MealEntriesCompanion.insert(
            id: Value('$_fakeId$date-${slot.name}'),
            date: date,
            slot: slot,
            foodId: Value(food.id),
            name: 'Fake ${slot.name}',
            grams: 300,
            kcal: goal.kcalTarget / 3 * day,
            proteinG: goal.proteinG / 3 * day,
            carbG: goal.carbG / 3 * day,
            fatG: goal.fatG / 3 * day,
            costRm: const Value(5),
          ),
        );
      }
    }
    await writeMeta(_fakeKey, '$today|${goal.id}|${goal.startDate}');
    if (daysBetween(from, goal.startDate) > 0) {
      await _startGoal(goal.id, from);
    }
  });

  /// Takes the fake month out, with the check-ins that used it.
  Future<void> removeFakeMonth() => transaction(() async {
    final on = await readMeta(_fakeKey);
    if (on == null) return;
    final [added, goalId, start] = on.split('|');
    await (delete(mealEntries)..where((e) => e.id.like('$_fakeId%'))).go();
    await (delete(bodyMetrics)..where((m) => m.id.like('$_fakeId%'))).go();
    await (delete(
      targetAdjustments,
    )..where((a) => a.date.isBiggerOrEqualValue(added))).go();
    await _startGoal(goalId, start);
    await writeMeta(_fakeKey, null);
  });

  Future<void> _startGoal(String id, String date) =>
      (update(goals)..where((g) => g.id.equals(id))).write(
        GoalsCompanion(startDate: Value(date)),
      );
}
