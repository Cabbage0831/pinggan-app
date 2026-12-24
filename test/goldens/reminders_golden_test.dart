@Tags(['golden'])
library;

import 'dart:convert';
import 'dart:io';

import 'package:clock/clock.dart';
import 'package:drift/drift.dart' show DatabaseConnection, driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pinggan_app/app/app.dart';
import 'package:pinggan_app/app/notifications.dart';
import 'package:pinggan_app/app/providers.dart';
import 'package:pinggan_app/data/database.dart';
import 'package:pinggan_app/data/seed/bundled_exercises.dart';
import 'package:pinggan_app/data/settings_queries.dart';
import 'package:pinggan_app/data/workout_queries.dart';
import 'package:pinggan_app/domain/splits.dart';

import '../support/fake_prices.dart';
import '../support/golden_fonts.dart';
import '../support/seed_profile.dart';

/// Screenshots of the reminders in Settings (item 12). See
/// `screens_golden_test.dart` for how to refresh them.
void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  setUpAll(loadAppFonts);
  final now = DateTime(2026, 12, 21, 10);

  for (final dark in [false, true]) {
    testWidgets(
      'reminders${dark ? ' in dark' : ''}',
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
        await tester.runAsync(() async {
          await importBundledExercises(
            db,
            jsonDecode(File('assets/data/exercises.json').readAsStringSync())
                as Map<String, dynamic>,
          );
          await seedProfile(db, day: '2026-12-01');
          await db.saveSplit(
            splitTemplates.firstWhere((t) => t.key == 'ppl_3').build(),
          );
          Future<void> save(
            ReminderKind kind,
            int minute, {
            int? weekday,
            bool on = true,
          }) => db.saveReminder(
            kind,
            null,
            weekday: weekday,
            minuteOfDay: minute,
            enabled: on,
          );
          await save(ReminderKind.weighIn, 450);
          for (final w in [2, 4, 6, 7]) {
            await save(ReminderKind.weighIn, 450, weekday: w, on: false);
          }
          await save(ReminderKind.workout, 1080);
          await save(ReminderKind.workout, 540, weekday: 5);
        });

        Future<void> settle([int frames = 12]) async {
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

        var allowed = true;
        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              databaseProvider.overrideWithValue(db),
              httpClientProvider.overrideWithValue(offlineClient()),
              notificationsEnabledProvider.overrideWith((ref) async => allowed),
            ],
            child: const PingganApp(),
          ),
        );
        await settle(40);
        await tester.tap(
          find.descendant(
            of: find.byType(NavigationBar),
            matching: find.text('Settings'),
          ),
        );
        await settle();
        await tester.scrollUntilVisible(
          find.text('Budget Alerts'),
          200,
          scrollable: find.byType(Scrollable).hitTestable().first,
        );
        await tester.ensureVisible(find.text('Reminders'));
        await shot('settings_reminders');

        await tester.tap(find.text('Mon, Wed, Fri'));
        await shot('reminder_weigh_in');
        if (!dark) {
          platform.textScaleFactorTestValue = 2;
          await shot('reminder_weigh_in_large_text');
          expect(tester.takeException(), isNull);
          platform.clearTextScaleFactorTestValue();
          await settle(5);
        }
        await tester.tap(find.text('Done'));
        await settle();
        await tester.tap(find.text('Training days, at different times'));
        await shot('reminder_workout');
        await tester.tap(find.text('Done'));
        await settle();

        allowed = false;
        ProviderScope.containerOf(
          tester.element(find.text('Reminders')),
          listen: false,
        ).invalidate(notificationsEnabledProvider);
        await shot('settings_reminders_blocked');

        await tester.pumpWidget(const SizedBox());
        await tester.runAsync(db.close);
      }),
    );
  }
}
