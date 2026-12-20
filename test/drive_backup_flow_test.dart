import 'package:drift/drift.dart' show DatabaseConnection, driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pinggan_app/app/app.dart';
import 'package:pinggan_app/app/providers.dart';
import 'package:pinggan_app/data/database.dart';
import 'package:pinggan_app/data/progress_queries.dart';
import 'package:pinggan_app/data/queries.dart';

import 'support/fake_drive.dart';
import 'support/fake_prices.dart';

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  testWidgets('connect Drive, back up, then restore that backup', (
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
    final drive = FakeDrive();
    final today = isoDay(DateTime.now());
    await tester.runAsync(
      () => db.saveOnboarding(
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
          type: GoalType.maintain,
          rateKgPerWeek: 0,
          kcalTarget: 2400,
          proteinG: 140,
          carbG: 280,
          fatG: 75,
          startDate: today,
        ),
        weight: BodyMetricsCompanion.insert(date: today, weightKg: 70),
      ),
    );

    Future<void> settle() async {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 100)),
      );
      await tester.pumpAndSettle();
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

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          databaseProvider.overrideWithValue(db),
          httpClientProvider.overrideWithValue(offlineClient()),
          driveStoreProvider.overrideWithValue(drive),
        ],
        child: const PingganApp(),
      ),
    );
    await waitFor(find.text('Settings'));
    await tester.tap(find.text('Settings').last);
    await settle();

    // Off until connected.
    final row = find.text('Google Drive Backup');
    await tester.scrollUntilVisible(
      row,
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Off'), findsOneWidget);
    // Clear of the bottom nav bar before tapping.
    await tester.drag(find.byType(Scrollable).first, const Offset(0, -300));
    await settle();

    await tester.tap(row);
    await settle();
    await tester.tap(find.text('Connect Google Drive'));
    await settle();
    expect(find.text('me@example.com'), findsOneWidget);
    expect(find.text('No backup yet.'), findsOneWidget);

    await tester.tap(find.text('Back Up Now'));
    await settle();
    expect(drive.files, hasLength(1));
    expect(find.textContaining('Last backed up'), findsOneWidget);

    // Log a weight after the backup; restoring brings back 70 kg.
    await tester.runAsync(() => db.saveWeight(date: today, kg: 69));
    await tester.tap(find.text('Restore from Google Drive'));
    await settle();
    await tester.tap(find.byIcon(Icons.history));
    await settle();
    expect(find.text('Restore This Backup?'), findsOneWidget);
    await tester.tap(find.text('Restore'));
    await settle();
    expect(find.text('Backup restored.'), findsOneWidget);

    final weights = await tester.runAsync(
      () => db.watchWeightsBetween(today, today).first,
    );
    expect(weights!.single.weightKg, 70);
    // The row now shows when it was backed up.
    expect(find.textContaining('Backed Up'), findsOneWidget);

    await tester.pumpWidget(const SizedBox());
    await tester.runAsync(db.close);
  });
}
