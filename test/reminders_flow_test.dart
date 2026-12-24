import 'dart:convert';
import 'dart:io';

import 'package:clock/clock.dart';
import 'package:drift/drift.dart' show DatabaseConnection, driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pinggan_app/app/app.dart';
import 'package:pinggan_app/app/providers.dart';
import 'package:pinggan_app/data/adaptive_queries.dart';
import 'package:pinggan_app/data/database.dart';
import 'package:pinggan_app/data/progress_queries.dart';
import 'package:pinggan_app/data/queries.dart';
import 'package:pinggan_app/data/seed/bundled_exercises.dart';
import 'package:pinggan_app/data/settings_queries.dart';
import 'package:pinggan_app/data/workout_queries.dart';
import 'package:pinggan_app/domain/reminders.dart';
import 'package:pinggan_app/domain/splits.dart';
import 'package:pinggan_app/features/shell/home_shell.dart';
import 'package:pinggan_app/features/workout/split_editor_screen.dart';

import 'support/fake_phone.dart';
import 'support/fake_prices.dart';
import 'support/seed_profile.dart';

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  final today = isoDay(DateTime.now());

  late AppDatabase db;
  late FakePhone phone;

  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 6; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 40)),
      );
      await tester.pump(const Duration(milliseconds: 250));
    }
  }

  Future<void> open(
    WidgetTester tester, {
    Future<void> Function()? seed,
  }) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.75;
    addTearDown(tester.view.reset);
    db = AppDatabase(
      DatabaseConnection(
        NativeDatabase.memory(),
        closeStreamsSynchronously: true,
      ),
    );
    await tester.runAsync(() async {
      await importBundledExercises(
        db,
        jsonDecode(File('assets/data/exercises.json').readAsStringSync())
            as Map<String, dynamic>,
      );
      await seedProfile(db, day: today);
      await db.saveSplit(
        splitTemplates.firstWhere((t) => t.key == 'ppl_3').build(),
      );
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
    for (var i = 0; i < 40 && find.byType(HomeShell).evaluate().isEmpty; i++) {
      await settle(tester);
    }
    await settle(tester);
  }

  Future<void> close(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox());
    await tester.runAsync(db.close);
    phone.remove();
  }

  ProviderContainer box(WidgetTester tester) => ProviderScope.containerOf(
    tester.element(find.byType(HomeShell, skipOffstage: false)),
    listen: false,
  );

  int tab(WidgetTester tester) => box(tester).read(homeTabProvider);

  Future<List<Reminder>> rows(WidgetTester tester) async =>
      (await tester.runAsync(() => db.select(db.reminders).get()))!;

  Finder switchOf(String label) => find.descendant(
    of: find.byWidgetPredicate(
      (w) => w is Semantics && w.properties.label == '$label reminder',
    ),
    matching: find.byType(Switch),
  );

  Future<void> goToReminders(WidgetTester tester) async {
    box(tester).read(homeTabProvider.notifier).show(4);
    await settle(tester);
    await tester.scrollUntilVisible(
      switchOf('Budget Alerts'),
      200,
      scrollable: find.byType(Scrollable).hitTestable().first,
    );
    await settle(tester);
  }

  /// Scrolls to it first.
  Future<void> tapOn(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder);
    await settle(tester);
    await tester.tap(finder);
  }

  /// Leaves the app for another one and comes back.
  Future<void> away(WidgetTester tester) async {
    for (final s in [
      AppLifecycleState.inactive,
      AppLifecycleState.hidden,
      AppLifecycleState.paused,
      AppLifecycleState.hidden,
      AppLifecycleState.inactive,
      AppLifecycleState.resumed,
    ]) {
      tester.binding.handleAppLifecycleStateChanged(s);
    }
    await settle(tester);
  }

  final weightDialog = find.text('Today\'s Weight');

  testWidgets('a weigh-in tap opens one dialog, over the screen', (
    tester,
  ) async {
    phone = FakePhone();
    await open(tester);
    unawaitedPush(tester, const Scaffold(body: Text('Half filled in')));
    await settle(tester);

    await phone.tap('weighIn');
    await phone.tap('weighIn');
    await settle(tester);
    expect(weightDialog, findsOneWidget);
    await phone.tap('weighIn');
    await settle(tester);
    expect(weightDialog, findsOneWidget);
    // Today's weight is there to change.
    expect(find.widgetWithText(TextField, '60'), findsOneWidget);

    await tester.enterText(find.byType(TextField), '59.5');
    await tester.pump();
    await tester.tap(find.text('Save'));
    await settle(tester);
    expect(find.text('Half filled in'), findsOneWidget);
    final last = await tester.runAsync(db.latestWeight);
    expect((last!.date, last.weightKg), (today, 59.5));
    await close(tester);
  });

  testWidgets('a tap that opened the app is opened once', (tester) async {
    phone = FakePhone()..openedWith = 'weighIn';
    await open(tester);
    expect(weightDialog, findsOneWidget);
    await tester.tap(find.text('Cancel'));
    await settle(tester);
    expect(weightDialog, findsNothing);
    await close(tester);
  });

  testWidgets('a workout tap closes screens and shows the tab', (tester) async {
    phone = FakePhone();
    await open(tester);
    unawaitedPush(tester, const Scaffold(body: Text('One')));
    await settle(tester);
    unawaitedPush(tester, const Scaffold(body: Text('Two')));
    await settle(tester);
    await phone.tap('workout');
    await settle(tester);
    expect(tab(tester), HomeShell.workoutTab);
    expect(find.text('One', skipOffstage: false), findsNothing);
    expect(find.text('Two', skipOffstage: false), findsNothing);
    await close(tester);
  });

  testWidgets('a workout tap asks once about unsaved split changes', (
    tester,
  ) async {
    phone = FakePhone();
    await open(tester);
    final split = await tester.runAsync(() => db.watchActiveSplit().first);
    unawaitedPush(tester, SplitEditorScreen(draft: split!.copy()));
    await settle(tester);
    await tester.tap(find.byTooltip('Add a day'));
    await settle(tester);

    await phone.tap('workout');
    await settle(tester);
    expect(find.text('Discard Changes?'), findsOneWidget);
    expect(find.byType(SplitEditorScreen), findsOneWidget);
    // Going on editing keeps the screen and its changes.
    Navigator.of(tester.element(find.text('Discard Changes?'))).pop(false);
    await settle(tester);
    expect(find.text('Discard Changes?'), findsNothing);
    expect(find.text('Day 4'), findsWidgets);
    await close(tester);
  });

  testWidgets('Settings: weigh-in days, workout times and the follow-up', (
    tester,
  ) async {
    phone = FakePhone();
    await open(tester);
    await goToReminders(tester);

    // The follow-up is off, and can't be turned on, without the workout.
    expect(tester.widget<Switch>(switchOf('Workout Follow-Up')).value, isFalse);
    expect(
      tester.widget<Switch>(switchOf('Workout Follow-Up')).onChanged,
      isNull,
    );
    await tapOn(tester, switchOf('Workout'));
    await settle(tester);
    expect(tester.widget<Switch>(switchOf('Workout Follow-Up')).value, isTrue);
    expect(find.text('Training days at 19:00'), findsOneWidget);
    await tapOn(tester, switchOf('Workout Follow-Up'));
    await settle(tester);
    expect(tester.widget<Switch>(switchOf('Workout Follow-Up')).value, isFalse);

    await tapOn(tester, find.text('Every day'));
    await settle(tester);
    for (final day in ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat']) {
      await tester.tap(find.widgetWithText(FilterChip, day));
      await settle(tester);
    }
    // The last day can't go.
    expect(
      tester
          .widget<FilterChip>(find.widgetWithText(FilterChip, 'Sun'))
          .onSelected,
      isNull,
    );
    await tester.tap(find.widgetWithText(FilterChip, 'Wed'));
    await settle(tester);
    await tester.tap(find.text('Done'));
    await settle(tester);
    expect(find.text('Wed, Sun'), findsOneWidget);

    await tapOn(tester, find.text('Training days at 19:00'));
    await settle(tester);
    expect(find.text('Wednesday · Pull'), findsOneWidget);
    Future<void> pick(String hour) async {
      await tester.tap(find.text('Wednesday · Pull'));
      await settle(tester);
      // Type the time: the dial has no text to tap.
      await tester.tap(find.byIcon(Icons.keyboard_outlined));
      await settle(tester);
      await tester.enterText(find.byType(TextField).first, hour);
      await tester.tap(find.text('OK'));
      await settle(tester);
    }

    await pick('9');
    final r = reminderSettings(await rows(tester))
        .firstWhere((r) => r.kind == ReminderKind.workout);
    expect(r.minuteOfDay, 1080);
    expect(r.dayMinutes.keys, [3]);
    expect(workoutMinute(r.minuteOn(3)) % 60, 0);
    expect(find.textContaining('Pick 1:00 or later'), findsNothing);
    await tester.tap(find.text('Done'));
    await settle(tester);
    expect(find.text('Training days, at different times'), findsOneWidget);
    await close(tester);
  });

  testWidgets('fast taps on the last two weigh-in days leave one (BUG-077)', (
    tester,
  ) async {
    phone = FakePhone();
    await open(
      tester,
      seed: () async {
        await db.saveReminder(
          ReminderKind.weighIn,
          null,
          minuteOfDay: 450,
          enabled: true,
        );
        for (var w = 1; w <= 5; w++) {
          await db.saveReminder(
            ReminderKind.weighIn,
            null,
            weekday: w,
            minuteOfDay: 450,
            enabled: false,
          );
        }
      },
    );
    await goToReminders(tester);
    await tapOn(tester, find.textContaining('Weigh-In · '));
    await settle(tester);
    await tester.tap(find.widgetWithText(FilterChip, 'Sat'));
    await tester.tap(find.widgetWithText(FilterChip, 'Sun'));
    await settle(tester);
    final off = (await rows(tester)).where((r) => !r.enabled);
    expect(off.map((r) => r.weekday), hasLength(6));
    await close(tester);
  });

  testWidgets('coming back on a new day books one more day', (tester) async {
    phone = FakePhone();
    var ahead = Duration.zero;
    await withClock(Clock(() => DateTime.now().add(ahead)), () async {
      await open(
        tester,
        seed: () => db.saveReminder(
          ReminderKind.weighIn,
          null,
          minuteOfDay: 450,
          enabled: true,
        ),
      );
      String pausedOn() =>
          '${phone.booked[pausedNoticeId]!['scheduledDateTime']}';
      final before = pausedOn();
      await away(tester);
      expect(pausedOn(), before);
      ahead = const Duration(days: 1);
      await away(tester);
      expect(pausedOn().compareTo(before), greaterThan(0));
    });
    await close(tester);
  });

  testWidgets('the 7th weigh-in in a row says so, once', (tester) async {
    phone = FakePhone();
    final now = DateTime.now();
    await open(
      tester,
      seed: () async {
        await db.delete(db.bodyMetrics).go();
        for (var ago = 6; ago >= 1; ago--) {
          await db.saveWeight(
            date: isoDay(DateTime(now.year, now.month, now.day - ago)),
            kg: 60,
          );
        }
      },
    );
    Future<void> weighIn(String kg) async {
      await phone.tap('weighIn');
      await settle(tester);
      await tester.enterText(
        find.descendant(
          of: find.byType(AlertDialog),
          matching: find.byType(TextField),
        ),
        kg,
      );
      await tester.pump();
      await tester.tap(find.text('Save'));
      await settle(tester);
    }

    final said = find.textContaining('7 days of weigh-ins in a row');
    await weighIn('60');
    expect(said, findsOneWidget);
    ScaffoldMessenger.of(tester.element(find.byType(HomeShell)))
        .removeCurrentSnackBar();
    await settle(tester);
    await weighIn('61');
    expect(said, findsNothing);
    await close(tester);
  });

  testWidgets('Settings says when reminders are blocked or quiet', (
    tester,
  ) async {
    phone = FakePhone();
    await open(
      tester,
      seed: () async {
        await db.saveReminder(
          ReminderKind.weighIn,
          null,
          minuteOfDay: 450,
          enabled: true,
        );
        await db.pauseAdaptive(today, PauseReason.travel);
      },
    );
    await goToReminders(tester);
    final quiet = find.textContaining('are quiet while adaptive');
    final blocked = find.textContaining('Notifications are off for Pinggan');
    expect(quiet, findsOneWidget);
    expect(blocked, findsNothing);

    phone.allowed = false;
    await away(tester);
    expect(blocked, findsOneWidget);
    expect(quiet, findsNothing);
    phone.allowed = true;
    await away(tester);
    expect(blocked, findsNothing);
    expect(quiet, findsOneWidget);
    await close(tester);
  });
}

/// Opens [page] over the home shell.
void unawaitedPush(WidgetTester tester, Widget page) {
  tester
      .state<NavigatorState>(find.byType(Navigator).first)
      .push(MaterialPageRoute<void>(builder: (_) => page))
      .ignore();
}
