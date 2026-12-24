import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart' show DatabaseConnection, driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pinggan_app/app/app.dart';
import 'package:pinggan_app/app/gemini_key.dart';
import 'package:pinggan_app/app/providers.dart';
import 'package:pinggan_app/app/reminders.dart';
import 'package:pinggan_app/data/database.dart';
import 'package:pinggan_app/data/gemini_key_store.dart';
import 'package:pinggan_app/data/queries.dart';
import 'package:pinggan_app/data/seed/bundled_exercises.dart';
import 'package:pinggan_app/domain/reminders.dart';
import 'package:pinggan_app/features/settings/file_actions.dart';

import 'support/fake_prices.dart';

class FakeScheduler implements ReminderScheduler {
  ReminderBookings applied = (plans: const [], keepShowing: const {});
  final shown = <String>[];
  var cancelledAll = false;

  @override
  Future<bool> ensurePermission() async => true;

  @override
  Future<void> apply(ReminderBookings bookings) async => applied = bookings;

  @override
  Future<void> showNow(
    int id, {
    required String title,
    required String body,
  }) async => shown.add(title);

  @override
  Future<void> cancelAll() async => cancelledAll = true;
}

/// The mocked phone storage, whose delete can fail as the Keystore's can.
class FakeKeyStore extends GeminiKeyStore {
  bool failDelete = false;

  @override
  Future<void> delete() async {
    if (failDelete) throw PlatformException(code: 'keystore');
    await super.delete();
  }
}

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  testWidgets('Settings: budget, sets range, reminder, export, delete all', (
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
    await const GeminiKeyStore().write('AQ.mine');
    final today = isoDay(DateTime.now());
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
          trainingDaysPerWeek: 4,
          state: 'Selangor',
          district: 'Petaling',
        ),
        goal: GoalsCompanion.insert(
          type: GoalType.cut,
          rateKgPerWeek: 0.5,
          kcalTarget: 2450,
          proteinG: 160,
          carbG: 250,
          fatG: 70,
          startDate: today,
        ),
        weight: BodyMetricsCompanion.insert(date: today, weightKg: 80),
      );
    });

    final scheduler = FakeScheduler();
    final keyStore = FakeKeyStore();
    final shared = <OutFile>[];

    Future<void> settle() async {
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
    }

    Future<void> waitFor(Finder finder) async {
      for (var i = 0; i < 200 && finder.evaluate().isEmpty; i++) {
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 50)),
        );
        // Fake time moves with real time, so slides (e.g. to a tab) finish.
        await tester.pump(const Duration(milliseconds: 50));
      }
      expect(finder, findsWidgets);
    }

    Future<void> scrollTo(Finder finder) async {
      await tester.scrollUntilVisible(
        finder,
        200,
        scrollable: find.byType(Scrollable).hitTestable().first,
      );
      await settle();
    }

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          databaseProvider.overrideWithValue(db),
          httpClientProvider.overrideWithValue(offlineClient()),
          reminderSchedulerProvider.overrideWithValue(scheduler),
          geminiKeyStoreProvider.overrideWithValue(keyStore),
          shareFilesProvider.overrideWithValue((
            files, {
            String? subject,
          }) async {
            shared.addAll(files);
          }),
        ],
        child: const PingganApp(),
      ),
    );
    await waitFor(find.text('Settings'));
    await tester.tap(find.text('Settings').last);
    await waitFor(find.text('Cut · −0.5 kg/week'));
    await settle();
    expect(find.text('2,450 kcal'), findsOneWidget);
    expect(find.text('Petaling, Selangor'), findsOneWidget);

    // Weekly budget.
    await scrollTo(find.text('Weekly Food Budget'));
    await tester.ensureVisible(find.text('Weekly Food Budget'));
    await settle();
    await tester.tap(find.text('Weekly Food Budget'));
    await settle();
    await tester.enterText(find.byType(TextField), '150');
    await settle();
    await tester.tap(find.text('Save'));
    await waitFor(find.text('RM 150.00'));
    await settle();

    // Check for new prices on demand; offline, it says so.
    await scrollTo(find.text('Check for New Prices'));
    await tester.tap(find.text('Check for New Prices'));
    await waitFor(find.textContaining('Couldn\'t reach the price data'));
    ScaffoldMessenger.of(tester.element(find.text('Check for New Prices')))
        .hideCurrentSnackBar();
    await settle();

    // Sets per muscle range.
    await scrollTo(find.text('Sets per Muscle a Week'));
    await tester.tap(find.text('Sets per Muscle a Week'));
    await settle();
    await tester.enterText(find.byType(TextField).first, '12');
    await tester.enterText(find.byType(TextField).last, '18');
    await settle();
    await tester.tap(find.text('Save'));
    await waitFor(find.text('12–18'));
    await settle();

    // Lunch reminder on: one daily plan at 13:00.
    final lunch = find.descendant(
      of: find.byWidgetPredicate(
        (w) => w is Semantics && w.properties.label == 'Lunch reminder',
      ),
      matching: find.byType(Switch),
    );
    await scrollTo(lunch);
    await tester.tap(lunch);
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 200)),
    );
    await settle();
    expect(scheduler.applied.plans.map((p) => (p.title, p.at.hour)), [
      ('Log your lunch', 13),
    ]);

    // Export a backup.
    await scrollTo(find.text('Delete All Data'));
    await tester.tap(find.text('Export Data'));
    await settle();
    await tester.tap(find.text('Backup (JSON)'));
    for (var i = 0; i < 100 && shared.isEmpty; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 50)),
      );
      // Fake time moves with real time, so slides (e.g. to a tab) finish.
      await tester.pump(const Duration(milliseconds: 50));
    }
    expect(shared.single.name, 'pinggan-backup-$today.json');
    expect((jsonDecode(shared.single.text) as Map)['format'], 'pinggan-backup');

    // The phone can't delete the key: it says so and deletes nothing.
    keyStore.failDelete = true;
    await tester.tap(find.text('Delete All Data'));
    await settle();
    await tester.tap(find.text('Delete Everything'));
    await waitFor(find.textContaining('nothing was deleted'));
    expect(await keyStore.read(), 'AQ.mine');
    expect(await tester.runAsync(() => db.select(db.goals).get()), isNotEmpty);
    expect(scheduler.cancelledAll, isFalse);
    // Let the message go: it covers the row.
    await tester.pump(const Duration(seconds: 5));
    await settle();

    // Delete everything: back to the Welcome screen.
    keyStore.failDelete = false;
    await tester.tap(find.text('Delete All Data'));
    await settle();
    await tester.tap(find.text('Delete Everything'));
    await waitFor(find.text('Get Started'));
    expect(scheduler.cancelledAll, isTrue);
    expect(await const GeminiKeyStore().read(), isNull);
    expect(await tester.runAsync(() => db.select(db.goals).get()), isEmpty);

    await tester.pumpWidget(const SizedBox());
    await tester.runAsync(db.close);
  });
}
