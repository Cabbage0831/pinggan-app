import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart'
    show DatabaseConnection, Value, driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pinggan_app/app/app.dart';
import 'package:pinggan_app/app/notifications.dart';
import 'package:pinggan_app/app/providers.dart';
import 'package:pinggan_app/app/rest_alarm.dart';
import 'package:pinggan_app/data/database.dart';
import 'package:pinggan_app/data/queries.dart';
import 'package:pinggan_app/data/seed/bundled_exercises.dart';
import 'package:pinggan_app/data/session_queries.dart';
import 'package:pinggan_app/data/settings_queries.dart';
import 'package:pinggan_app/data/workout_queries.dart';
import 'package:pinggan_app/domain/reminders.dart';
import 'package:pinggan_app/domain/splits.dart';
import 'package:pinggan_app/features/shell/home_shell.dart';
import 'package:pinggan_app/features/workout/session_screen.dart';

import 'support/fake_prices.dart';
import 'support/haptics.dart';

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

Future<void> settle(WidgetTester tester) async {
  await tester.pump();
  await tester.pump(const Duration(seconds: 1));
}

Future<void> waitFor(WidgetTester tester, Finder finder) async {
  for (var i = 0; i < 200 && finder.evaluate().isEmpty; i++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 50)),
    );
    // Fake time moves with real time, so slides (e.g. to a tab) finish.
    await tester.pump(const Duration(milliseconds: 50));
  }
  expect(finder, findsWidgets);
}

/// Sets up a Push day for today (bench press 2 × 6–8, lateral raise
/// 1 × 12–15) with yesterday's bench at 80 kg × 8 on both sets, opens the
/// app and starts the session. With [deload], this week is the block's
/// deload week; with [pushdown], a triceps pushdown 1 × 10–12 comes last.
/// With [weeksBefore], yesterday's workout was a week ago instead, with one
/// in each of that many weeks before today.
Future<(AppDatabase, FakeAlarm)> startPush(
  WidgetTester tester, {
  bool deload = false,
  bool pushdown = false,
  int weeksBefore = 0,
}) async {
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
  final yesterday = now.subtract(Duration(days: weeksBefore > 0 ? 7 : 1));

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
    final split = SplitDraft(
      name: 'Mine',
      weeks: deload ? 4 : null,
      deloadWeek: deload ? 1 : null,
      startDate: deload ? isoDay(mondayOf(now)) : null,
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
            if (pushdown)
              ExerciseTarget.forRange(
                'ex:triceps_pushdown',
                sets: 1,
                repMin: 10,
                repMax: 12,
              ),
          ],
        ),
      ],
    );
    await db.saveSplit(split);
    final past =
        (await db
                .into(db.workoutSessions)
                .insertReturning(
                  WorkoutSessionsCompanion.insert(
                    date: isoDay(yesterday),
                    splitDayId: Value(split.days.first.id),
                    startedAt: yesterday,
                    finishedAt: Value(yesterday.add(const Duration(hours: 1))),
                  ),
                ))
            .id;
    for (var w = 2; w <= weeksBefore; w++) {
      final then = now.subtract(Duration(days: 7 * w));
      await db
          .into(db.workoutSessions)
          .insert(
            WorkoutSessionsCompanion.insert(
              date: isoDay(then),
              splitDayId: Value(split.days.first.id),
              startedAt: then,
              finishedAt: Value(then),
            ),
          );
    }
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
  await waitFor(tester, find.text('Workout'));
  await tester.tap(find.text('Workout').last);
  await waitFor(tester, find.text('Start Session'));
  await settle(tester);
  await tester.tap(find.text('Start Session'));
  return (db, alarm);
}

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  /// Logs every planned set, so Finish asks nothing.
  Future<void> logAll(WidgetTester tester) async {
    await waitFor(tester, find.byTooltip('Set 1 done'));
    await settle(tester);
    for (final next in ['Set 2 done', 'Set 1 done']) {
      await tester.enterText(find.byType(TextField).at(1), '8');
      await tester.tap(
        find.byTooltip(next == 'Set 2 done' ? 'Set 1 done' : 'Set 2 done'),
      );
      await waitFor(tester, find.byTooltip(next));
      await settle(tester);
    }
    await waitFor(tester, find.text('Exercise 2 of 2'));
    await settle(tester);
    await tester.enterText(find.byType(TextField).at(0), '10');
    await tester.enterText(find.byType(TextField).at(1), '12');
    await tester.tap(find.byTooltip('Set 1 done'));
    await settle(tester);
    for (var i = 0; i < 5; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 50)),
      );
      await settle(tester);
    }
  }

  testWidgets('a double tap on Finish finishes once (BUG-076)', (tester) async {
    final (db, _) = await startPush(tester, weeksBefore: 3);
    await logAll(tester);
    await tester.tap(find.text('Finish'));
    await tester.tap(find.text('Finish'));
    await waitFor(tester, find.text('Push done'));
    await settle(tester);
    expect(find.text('Push done'), findsOneWidget);
    await tester.tap(find.text('Done'));
    await waitFor(tester, find.textContaining('4 weeks without missing'));
    await settle(tester);
    expect(find.text('Push done'), findsNothing);
    expect(find.byType(HomeShell), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
    await tester.runAsync(db.close);
  });

  testWidgets('Back while a workout is being finished (BUG-076)', (
    tester,
  ) async {
    final (db, _) = await startPush(tester);
    await logAll(tester);
    await tester.tap(find.text('Finish'));
    tester.state<NavigatorState>(find.byType(Navigator).first).pop();
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(find.byType(SessionScreen), findsNothing);
    await waitFor(tester, find.text('Today · done'));
    await settle(tester);
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox());
    await tester.runAsync(db.close);
  });

  testWidgets('a workout reminder tapped over the summary keeps the app open', (
    tester,
  ) async {
    final (db, _) = await startPush(tester);
    await logAll(tester);
    await tester.tap(find.text('Finish'));
    await waitFor(tester, find.text('Push done'));
    await settle(tester);
    ProviderScope.containerOf(
      tester.element(find.byType(HomeShell, skipOffstage: false)),
      listen: false,
    ).read(notificationTapProvider.notifier).add(ReminderTap.workout);
    await settle(tester);
    await settle(tester);
    expect(find.text('Push done'), findsNothing);
    expect(find.byType(HomeShell), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
    await tester.runAsync(db.close);
  });

  testWidgets('finishing the 4th full week in a row says so', (tester) async {
    final (db, _) = await startPush(tester, weeksBefore: 3);
    await waitFor(tester, find.byTooltip('Set 1 done'));
    await settle(tester);
    await tester.enterText(find.byType(TextField).at(1), '8');
    await tester.tap(find.byTooltip('Set 1 done'));
    await waitFor(tester, find.byTooltip('Set 2 done'));
    await tester.tap(find.text('Finish'));
    await settle(tester);
    await tester.tap(find.text('Finish').last);
    await waitFor(tester, find.text('Push done'));
    await settle(tester);
    final said = find.textContaining('4 weeks without missing a session');
    expect(said, findsNothing);
    await tester.tap(find.text('Done'));
    await waitFor(tester, said);
    await tester.pumpWidget(const SizedBox());
    await tester.runAsync(db.close);
  });

  testWidgets('log a session: last time, increase, rest, PR, finish', (
    tester,
  ) async {
    final haptics = recordHaptics(tester);
    final (db, alarm) = await startPush(tester);
    final today = isoDay(DateTime.now());

    // Last session's sets alongside, and the load goes up (FR-WLOG-2, 5).
    await waitFor(
      tester,
      find.text('Up 2.5 kg: you hit 8 reps on every set last session.'),
    );
    await settle(tester);
    expect(find.text('80 × 8'), findsNWidgets(2));
    expect(find.widgetWithText(TextField, '82.5'), findsOneWidget);

    // Set 1: 82.5 × 8, a PR over last time's 80 × 8 (FR-WLOG-4).
    await tester.enterText(find.byType(TextField).at(1), '8');
    await tester.tap(find.byTooltip('Set 1 done'));
    await waitFor(tester, find.text('of 3:00'));
    await settle(tester);
    expect(alarm.scheduled.last, 'Next: Bench press, set 2');
    expect(find.byTooltip('Personal record'), findsOneWidget);
    // A PR gets the stronger buzz.
    expect(haptics, ['HapticFeedbackType.mediumImpact']);
    // −30 s shortens the rest and moves the alarm.
    await tester.tap(find.text('−30 s'));
    await settle(tester);
    expect(find.text('of 2:30'), findsOneWidget);
    expect(alarm.scheduled, hasLength(2));
    expect(
      tester.getSize(find.widgetWithText(TextButton, '−30 s')).height,
      greaterThanOrEqualTo(48),
    );
    await tester.tap(find.text('Skip'));
    await settle(tester);
    expect(alarm.cancels, 1);
    expect(find.text('of 3:00'), findsNothing);

    // Set 2: leaving reps blank takes the suggested 8.
    await waitFor(tester, find.byTooltip('Set 2 done'));
    await settle(tester);
    // The tick to press is solid; the one already done is only outlined.
    final accent = Theme.of(tester.element(find.byTooltip('Set 2 done')))
        .colorScheme
        .primary;
    Color? fill(Finder within) => tester
        .widget<Material>(
          find.descendant(of: within, matching: find.byType(Material)).first,
        )
        .color;
    expect(fill(find.widgetWithIcon(IconButton, Icons.check)), accent);
    final doneTick = tester.widget<Container>(
      find
          .ancestor(
            of: find.byIcon(Icons.check).first,
            matching: find.byType(Container),
          )
          .first,
    );
    expect((doneTick.decoration! as BoxDecoration).color, isNull);
    await tester.tap(find.byTooltip('Set 2 done'));
    // Bench is done, so the session moves on by itself.
    await waitFor(tester, find.text('Exercise 2 of 2'));
    await settle(tester);
    expect(alarm.scheduled.last, 'Next: Lateral raise, set 1');

    // Finish with the lateral raise not done.
    await tester.tap(find.text('Finish'));
    await settle(tester);
    expect(find.text('1 planned set not done.'), findsOneWidget);
    await tester.tap(find.text('Finish').last);
    await waitFor(tester, find.text('Push done'));
    await settle(tester);
    expect(find.text('New Personal Records'), findsOneWidget);
    expect(find.text('Bench press: est. 1RM 104.5 kg'), findsOneWidget);
    await tester.tap(find.text('Done'));
    await waitFor(tester, find.text('Today · done'));
    await settle(tester);
    expect(find.text('Train It Again'), findsOneWidget);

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

  testWidgets('a saved set buzzes, unless haptics are off', (tester) async {
    final haptics = recordHaptics(tester);
    final (db, _) = await startPush(tester);
    await waitFor(tester, find.byTooltip('Set 1 done'));
    await settle(tester);

    // 80 × 6 is no PR over last time's 80 × 8: the light buzz.
    await tester.enterText(find.byType(TextField).at(0), '80');
    await tester.enterText(find.byType(TextField).at(1), '6');
    await tester.tap(find.byTooltip('Set 1 done'));
    await waitFor(tester, find.byTooltip('Set 2 done'));
    await settle(tester);
    expect(haptics, ['HapticFeedbackType.lightImpact']);

    // Off in Settings: the next set is quiet.
    await tester.runAsync(() => db.saveHapticsOn(false));
    await settle(tester);
    await tester.enterText(find.byType(TextField).at(0), '80');
    await tester.enterText(find.byType(TextField).at(1), '6');
    await tester.tap(find.byTooltip('Set 2 done'));
    await waitFor(tester, find.text('Exercise 2 of 2'));
    await settle(tester);
    expect(haptics, ['HapticFeedbackType.lightImpact']);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.runAsync(db.close);
  });

  testWidgets('a deload week halves the sets and holds the load', (
    tester,
  ) async {
    final (db, _) = await startPush(tester, deload: true);

    await waitFor(tester, find.textContaining('Deload week: half the sets'));
    await settle(tester);
    // Bench: 2 sets become 1, at last time's 80 kg, with no increase.
    expect(find.text('1 set × 6–8 reps · RPE 8'), findsOneWidget);
    expect(find.text('1 × 6–8'), findsOneWidget); // in the exercise list too
    expect(find.textContaining('Up 2.5 kg'), findsNothing);
    expect(find.widgetWithText(TextField, '80'), findsOneWidget);
    expect(find.byTooltip('Set 2 done'), findsNothing);
    expect(find.text('2'), findsNothing); // no second set row

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.runAsync(db.close);
  });

  testWidgets('editing the split mid-session updates the plan', (tester) async {
    final (db, _) = await startPush(tester, deload: true);
    await waitFor(tester, find.textContaining('Deload week: half the sets'));
    await settle(tester);
    expect(find.text('1 × 6–8'), findsOneWidget);
    expect(find.text('Lateral raise'), findsOneWidget);

    // Bench goes to 4 sets and the lateral raise comes out, as Edit split
    // would save them while the session is open.
    await tester.runAsync(() async {
      final split = (await db.watchActiveSplit().first)!.copy();
      split.days.first.exercises
        ..first.sets = 4
        ..removeLast();
      await db.saveSplit(split);
    });
    await waitFor(tester, find.text('2 × 6–8'));
    await settle(tester);
    // The deload week halves the edited 4 sets, not the old 2.
    expect(find.text('2 sets × 6–8 reps · RPE 8'), findsOneWidget);
    expect(find.text('Lateral raise'), findsNothing);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.runAsync(db.close);
  });

  testWidgets('a barbell set needs a load above 0 kg', (tester) async {
    final (db, _) = await startPush(tester);
    await waitFor(tester, find.byTooltip('Set 1 done'));
    await settle(tester);

    for (final kg in ['', '0']) {
      await tester.enterText(find.byType(TextField).at(0), kg);
      await tester.enterText(find.byType(TextField).at(1), '8');
      await tester.tap(find.byTooltip('Set 1 done'));
      await settle(tester);
      expect(find.text('Enter the load in kg and the reps.'), findsOneWidget);
    }
    final open = await tester.runAsync(() => db.watchOpenSession().first);
    final sets = await tester.runAsync(() => db.watchSets(open!.id).first);
    expect(sets, isEmpty);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.runAsync(db.close);
  });

  testWidgets('a double tap on done logs the set once and moves on once', (
    tester,
  ) async {
    final (db, _) = await startPush(tester, pushdown: true);
    await waitFor(tester, find.byTooltip('Set 1 done'));
    await settle(tester);
    for (final n in [1, 2]) {
      await tester.enterText(find.byType(TextField).at(0), '80');
      await tester.enterText(find.byType(TextField).at(1), '6');
      final done = find.byTooltip('Set $n done');
      await tester.tap(done);
      if (n == 2) await tester.tap(done); // before the first save is back
      if (n == 1) await waitFor(tester, find.byTooltip('Set 2 done'));
      await settle(tester);
    }
    await waitFor(tester, find.text('Exercise 2 of 3'));
    for (var i = 0; i < 10; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 50)),
      );
      // Fake time moves with real time, so slides (e.g. to a tab) finish.
      await tester.pump(const Duration(milliseconds: 50));
    }
    // The lateral raise, not skipped for the pushdown.
    expect(find.text('Exercise 2 of 3'), findsOneWidget);
    expect(find.text('Lateral raise'), findsWidgets);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.runAsync(db.close);
  });

  testWidgets('an exercise taken off the day mid-session keeps last time', (
    tester,
  ) async {
    final (db, _) = await startPush(tester);
    await waitFor(tester, find.byTooltip('Set 1 done'));
    await settle(tester);
    await tester.enterText(find.byType(TextField).at(0), '80');
    await tester.enterText(find.byType(TextField).at(1), '6');
    await tester.tap(find.byTooltip('Set 1 done'));
    await waitFor(tester, find.byTooltip('Set 2 done'));
    await settle(tester);

    // Bench comes out of the day while the session is open.
    await tester.runAsync(() async {
      final split = (await db.watchActiveSplit().first)!.copy();
      split.days.first.exercises.removeAt(0);
      await db.saveSplit(split);
    });
    await waitFor(tester, find.text('Exercise 1 of 2'));
    await settle(tester);
    await tester.tap(find.text('Bench press').last);
    await settle(tester);
    // Its logged set still shows last time's 80 × 8 beside it.
    await waitFor(tester, find.text('80 × 8'));

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.runAsync(db.close);
  });

  testWidgets('reps take whole numbers; a blank load edits as 0 kg', (
    tester,
  ) async {
    final (db, _) = await startPush(tester);
    await waitFor(tester, find.byTooltip('Set 1 done'));
    await settle(tester);
    await tester.enterText(find.byType(TextField).at(1), '6.5');
    expect(
      tester.widget<TextField>(find.byType(TextField).at(1)).controller!.text,
      '65',
    );

    await tester.enterText(find.byType(TextField).at(0), '80');
    await tester.enterText(find.byType(TextField).at(1), '6');
    await tester.tap(find.byTooltip('Set 1 done'));
    await waitFor(tester, find.byTooltip('Set 2 done'));
    await settle(tester);
    // A barbell set edited to a blank load is 0 kg: not allowed, as when
    // logging it.
    await tester.tap(find.text('80').first);
    await settle(tester);
    await tester.enterText(find.widgetWithText(TextField, 'Load'), '');
    await settle(tester);
    expect(
      tester
          .widget<FilledButton>(find.widgetWithText(FilledButton, 'Save Set'))
          .onPressed,
      isNull,
    );

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.runAsync(db.close);
  });
}
