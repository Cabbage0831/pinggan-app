import 'package:drift/drift.dart'
    show DatabaseConnection, Value, driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pinggan_app/app/app.dart';
import 'package:pinggan_app/app/providers.dart';
import 'package:pinggan_app/data/database.dart';
import 'package:pinggan_app/data/plan_queries.dart';
import 'package:pinggan_app/domain/meal_planner.dart';
import 'package:pinggan_app/features/common/load_state.dart';
import 'package:pinggan_app/features/meals/ate_out_sheet.dart';
import 'package:pinggan_app/features/plan/meal_plan_screen.dart';
import 'package:pinggan_app/features/plan/plan_setup_screen.dart';
import 'package:pinggan_app/features/progress/progress_screen.dart';
import 'package:pinggan_app/features/progress/weigh_ins_screen.dart';
import 'package:pinggan_app/features/progress/workout_history_screen.dart';
import 'package:pinggan_app/features/settings/settings_screen.dart';
import 'package:pinggan_app/features/settings/shop_sheet.dart';
import 'package:pinggan_app/features/today/today_screen.dart';
import 'package:pinggan_app/features/workout/session_screen.dart';
import 'package:pinggan_app/features/workout/workout_screen.dart';
import 'package:pinggan_app/theme/app_theme.dart';

import 'support/fake_prices.dart';
import 'support/seed_profile.dart';

/// A load that fails is retried by Riverpod for most of a minute, as
/// loading with the error kept. Every screen says so straight away instead
/// of spinning. Each test stays well inside the retries.
void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  late AppDatabase db;
  final broken = Exception('disk read failed');

  setUp(() {
    db = AppDatabase(
      DatabaseConnection(
        NativeDatabase.memory(),
        closeStreamsSynchronously: true,
      ),
    );
  });

  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 10; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 10)),
      );
      await tester.pump(const Duration(milliseconds: 20));
    }
  }

  Future<void> show(
    WidgetTester tester,
    Widget app, {
    List<Override> overrides = const [],
    String? dropTable,
    Future<void> Function()? seed,
    Duration? Function(int, Object)? retry,
  }) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.75;
    addTearDown(tester.view.reset);
    await tester.runAsync(() async {
      await seedProfile(db);
      await db.savePlan('Week A', const WeekPlan([]), follow: true);
      await seed?.call();
      // For a screen's private providers: its query then fails for real.
      if (dropTable != null) {
        await db.customStatement('PRAGMA foreign_keys = OFF');
        await db.customStatement('DROP TABLE $dropTable');
      }
    });
    await tester.pumpWidget(
      ProviderScope(
        retry: retry,
        overrides: [
          databaseProvider.overrideWithValue(db),
          httpClientProvider.overrideWithValue(offlineClient()),
          ...overrides,
        ],
        child: app,
      ),
    );
    await settle(tester);
  }

  Future<void> close(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.runAsync(db.close);
  }

  Widget page(Widget child) => MaterialApp(
    theme: buildAppTheme(),
    home: Scaffold(body: child),
  );

  final goalFails = activeGoalProvider.overrideWith(
    (ref) => Stream.error(broken),
  );
  final pricesFail = priceBookProvider.overrideWith(
    (ref) => Future.error(broken),
  );

  for (final (name, screen, what, overrides, dropTable)
      in <(String, Widget, String, List<Override>, String?)>[
        ('Today', const TodayScreen(), 'Your goal', [goalFails], null),
        ('Progress', const ProgressScreen(), 'Your goal', [goalFails], null),
        (
          'Settings',
          const SettingsScreen(),
          'Your settings',
          [goalFails],
          null,
        ),
        (
          'Workout',
          const WorkoutScreen(),
          'Your split',
          [activeSplitProvider.overrideWith((ref) => Stream.error(broken))],
          null,
        ),
        (
          'Session',
          const SessionScreen(sessionId: 's'),
          'Your workout',
          [],
          'set_logs',
        ),
        (
          'Weigh-Ins',
          const WeighInsScreen(),
          'Your weigh-ins',
          [],
          'body_metrics',
        ),
        (
          'Workout History',
          const WorkoutHistoryScreen(),
          'Your workouts',
          [workoutHistoryProvider.overrideWith((ref) => Stream.error(broken))],
          null,
        ),
        (
          'Meal Plan',
          const MealPlanScreen(planId: 'p'),
          'Your meal plan',
          [pricesFail],
          null,
        ),
        (
          'Plan My Week',
          const PlanSetupScreen(),
          'Foods and prices',
          [pricesFail],
          null,
        ),
        (
          'Shop sheet',
          const ShopSheet(
            state: 'Selangor',
            district: 'Petaling',
            current: null,
          ),
          'The list of shops',
          [],
          'pc_premises',
        ),
      ]) {
    testWidgets('$name says so when its load fails', (tester) async {
      await show(
        tester,
        page(screen),
        overrides: overrides,
        dropTable: dropTable,
      );
      expect(find.textContaining('$what couldn\'t be loaded'), findsOneWidget);
      expect(find.byType(CircularProgressIndicator), findsNothing);
      await close(tester);
    });
  }

  for (final (name, overrides) in [
    (
      'start-up',
      [startupProvider.overrideWith((ref) => Future<void>.error(broken))],
    ),
    (
      'the profile',
      [
        startupProvider.overrideWith((ref) async {}),
        profileProvider.overrideWith((ref) => Stream.error(broken)),
      ],
    ),
  ]) {
    testWidgets('the app says it could not start when $name fails', (
      tester,
    ) async {
      await show(tester, const PingganApp(), overrides: overrides);
      expect(find.textContaining('Pinggan could not start.'), findsOneWidget);
      await close(tester);
    });
  }

  testWidgets('the plan card on Today says so when prices fail', (
    tester,
  ) async {
    await show(tester, page(const TodayScreen()), overrides: [pricesFail]);
    await tester.tap(find.text('Plan'));
    await tester.pump();
    // Past the card's switch, still inside the retries.
    await tester.pump(const Duration(seconds: 1));
    await tester.pump();
    expect(
      find.textContaining('Your meal plan couldn\'t be loaded'),
      findsOneWidget,
    );
    await close(tester);
  });

  // Once Riverpod gives up, the state is an error that isn't loading.
  for (final (name, fails) in [
    (
      'exercises',
      exercisesProvider.overrideWith((ref) => Stream.error(broken)),
    ),
    ('split', activeSplitProvider.overrideWith((ref) => Stream.error(broken))),
  ]) {
    testWidgets('Session still says so when the $name stop retrying', (
      tester,
    ) async {
      await show(
        tester,
        page(const SessionScreen(sessionId: 's')),
        overrides: [fails],
        seed: () => db
            .into(db.workoutSessions)
            .insert(
              WorkoutSessionsCompanion.insert(
                id: const Value('s'),
                date: '2026-12-12',
                startedAt: DateTime(2026, 12, 12, 10),
              ),
            ),
        retry: (_, _) => null,
      );
      expect(
        find.textContaining('Your workout couldn\'t be loaded'),
        findsOneWidget,
      );
      expect(find.text('Finish'), findsNothing);
      await close(tester);
    });
  }

  testWidgets('Ate Out says so when the dishes can\'t be read', (tester) async {
    await show(
      tester,
      page(
        Consumer(
          builder: (context, ref, _) => TextButton(
            onPressed: () => showAteOutSheet(
              context,
              ref,
              day: '2026-12-12',
              slot: MealSlot.lunch,
            ),
            child: const Text('Open'),
          ),
        ),
      ),
      dropTable: 'foods',
    );
    await tester.tap(find.text('Open'));
    await settle(tester);
    expect(
      find.textContaining('Your dishes couldn\'t be loaded'),
      findsOneWidget,
    );
    expect(find.byType(CircularProgressIndicator), findsNothing);
    await close(tester);
  });

  testWidgets('a retry that works replaces the message', (tester) async {
    var loads = 0;
    await show(
      tester,
      page(const WorkoutHistoryScreen()),
      overrides: [
        workoutHistoryProvider.overrideWith(
          (ref) => ++loads == 1 ? Stream.error(broken) : Stream.value(const []),
        ),
      ],
    );
    // Riverpod's first retry comes 200 ms after the failure.
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pump();
    expect(loads, 2);
    expect(find.textContaining('couldn\'t be loaded'), findsNothing);
    expect(find.textContaining('No workouts yet'), findsOneWidget);
    await close(tester);
  });

  testWidgets('a load still under way shows the spinner', (tester) async {
    await tester.pumpWidget(
      page(
        const LoadingOrFailed('Your goal', states: [AsyncLoading<Object?>()]),
      ),
    );
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(find.byType(LoadFailed), findsNothing);
  });
}
