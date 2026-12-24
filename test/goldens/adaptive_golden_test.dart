@Tags(['golden'])
library;

import 'dart:io';
import 'dart:math';

import 'package:clock/clock.dart';
import 'package:drift/drift.dart' show DatabaseConnection, driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pinggan_app/app/app.dart';
import 'package:pinggan_app/app/providers.dart';
import 'package:pinggan_app/data/database.dart';

import '../support/adaptive_seed.dart';
import '../support/fake_prices.dart';
import '../support/golden_fonts.dart';

/// Screenshots of adaptive targets (item 16): the check-in, and Today and
/// Progress around it. See `screens_golden_test.dart` for how to refresh
/// them.
void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  setUpAll(loadAppFonts);

  // Monday's check-in answered on Thursday, four weeks into the cut, so
  // the target changes mid-week.
  final now = DateTime(2026, 12, 17, 10);

  for (final dark in [false, true]) {
    testWidgets(
      'adaptive targets${dark ? ' in dark' : ''}',
      skip: !Platform.isLinux,
      (tester) => withClock(Clock.fixed(now), () async {
        tester.view.physicalSize = const Size(1080, 2340);
        tester.view.devicePixelRatio = 2.75;
        addTearDown(tester.view.reset);
        final platform = tester.platformDispatcher;
        if (dark) platform.platformBrightnessTestValue = Brightness.dark;
        addTearDown(platform.clearPlatformBrightnessTestValue);
        addTearDown(platform.clearTextScaleFactorTestValue);

        final db = AppDatabase(
          DatabaseConnection(
            NativeDatabase.memory(),
            closeStreamsSynchronously: true,
          ),
        );
        // Water weight and uneven days, the same on every run.
        final rng = Random(4);
        await tester.runAsync(
          () => seedCut(
            db,
            today: '2026-12-17',
            swing: (_) => rng.nextDouble() * 0.8 - 0.4,
            eats: (_) => 2100 + rng.nextInt(500) - 250,
          ),
        );

        Future<void> settle([int frames = 20]) async {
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
            matchesGoldenFile('screens/$name${dark ? '_dark' : ''}.png'),
          );
        }

        Future<void> tap(Finder f) async {
          await tester.ensureVisible(f);
          await settle(3);
          await tester.tap(f);
          await settle();
        }

        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              databaseProvider.overrideWithValue(db),
              httpClientProvider.overrideWithValue(offlineClient()),
            ],
            child: const PingganApp(),
          ),
        );
        await settle(40);
        await shot('check_in_ready');
        await tap(find.text('Check In'));
        await shot('check_in');
        if (!dark) {
          platform.textScaleFactorTestValue = 2;
          await shot('check_in_large_text');
          expect(tester.takeException(), isNull);
          platform.clearTextScaleFactorTestValue();
          await settle(5);
        }
        await tap(find.text('How Did We Get This?'));
        final page = find.byType(Scrollable).hitTestable().first;
        await tester.drag(page, const Offset(0, -900));
        await shot('check_in_why');
        await tap(find.text('Use New Target'));
        await shot('check_in_used');

        await tester.tap(
          find.descendant(
            of: find.byType(NavigationBar),
            matching: find.text('Progress'),
          ),
        );
        await settle();
        await tester.scrollUntilVisible(
          find.text('Estimated Burn'),
          300,
          scrollable: find.byType(Scrollable).hitTestable().first,
        );
        await tester.ensureVisible(find.text('Estimated Burn'));
        await shot('estimated_burn');
        // The week's target line steps down on Thursday.
        await tester.ensureVisible(find.text('This Week'));
        await shot('calories_target_step');
        if (!dark) {
          platform.textScaleFactorTestValue = 2;
          await settle(5);
          await tester.ensureVisible(find.text('This Week'));
          await shot('calories_target_step_large_text');
          expect(tester.takeException(), isNull);
          await tester.tap(
            find.descendant(
              of: find.byType(NavigationBar),
              matching: find.text('Home'),
            ),
          );
          await settle(5);
          await tester.scrollUntilVisible(
            find.text('Snack'),
            300,
            scrollable: find.byType(Scrollable).hitTestable().first,
          );
          await tester.ensureVisible(find.text('Breakfast'));
          await shot('today_skip_large_text');
          expect(tester.takeException(), isNull);
          platform.clearTextScaleFactorTestValue();
        }

        await tester.pumpWidget(const SizedBox.shrink());
        await tester.runAsync(db.close);
      }),
    );
  }
}
