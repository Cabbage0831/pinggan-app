import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart'
    show DatabaseConnection, Value, driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pinggan_app/app/app.dart';
import 'package:pinggan_app/app/providers.dart';
import 'package:pinggan_app/data/database.dart';
import 'package:pinggan_app/data/progress_queries.dart';
import 'package:pinggan_app/data/queries.dart';
import 'package:pinggan_app/data/seed/bundled_exercises.dart';

import 'support/fake_prices.dart';

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  testWidgets('Progress: weight trend, weigh in, calories, spend, 1RM', (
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
    final now = DateTime.now();
    String daysAgo(int n) => isoDay(DateTime(now.year, now.month, now.day - n));
    final today = daysAgo(0);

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
          weeklyBudgetRm: const Value(150),
        ),
        goal: GoalsCompanion.insert(
          type: GoalType.cut,
          rateKgPerWeek: 0.5,
          kcalTarget: 2450,
          proteinG: 160,
          carbG: 250,
          fatG: 70,
          startDate: daysAgo(21),
        ),
        weight: BodyMetricsCompanion.insert(date: daysAgo(21), weightKg: 82),
      );
      // Half a kilo down each week.
      await db.saveWeight(date: daysAgo(14), kg: 81.5);
      await db.saveWeight(date: daysAgo(7), kg: 81);
      await db.saveWeight(date: daysAgo(1), kg: 80.5);

      final chicken = await db
          .into(db.foods)
          .insertReturning(
            FoodsCompanion.insert(
              name: 'Chicken breast, boneless skinless',
              source: FoodSource.custom,
              kind: FoodKind.ingredient,
              kcal100g: 120,
              protein100g: 22.5,
              carb100g: 0,
              fat100g: 2.6,
            ),
          );
      await db
          .into(db.mealEntries)
          .insert(
            MealEntriesCompanion.insert(
              date: today,
              slot: MealSlot.lunch,
              foodId: Value(chicken.id),
              name: chicken.name,
              grams: 200,
              kcal: 240,
              proteinG: 45,
              carbG: 0,
              fatG: 5.2,
              costRm: const Value(2.79),
            ),
          );

      // Bench press 80 × 8 three weeks ago, 85 × 8 today.
      for (final (date, kg) in [(daysAgo(21), 80.0), (today, 85.0)]) {
        final s = await db
            .into(db.workoutSessions)
            .insertReturning(
              WorkoutSessionsCompanion.insert(
                date: date,
                startedAt: DateTime.parse('${date}T07:00:00'),
                finishedAt: Value(DateTime.parse('${date}T08:00:00')),
              ),
            );
        await db
            .into(db.setLogs)
            .insert(
              SetLogsCompanion.insert(
                sessionId: s.id,
                exerciseId: 'ex:bench_press',
                setNo: 1,
                reps: 8,
                loadKg: kg,
              ),
            );
      }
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
        await tester.pump();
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
    await waitFor(find.text('Progress'));
    await tester.tap(find.text('Progress').last);
    await waitFor(find.text('Week 4'));
    expect(find.text('Cut'), findsOneWidget);
    await settle();

    // Weight: 82 → 80.5 kg in 20 days; the fitted slope is 0.52 kg a week.
    expect(find.text('80.5 kg'), findsOneWidget);
    expect(find.text('On track'), findsOneWidget);
    expect(
      find.text('Down 0.52 kg a week. Your goal is 0.5 kg.'),
      findsOneWidget,
    );

    // Calories and protein so far today.
    expect(find.text('avg 240 kcal'), findsOneWidget);
    expect(find.text('Protein avg 45 g of 160 g'), findsOneWidget);

    // The same chart for protein, then back to calories.
    await tester.tap(find.widgetWithText(ChoiceChip, 'Protein'));
    await settle();
    expect(find.text('Protein This Week'), findsOneWidget);
    expect(find.text('avg 45 g'), findsOneWidget);
    await tester.tap(find.widgetWithText(ChoiceChip, 'Calories'));
    await settle();
    expect(find.text('Calories This Week'), findsOneWidget);

    // Spend: RM 2.79 so far, and chicken at RM 0.62 per 10 g protein.
    await tester.scrollUntilVisible(
      find.text('RM 0.62 per 10 g'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await settle();
    expect(find.text('RM 2.79'), findsOneWidget);
    expect(find.text('Chicken breast'), findsOneWidget);
    expect(find.text('RM 0.62 per 10 g'), findsOneWidget);

    // This week's workout: bench 85 × 8, one set, an hour.
    await tester.scrollUntilVisible(
      find.text('All Workouts'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await settle();
    expect(find.text('Workouts This Week'), findsOneWidget);
    expect(find.text('1 session'), findsOneWidget);
    expect(find.text('1 set · top 85 kg × 8'), findsOneWidget);
    expect(find.text('1 set · 680 kg · 60 min'), findsOneWidget);

    // Every workout, newest first; open the older one to see its sets.
    await tester.tap(find.text('All Workouts'));
    await settle();
    expect(find.text('Workout History'), findsOneWidget);
    // Just the day and split; the sets are one tap away.
    final sessions = find.textContaining('· Workout');
    expect(sessions, findsNWidgets(2));
    expect(find.text('1 set · top 85 kg × 8'), findsNothing);
    await tester.tap(sessions.last);
    await settle();
    expect(find.text('Set 1'), findsOneWidget);
    expect(find.text('80 kg × 8'), findsOneWidget);
    expect(find.text('Bench press'), findsOneWidget);
    await tester.pageBack();
    await settle();
    await tester.pageBack();
    await settle();

    // Bench: 80 × 8 = 101.3 → 85 × 8 = 107.7 kg.
    await tester.scrollUntilVisible(
      find.text('Up 6.3 kg in 3 weeks'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await settle();
    expect(find.text('Bench press · Est. 1RM'), findsOneWidget);
    expect(find.text('107.7 kg'), findsOneWidget);

    // Weigh in today.
    await tester.scrollUntilVisible(
      find.text('Log Weight'),
      -200,
      scrollable: find.byType(Scrollable).first,
    );
    await settle();
    await tester.tap(find.text('Log Weight'));
    await settle();
    await tester.enterText(find.byType(TextField), '80.2');
    await settle();
    await tester.tap(find.text('Save'));
    await waitFor(find.text('80.2 kg'));
    await settle();
    expect(find.text('Change Today\'s Weight'), findsOneWidget);

    final saved = await tester.runAsync(
      () => db.watchWeightsBetween(today, today).first,
    );
    expect(saved!.single.weightKg, 80.2);

    // No weeks after this one.
    await tester.scrollUntilVisible(
      find.byTooltip('Next week'),
      -200,
      scrollable: find.byType(Scrollable).first,
    );
    await settle();
    await tester.tap(find.byTooltip('Next week'));
    await settle();
    expect(find.text('Calories This Week'), findsOneWidget);

    // Step back a week: nothing was logged then; step forward again.
    await tester.tap(find.byTooltip('Previous week'));
    await settle();
    expect(find.text('Calories'), findsWidgets);
    expect(find.text('Food Spend'), findsOneWidget);
    expect(find.text('RM 2.79'), findsNothing);
    expect(find.text('avg 240 kcal'), findsNothing);
    await tester.tap(find.byTooltip('Next week'));
    await settle();
    expect(find.text('Calories This Week'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('RM 2.79'),
      200,
      scrollable: find.byType(Scrollable).first,
    );

    await tester.pumpWidget(const SizedBox());
    await tester.runAsync(db.close);
  });
}
