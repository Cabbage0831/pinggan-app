import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart' show DatabaseConnection, driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pinggan_app/app/app.dart';
import 'package:pinggan_app/app/providers.dart';
import 'package:pinggan_app/data/database.dart';
import 'package:pinggan_app/data/queries.dart';
import 'package:pinggan_app/data/seed/bundled_exercises.dart';
import 'package:pinggan_app/data/workout_queries.dart';

import 'support/fake_prices.dart';

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  testWidgets('pick a template, change a target, save the split', (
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
        ],
        child: const PingganApp(),
      ),
    );
    await waitFor(find.text('Workout'));
    await tester.tap(find.text('Workout').last);
    await waitFor(find.text('Fits your 4 training days a week'));
    await settle();

    // The recommended template opens in the editor, unsaved.
    await tester.tap(find.text('Upper/Lower'));
    await waitFor(find.text('Save Split'));
    await settle();
    expect(find.text('Upper A'), findsWidgets);
    expect(find.text('4 training days · 73 sets'), findsOneWidget);

    // Bench press: one set more.
    await tester.tap(find.text('Bench press'));
    await settle();
    await tester.tap(find.byTooltip('One set more'));
    await settle();
    // 0 kg on a barbell: a session wouldn't log it, so it can't be the plan.
    final load = find.widgetWithText(TextField, 'Load');
    await tester.enterText(load, '0');
    await settle();
    expect(
      find.text('Enter a load above 0 kg, or leave it blank.'),
      findsOneWidget,
    );
    await tester.enterText(load, '');
    await settle();
    await tester.tap(find.text('Save · 5 × 6–8'));
    await settle();
    expect(find.text('5 × 6–8 · RPE 8 · rest 3:00'), findsOneWidget);

    await tester.tap(find.text('Save Split'));
    await waitFor(find.text('Edit Split'));
    await settle();
    expect(find.text('Sets per Muscle, per Week'), findsOneWidget);

    final saved = await tester.runAsync(() => db.watchActiveSplit().first);
    expect(saved!.name, 'Upper/Lower');
    expect(saved.days.first.exercises.first.sets, 5);

    // Leaving the editor with changes asks first.
    await tester.tap(find.text('Edit Split'));
    await waitFor(find.text('Save Split'));
    await settle();
    await tester.tap(find.byTooltip('Add a day'));
    await settle();
    expect(find.text('Day 5'), findsWidgets);
    await tester.pageBack();
    await settle();
    expect(find.text('Discard Changes?'), findsOneWidget);
    await tester.tap(find.text('Discard'));
    await settle();
    await settle();
    expect(find.text('Edit Split'), findsOneWidget);
    final still = await tester.runAsync(() => db.watchActiveSplit().first);
    expect(still!.days, hasLength(4));

    // Blocks and rolling (FR-SPLIT-6, 7): set in the editor, shown here.
    await tester.tap(find.text('Edit Split'));
    await waitFor(find.text('No blocks · missed days are skipped'));
    await settle();
    await tester.tap(find.text('No blocks · missed days are skipped'));
    await settle();
    await tester.tap(find.text('Train in Blocks'));
    await settle();
    await tester.tap(find.text('Roll Missed Days Forward'));
    await settle();
    await tester.tap(find.text('Done'));
    await settle();
    expect(
      find.text('6-week blocks · deload in week 6 · missed days roll forward'),
      findsOneWidget,
    );
    await tester.tap(find.text('Save Split'));
    await waitFor(find.text('Week 1 of 6'));
    expect(find.text('Upper/Lower'), findsWidgets);
    final blocked = await tester.runAsync(() => db.watchActiveSplit().first);
    expect(blocked!.rollMissedDays, isTrue);
    expect(
      blocked.startDate,
      isoDay(
        DateTime.now().subtract(Duration(days: DateTime.now().weekday - 1)),
      ),
    );

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.runAsync(db.close);
  });
}
