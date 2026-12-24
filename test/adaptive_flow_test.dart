import 'package:clock/clock.dart';
import 'package:drift/drift.dart' show DatabaseConnection, driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter/rendering.dart' show RenderParagraph;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pinggan_app/app/app.dart';
import 'package:pinggan_app/app/notifications.dart';
import 'package:pinggan_app/app/providers.dart';
import 'package:pinggan_app/data/adaptive_queries.dart';
import 'package:pinggan_app/data/database.dart';
import 'package:pinggan_app/data/plan_queries.dart';
import 'package:pinggan_app/data/queries.dart';
import 'package:pinggan_app/domain/adaptive.dart';
import 'package:pinggan_app/domain/meal_planner.dart';
import 'package:pinggan_app/domain/targets.dart';
import 'package:pinggan_app/features/adaptive/adaptive_note_card.dart';
import 'package:pinggan_app/domain/reminders.dart';
import 'package:pinggan_app/features/shell/home_shell.dart';

import 'support/adaptive_seed.dart';
import 'support/fake_prices.dart';

/// Adaptive targets on screen (item 16): Today's card, the check-in,
/// Automatic with Undo, skipped meals, and the settings.
void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  late AppDatabase db;
  setUp(
    () => db = AppDatabase(
      DatabaseConnection(
        NativeDatabase.memory(),
        closeStreamsSynchronously: true,
      ),
    ),
  );

  Future<void> settle(WidgetTester tester, [int frames = 12]) async {
    for (var i = 0; i < frames; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 20)),
      );
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  /// Opens the app on Monday 14 Dec, four weeks into a cut.
  Future<void> run(
    WidgetTester tester,
    Future<void> Function() body, {
    int loggedDays = 28,
    Future<void> Function()? seed,
  }) => withClock(Clock.fixed(DateTime(2026, 12, 14, 10)), () async {
    tester.view.physicalSize = const Size(1080, 2340);
    tester.view.devicePixelRatio = 2.75;
    addTearDown(tester.view.reset);
    await tester.runAsync(() async {
      await seedCut(db, today: '2026-12-14', loggedDays: loggedDays);
      await seed?.call();
    });
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          databaseProvider.overrideWithValue(db),
          httpClientProvider.overrideWithValue(offlineClient()),
        ],
        child: const PingganApp(),
      ),
    );
    final today = find.byTooltip('Previous day');
    for (var i = 0; i < 200 && today.evaluate().isEmpty; i++) {
      await settle(tester, 1);
    }
    await settle(tester);
    await body();
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.runAsync(db.close);
  });

  Future<List<TargetAdjustment>> checkIns(WidgetTester tester) async =>
      (await tester.runAsync(() => db.select(db.targetAdjustments).get()))!;

  Future<void> tap(WidgetTester tester, Finder f) async {
    await tester.ensureVisible(f);
    await settle(tester, 3);
    await tester.tap(f);
    await settle(tester);
  }

  Future<void> openSettings(WidgetTester tester) async {
    await tester.tap(
      find.descendant(
        of: find.byType(NavigationBar),
        matching: find.text('Settings'),
      ),
    );
    await settle(tester);
  }

  /// Today's header may have scrolled away.
  Future<void> previousDay(WidgetTester tester) async {
    await tester.drag(
      find.byType(Scrollable).hitTestable().first,
      const Offset(0, 3000),
    );
    await settle(tester);
    await tap(tester, find.byTooltip('Previous day'));
  }

  testWidgets('check in, see why, and use the new target', (tester) async {
    await run(tester, () async {
      expect(find.text('Weekly Check-In Ready'), findsOneWidget);
      await tap(tester, find.text('Check In'));

      expect(find.text('New Daily Target'), findsOneWidget);
      expect(find.text('1,930 kcal'), findsOneWidget);
      expect(find.text('170 less than 2,100 kcal'), findsOneWidget);
      expect(
        find.text('Down 0.20 kg a week. Your goal is 0.5 kg.'),
        findsOneWidget,
      );
      await tap(tester, find.text('How Did We Get This?'));
      expect(find.text('1. You ate about 2,100 kcal a day.'), findsOneWidget);
      expect(
        find.text('2. Your weight fell 0.20 kg a week, about 220 kcal a day.'),
        findsOneWidget,
      );
      expect(find.textContaining('That points to 2,320'), findsOneWidget);
      // Three meals at RM 5 for 2,100 kcal.
      await tester.scrollUntilVisible(
        find.text('What It Costs'),
        200,
        scrollable: find.byType(Scrollable).last,
      );
      expect(find.textContaining('RM 1.21 less a day'), findsOneWidget);

      await tap(tester, find.text('Use New Target'));
      expect((await checkIns(tester)).single.outcome, CheckInOutcome.accepted);
      // Back on Today, with the new target and where it came from.
      expect(find.byType(AdaptiveNoteCard), findsOneWidget);
      expect(find.text('Weekly Check-In Ready'), findsNothing);
      expect(find.text('1,930 kcal'), findsOneWidget);
      await tap(tester, find.text('Adjusted 14 Dec'));
      expect(find.text('2,100 → 1,930 kcal'), findsOneWidget);
      await tap(tester, find.text('Undo'));
      expect(find.text('Undone, back to 2,100 kcal'), findsOneWidget);
      expect(find.text('Undone Target'), findsOneWidget);
      await tester.tap(find.byTooltip('Back'));
      await settle(tester);
      expect(find.text('2,100 kcal'), findsOneWidget);
      // Yesterday was never changed.
      await previousDay(tester);
      expect(find.text('Adjusted 14 Dec'), findsNothing);
    });
  });

  testWidgets('Keep Current leaves the target and the card goes', (
    tester,
  ) async {
    await run(tester, () async {
      await tap(tester, find.text('Check In'));
      await tap(tester, find.text('Keep Current'));
      expect((await checkIns(tester)).single.outcome, CheckInOutcome.kept);
      expect(find.text('Weekly Check-In Ready'), findsNothing);
      expect(find.text('2,100 kcal'), findsOneWidget);
      // The history doesn't say the target fits: a change was turned down.
      await openSettings(tester);
      await tap(tester, find.text('Check-In History'));
      await tap(tester, find.text('Kept 2,100 kcal'));
      expect(find.text('Target Kept'), findsOneWidget);
      expect(find.text('Your Target Still Fits'), findsNothing);
    });
  });

  testWidgets('at the calorie floor, a slower goal is one tap away', (
    tester,
  ) async {
    await run(
      tester,
      seed: () async {
        await db.customStatement(
          'UPDATE goals SET rate_kg_per_week = 0.75, kcal_target = 1550',
        );
        await db.customStatement('UPDATE meal_entries SET kcal = kcal * 0.8');
      },
      () async {
        await tap(tester, find.text('Check In'));
        expect(find.text('1,500 kcal'), findsOneWidget);
        expect(find.textContaining('as low as Pinggan goes'), findsOneWidget);
        await tap(tester, find.text('Change Goal'));
        expect(find.text('Your Goal'), findsOneWidget);
      },
    );
  });

  testWidgets('meal names keep their line at double-size text', (tester) async {
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await run(tester, () async {
      // A narrow phone: 360 dp.
      tester.view.physicalSize = const Size(990, 2340);
      await settle(tester);
      await tester.scrollUntilVisible(
        find.text('Breakfast'),
        200,
        scrollable: find
            .descendant(
              of: find.byType(ListView),
              matching: find.byType(Scrollable),
            )
            .first,
      );
      await settle(tester);
      expect(tester.takeException(), isNull);
      final name = tester.renderObject<RenderParagraph>(find.text('Breakfast'));
      expect(name.size.height, lessThan(name.preferredLineHeight * 1.5));
    });
  });

  testWidgets('too little data says what is missing', (tester) async {
    await run(tester, loggedDays: 7, () async {
      expect(find.textContaining('Needs 3 more full days.'), findsOneWidget);
      expect(find.text('Check In'), findsNothing);
      await tap(tester, find.text('Skip This Week'));
      expect((await checkIns(tester)).single.outcome, CheckInOutcome.skipped);
      expect(find.text('Weekly Check-In'), findsNothing);
    });
  });

  testWidgets('Automatic applies it once, with Undo', (tester) async {
    await run(
      tester,
      seed: () => db.saveAdaptiveMode(AdaptiveMode.automatic),
      () async {
        expect((await checkIns(tester)).single.outcome, CheckInOutcome.auto);
        expect(find.text('Target Updated'), findsOneWidget);
        expect(find.textContaining('1,930 kcal a day, was'), findsOneWidget);
        await tap(tester, find.text('Undo'));
        expect((await checkIns(tester)).single.outcome, CheckInOutcome.undone);
        expect(find.text('Target Updated'), findsNothing);
        expect(find.text('2,100 kcal'), findsOneWidget);
      },
    );
  });

  testWidgets('Automatic asks when the estimate looks wrong', (tester) async {
    await run(
      tester,
      seed: () async {
        await db.saveAdaptiveMode(AdaptiveMode.automatic);
        // Half of what they ate isn't in the log.
        await db.customStatement('UPDATE meal_entries SET kcal = kcal / 2');
      },
      () async {
        expect(await checkIns(tester), isEmpty);
        await tap(tester, find.text('Check In'));
        expect(find.textContaining('far from what\'s usual'), findsOneWidget);
      },
    );
  });

  testWidgets('Off shows nothing', (tester) async {
    await run(
      tester,
      seed: () => db.saveAdaptiveMode(AdaptiveMode.off),
      () async {
        expect(find.textContaining('Check-In'), findsNothing);
        expect(find.text('Skip'), findsNothing);
      },
    );
  });

  testWidgets('a followed meal plan offers to re-plan', (tester) async {
    await run(
      tester,
      seed: () => db.savePlan('My Week', const WeekPlan([]), follow: true),
      () async {
        await tap(tester, find.text('Check In'));
        await tap(tester, find.text('Use New Target'));
        expect(find.text('Re-Plan Your Meals?'), findsOneWidget);
        await tap(tester, find.widgetWithText(FilledButton, 'Re-Plan'));
        expect(find.text('Plan My Week'), findsOneWidget);
        await tester.tap(find.byTooltip('Back'));
        await settle(tester);
        // Back lands on Today, not on the finished check-in.
        expect(find.text('Plan My Week'), findsNothing);
        await previousDay(tester);
      },
    );
  });

  testWidgets('a workout reminder tapped over the re-plan question', (
    tester,
  ) async {
    await run(
      tester,
      seed: () => db.savePlan('My Week', const WeekPlan([]), follow: true),
      () async {
        await tap(tester, find.text('Check In'));
        await tap(tester, find.text('Use New Target'));
        expect(find.text('Re-Plan Your Meals?'), findsOneWidget);
        ProviderScope.containerOf(
          tester.element(find.byType(HomeShell, skipOffstage: false)),
          listen: false,
        ).read(notificationTapProvider.notifier).add(ReminderTap.workout);
        await settle(tester);
        expect(find.text('Re-Plan Your Meals?'), findsNothing);
        // Only the check-in closed, not the app under it.
        expect(find.byType(HomeShell), findsOneWidget);
      },
    );
  });

  testWidgets('skip a meal on Today, and undo', (tester) async {
    await run(tester, () async {
      Future<DayMark> mark() async =>
          (await tester.runAsync(() => db.select(db.dayMarks).getSingle()))!;
      await tap(tester, find.text('Skip').first);
      expect((await mark()).skippedBreakfast, isTrue);
      expect(find.text('Skipped'), findsOneWidget);
      await tap(tester, find.text('Undo'));
      expect((await mark()).skippedBreakfast, isFalse);
      // A full day can be marked as not all logged.
      await previousDay(tester);
      expect(find.text('Skip'), findsNothing);
      final didnt = find.text('Didn\'t Log Everything');
      await tester.ensureVisible(didnt);
      await settle(tester, 3);
      await tester.tap(find.byType(Switch));
      await settle(tester);
      final marks = await tester.runAsync(() => db.select(db.dayMarks).get());
      expect(
        marks!.singleWhere((m) => m.date == '2026-12-13').partlyLogged,
        isTrue,
      );
    });
  });

  testWidgets('days with nothing logged suggest a pause', (tester) async {
    await run(
      tester,
      seed: () async {
        await db.customStatement(
          "DELETE FROM meal_entries WHERE date > '2026-12-08'",
        );
        // This week's is answered, so its card isn't in the way.
        final goal = (await db.watchActiveGoal().first)!;
        await db.recordCheckIn(
          const CheckIn(
            windowStart: '2026-11-16',
            windowEnd: '2026-12-13',
            weighIns: 0,
            completeDays: 0,
            current: _targets,
            next: _targets,
            estimate: null,
            reason: null,
          ),
          goalId: goal.id,
          today: '2026-12-14',
          outcome: CheckInOutcome.skipped,
        );
      },
      () async {
        expect(find.text('Taking a Break?'), findsOneWidget);
        expect(find.textContaining('since 9 Dec'), findsOneWidget);
        await tap(tester, find.text('Pause'));
        await tap(tester, find.text('Travelling'));
        final pause = await tester.runAsync(
          () => db.select(db.adaptivePauses).getSingle(),
        );
        expect(pause!.startDate, '2026-12-09');
        expect(find.text('Adaptive Targets Paused'), findsOneWidget);
        await tap(tester, find.text('Resume'));
        expect(find.text('Adaptive Targets Paused'), findsNothing);
        expect(find.text('Taking a Break?'), findsNothing);
      },
    );
  });

  testWidgets('Settings: mode, day, pause and history', (tester) async {
    await run(tester, () async {
      await tap(tester, find.text('Check In'));
      await tap(tester, find.text('Use New Target'));
      await openSettings(tester);
      // The goal row shows the target in use.
      expect(find.text('1,930 kcal'), findsOneWidget);
      await tap(tester, find.text('Check-In Day'));
      await tap(tester, find.text('Friday'));
      expect(find.text('Friday'), findsOneWidget);
      await tap(tester, find.text('Pause'));
      await tap(tester, find.text('Injury'));
      expect(find.text('Paused since 14 Dec'), findsOneWidget);
      await tap(tester, find.text('Resume'));
      expect(find.text('Pause'), findsOneWidget);
      await tap(tester, find.text('Check-In History'));
      expect(find.text('2,100 → 1,930 kcal'), findsOneWidget);
      await tester.tap(find.byTooltip('Back'));
      await settle(tester);
      await tap(tester, find.text('Weekly Check-In'));
      await tap(tester, find.widgetWithText(ListTile, 'Off'));
      expect(find.text('Check-In Day'), findsNothing);
      // Only the dev build has the testing tools.
      expect(find.text('Fake 4 Weeks of Data'), findsNothing);
    });
  });

  testWidgets('a new goal starts from the learned burn', (tester) async {
    await run(tester, () async {
      await tap(tester, find.text('Check In'));
      await tap(tester, find.text('Use New Target'));
      final burn = (await checkIns(tester)).single.burnKcal!;
      await openSettings(tester);
      await tap(tester, find.text('Cut · −0.5 kg/week').hitTestable());
      await tap(tester, find.text('Maintain'));
      await tap(tester, find.text('Save Goal'));
      final goal = await tester.runAsync(
        () => (db.select(
          db.goals,
        )..where((g) => g.type.equalsValue(GoalType.maintain))).getSingle(),
      );
      expect(goal!.kcalTarget, (burn / 10).round() * 10);
    });
  });

  testWidgets('with adaptive targets off, a new goal uses the formula', (
    tester,
  ) async {
    await run(tester, () async {
      const learned = 'What you burn comes from your weekly check-ins.';
      Future<void> openGoal() async {
        await tap(tester, find.text('Cut · −0.5 kg/week').hitTestable());
        await tester.scrollUntilVisible(
          find.textContaining(RegExp('$learned|Estimates to start from')),
          200,
          scrollable: find.byType(Scrollable).hitTestable().first,
        );
      }

      await tap(tester, find.text('Check In'));
      await tap(tester, find.text('Use New Target'));
      await openSettings(tester);
      await openGoal();
      expect(find.text(learned), findsOneWidget);
      await tester.tap(find.byTooltip('Back'));
      await settle(tester);
      await tester.runAsync(() => db.saveAdaptiveMode(AdaptiveMode.off));
      await settle(tester);
      await openGoal();
      expect(find.text(learned), findsNothing);
    });
  });
}

const _targets = DayTargets(kcal: 2100, proteinG: 150, carbG: 222, fatG: 68);
