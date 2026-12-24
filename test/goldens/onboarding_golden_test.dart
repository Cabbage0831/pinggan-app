@Tags(['golden'])
library;

import 'dart:io';

import 'package:clock/clock.dart';
import 'package:drift/drift.dart' show DatabaseConnection, driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pinggan_app/app/app.dart';
import 'package:pinggan_app/app/providers.dart';
import 'package:pinggan_app/app/reminders.dart';
import 'package:pinggan_app/data/database.dart';
import 'package:pinggan_app/data/getting_started_queries.dart';
import 'package:pinggan_app/data/progress_queries.dart';

import '../support/fake_meal_scan.dart';
import '../support/fake_prices.dart';
import '../support/fake_scheduler.dart';
import '../support/golden_fonts.dart';
import '../support/seed_profile.dart';

/// Screenshots of onboarding (item 18, PR 11): Welcome, its restore sheet,
/// the four steps, an error scrolled into view, and About You opened from
/// Settings; Welcome and step 1 also in dark and at double-size text. Then
/// Today with the Getting Started card, one step ticked.
/// Linux only, like screens_golden_test.dart. Refresh with
/// `flutter test --update-goldens test/goldens`.
void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  setUpAll(loadAppFonts);
  final now = DateTime(2026, 12, 12, 10);

  Future<void> run(
    WidgetTester tester,
    Future<void> Function(
      Future<void> Function(String) shot,
      Future<void> Function([int]) settle,
    )
    body, {
    bool seeded = false,
    bool gettingStarted = false,
    bool dark = false,
  }) => withClock(Clock.fixed(now), () async {
    tester.view.physicalSize = const Size(1080, 2340);
    tester.view.devicePixelRatio = 2.75;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);
    if (dark) {
      tester.platformDispatcher.platformBrightnessTestValue = Brightness.dark;
    }
    final db = AppDatabase(
      DatabaseConnection(
        NativeDatabase.memory(),
        closeStreamsSynchronously: true,
      ),
    );
    if (seeded) await tester.runAsync(() => seedProfile(db));
    if (gettingStarted) {
      await tester.runAsync(() async {
        await seedProfile(db, day: '2026-12-11');
        await db.saveGettingStartedOn(true);
        await db.saveWeight(date: '2026-12-12', kg: 59.8);
      });
    }

    Future<void> settle([int frames = 30]) async {
      for (var i = 0; i < frames; i++) {
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 20)),
        );
        await tester.pump(const Duration(milliseconds: 100));
      }
    }

    Future<void> shot(String name) async {
      await settle();
      await expectLater(
        find.byType(PingganApp),
        matchesGoldenFile('screens/$name.png'),
      );
    }

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          databaseProvider.overrideWithValue(db),
          httpClientProvider.overrideWithValue(offlineClient()),
          reminderSchedulerProvider.overrideWithValue(FakeScheduler()),
          if (gettingStarted)
            mealScannerProvider.overrideWithValue(FakeMealScanner()),
        ],
        child: const PingganApp(),
      ),
    );
    await settle(40);
    await body(shot, settle);
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.runAsync(db.close);
  });

  Finder field(String label) => find.descendant(
    of: find
        .ancestor(of: find.text(label), matching: find.byType(Column))
        .first,
    matching: find.byType(TextFormField),
  );

  testWidgets('onboarding', skip: !Platform.isLinux, (tester) async {
    await run(tester, (shot, settle) async {
      await shot('welcome');
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      await shot('welcome_large_text');
      expect(tester.takeException(), isNull);
      tester.platformDispatcher.clearTextScaleFactorTestValue();

      await tester.tap(find.text('I Have a Backup'));
      await shot('welcome_restore');
      await tester.tapAt(const Offset(20, 40)); // close the sheet
      await settle(10);

      await tester.tap(find.text('Get Started'));
      await shot('about_you');
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      await shot('about_you_large_text');
      expect(tester.takeException(), isNull);
      // Next from the bottom: the first error scrolls into view.
      await tester.drag(find.byType(Scrollable).first, const Offset(0, -3000));
      await settle(5);
      await tester.tap(find.text('Next'));
      await shot('about_you_error');
      tester.platformDispatcher.clearTextScaleFactorTestValue();
      await settle(5);

      await tester.enterText(field('Age'), '26');
      await tester.enterText(field('Height'), '175');
      await tester.enterText(field('Weight'), '78');
      await tester.ensureVisible(find.widgetWithText(ChoiceChip, '4'));
      await settle(3);
      await tester.tap(find.widgetWithText(ChoiceChip, '4'));
      await tester.tap(find.text('Next'));
      await settle(10);
      for (final (hint, item) in [
        ('Choose', 'Selangor'),
        ('Choose', 'Petaling'),
      ]) {
        await tester.tap(find.text(hint).first);
        await settle(5);
        await tester.tap(find.text(item).last);
        await settle(5);
      }
      await tester.enterText(field('Weekly Food Budget'), '150');
      await shot('where_you_shop');
      await tester.tap(find.text('Next'));
      await shot('goal');
      await tester.tap(find.text('Next'));
      await settle(10);
      await tester.tap(find.byType(Switch).first);
      await tester.tap(find.byType(Switch).last);
      await shot('reminders_step');
      tester.platformDispatcher.platformBrightnessTestValue = Brightness.dark;
      await shot('reminders_step_dark');
      tester.platformDispatcher.clearPlatformBrightnessTestValue();
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      await shot('reminders_step_large_text');
      expect(tester.takeException(), isNull);
    });
  });

  testWidgets('onboarding in dark', skip: !Platform.isLinux, (tester) async {
    await run(dark: true, tester, (shot, settle) async {
      await shot('welcome_dark');
      await tester.tap(find.text('Get Started'));
      await shot('about_you_dark');
    });
  });

  testWidgets('About You from Settings', skip: !Platform.isLinux, (
    tester,
  ) async {
    await run(seeded: true, tester, (shot, settle) async {
      await tester.tap(find.text('Settings').last);
      await settle(10);
      await tester.tap(find.text('About You'));
      await shot('settings_about_you');
    });
  });

  testWidgets('Getting Started on Today', skip: !Platform.isLinux, (
    tester,
  ) async {
    await run(gettingStarted: true, tester, (shot, settle) async {
      await shot('getting_started');
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      await shot('getting_started_large_text');
      expect(tester.takeException(), isNull);
    });
  });

  testWidgets('Getting Started in dark', skip: !Platform.isLinux, (
    tester,
  ) async {
    await run(gettingStarted: true, dark: true, tester, (shot, settle) async {
      await shot('getting_started_dark');
    });
  });
}
