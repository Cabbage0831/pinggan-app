import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart'
    show DatabaseConnection, Value, driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pinggan_app/app/app.dart';
import 'package:pinggan_app/app/providers.dart';
import 'package:pinggan_app/app/rest_alarm.dart';
import 'package:pinggan_app/data/database.dart';
import 'package:pinggan_app/data/queries.dart';
import 'package:pinggan_app/data/seed/bundled_exercises.dart';
import 'package:pinggan_app/data/session_queries.dart';
import 'package:pinggan_app/data/workout_queries.dart';
import 'package:pinggan_app/domain/splits.dart';

import 'support/fake_prices.dart';

/// Records what the session asked the alarm to do.
class FakeAlarm implements RestAlarm {
  final scheduled = <String>[];
  int cancels = 0;

  @override
  Future<bool> ensurePermission() async => true;

  @override
  Future<void> schedule(DateTime at, {required String body}) async =>
      scheduled.add(body);

  @override
  Future<void> cancel() async => cancels++;
}

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  testWidgets('log a session: last time, increase, rest, PR, finish', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.75;
    addTearDown(tester.view.reset);

    final db = AppDatabase(
      DatabaseConnection(
        NativeDatabase.memory(),
        closeStreamsSynchronously: true,
      ),
    );
    final alarm = FakeAlarm();
    final now = DateTime.now();
    final today = isoDay(now);
    final yesterday = isoDay(now.subtract(const Duration(days: 1)));

    await tester.runAsync(() async {
      await importBundledExercises(
        db,
        jsonDecode(File('assets/data/exercises.json').readAsStringSync())
            as Map<String, dynamic>,
      );
      await db.saveOnboarding(
        profile: ProfilesCompanion.insert(
          sex: Sex.male,
          birthYear: 1996,
          heightCm: 172,
          activityLevel: ActivityLevel.mostlySitting,
          trainingDaysPerWeek: 3,
          state: 'Selangor',
          district: 'Petaling',
        ),
        goal: GoalsCompanion.insert(
          type: GoalType.maintain,
          rateKgPerWeek: 0,
          kcalTarget: 2400,
          proteinG: 140,
          carbG: 280,
          fatG: 75,
          startDate: today,
        ),
        weight: BodyMetricsCompanion.insert(date: today, weightKg: 70),
      );
      // Push today: bench 2 × 6–8, then lateral raise 1 × 12–15.
      final split = SplitDraft(
        name: 'Mine',
        days: [
          DayDraft(
            name: 'Push',
            weekday: now.weekday,
            exercises: [
              ExerciseTarget.forRange(
                'ex:bench_press',
                sets: 2,
                repMin: 6,
                repMax: 8,
              ),
              ExerciseTarget.forRange(
                'ex:lateral_raise',
                sets: 1,
                repMin: 12,
                repMax: 15,
              ),
            ],
          ),
        ],
      );
      await db.saveSplit(split);
      // Last time: 80 kg × 8 on both sets, the top of the range.
      final past =
          (await db
                  .into(db.workoutSessions)
                  .insertReturning(
                    WorkoutSessionsCompanion.insert(
                      date: yesterday,
                      splitDayId: Value(split.days.first.id),
                      startedAt: now.subtract(const Duration(days: 1)),
                      finishedAt: Value(
                        now
                            .subtract(const Duration(days: 1))
                            .add(const Duration(hours: 1)),
                      ),
                    ),
                  ))
              .id;
      for (final n in [1, 2]) {
        await db.logSet(
          sessionId: past,
          exerciseId: 'ex:bench_press',
          setNo: n,
          reps: 8,
          loadKg: 80,
        );
      }
    });

    Future<void> settle() async {
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
    }

    Future<void> waitFor(Finder finder) async {
      for (var i = 0; i < 200 && finder.evaluate().isEmpty; i++) {
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 50)),
        );
        await tester.pump();
      }
      expect(finder, findsWidgets);
    }

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          databaseProvider.overrideWithValue(db),
          httpClientProvider.overrideWithValue(offlineClient()),
          restAlarmProvider.overrideWithValue(alarm),
        ],
        child: const PingganApp(),
      ),
    );
    await waitFor(find.text('Workout'));
    await tester.tap(find.text('Workout').last);
    await waitFor(find.text('Start session'));
    await settle();
    await tester.tap(find.text('Start session'));

    // Last session's sets alongside, and the load goes up (FR-WLOG-2, 5).
    await waitFor(
      find.text('Up 2.5 kg: you hit 8 reps on every set last session.'),
    );
    await settle();
    expect(find.text('80 × 8'), findsNWidgets(2));
    expect(find.widgetWithText(TextField, '82.5'), findsOneWidget);

    // Set 1: 82.5 × 8, a PR over last time's 80 × 8 (FR-WLOG-4).
    await tester.enterText(find.byType(TextField).at(1), '8');
    await tester.tap(find.byTooltip('Set 1 done'));
    await waitFor(find.text('of 3:00'));
    await settle();
    expect(alarm.scheduled.last, 'Next: Bench press, set 2');
    expect(find.byTooltip('Personal record'), findsOneWidget);
    await tester.tap(find.text('Skip'));
    await settle();
    expect(alarm.cancels, 1);
    expect(find.text('of 3:00'), findsNothing);

    // Set 2: leaving reps blank takes the suggested 8.
    await waitFor(find.byTooltip('Set 2 done'));
    await settle();
    await tester.tap(find.byTooltip('Set 2 done'));
    // Bench is done, so the session moves on by itself.
    await waitFor(find.text('Exercise 2 of 2'));
    await settle();
    expect(alarm.scheduled.last, 'Next: Lateral raise, set 1');

    // Finish with the lateral raise not done.
    await tester.tap(find.text('Finish'));
    await settle();
    expect(find.text('1 planned set not done.'), findsOneWidget);
    await tester.tap(find.text('Finish').last);
    await waitFor(find.text('Push done'));
    await settle();
    expect(find.text('New personal records'), findsOneWidget);
    expect(find.text('Bench press: est. 1RM 104.5 kg'), findsOneWidget);
    await tester.tap(find.text('Done'));
    await waitFor(find.text('Today · done'));
    await settle();
    expect(find.text('Train it again'), findsOneWidget);

    final open = await tester.runAsync(() => db.watchOpenSession().first);
    expect(open, isNull);
    final done = await tester.runAsync(
      () => db.watchFinishedSessions(today, today).first,
    );
    final sets = await tester.runAsync(
      () => db.watchSets(done!.single.id).first,
    );
    expect(
      [for (final s in sets!) (s.setNo, s.loadKg, s.reps)],
      [(1, 82.5, 8), (2, 82.5, 8)],
    );

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.runAsync(db.close);
  });
}
