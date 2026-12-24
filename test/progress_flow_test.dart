import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart'
    show DatabaseConnection, Value, driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pinggan_app/app/app.dart';
import 'package:pinggan_app/app/providers.dart';
import 'package:pinggan_app/data/database.dart';
import 'package:pinggan_app/data/progress_queries.dart';
import 'package:pinggan_app/data/queries.dart';
import 'package:pinggan_app/data/seed/bundled_exercises.dart';
import 'package:pinggan_app/domain/progress.dart';
import 'package:pinggan_app/features/common/widgets.dart';
import 'package:pinggan_app/features/progress/progress_screen.dart';
import 'package:pinggan_app/features/progress/weight_chart.dart';
import 'package:pinggan_app/features/shell/home_shell.dart';
import 'package:pinggan_app/theme/tokens.dart';

import 'support/fake_prices.dart';

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  testWidgets('Progress: weight trend, weigh in, calories, spend, 1RM', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.75;
    addTearDown(tester.view.reset);
    final semantics = tester.ensureSemantics();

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
    await waitFor(find.text('Progress'));
    await tester.tap(find.text('Progress').last);
    await waitFor(find.text('Week 4'));
    expect(find.text('Cut'), findsOneWidget);
    await settle();

    // Weight: 82 → 80.5 kg in 20 days; the fitted slope is 0.52 kg a week.
    expect(find.text('Over Time'), findsOneWidget);
    expect(find.text('80.5 kg'), findsOneWidget);
    expect(find.text('On Track'), findsOneWidget);
    expect(
      find.text('Down 0.52 kg a week. Your goal is 0.5 kg.'),
      findsOneWidget,
    );
    // Dots, the fitted trend and the planned pace, with a key.
    for (final key in ['Weigh-In', 'Trend', 'Plan']) {
      expect(find.text(key), findsOneWidget);
    }

    // Tapping the last weigh-in shows its tooltip and its marker; tapping
    // it again hides them. The chart paints tooltips, so read them off it.
    LineChartData weightChart() =>
        tester.widget<LineChart>(find.byType(LineChart).first).data;
    void tapDot(int index) {
      final data = weightChart();
      final dotsIndex = data.lineBarsData.length - 1;
      final dots = data.lineBarsData[dotsIndex];
      data.lineTouchData.touchCallback!(
        FlTapUpEvent(TapUpDetails(kind: PointerDeviceKind.touch)),
        LineTouchResponse(
          touchLocation: Offset.zero,
          touchChartCoordinate: Offset.zero,
          lineBarSpots: [
            TouchLineBarSpot(dots, dotsIndex, dots.spots[index], 0),
          ],
        ),
      );
    }

    final lastDot = weightChart().lineBarsData.last.spots.length - 1;
    tapDot(lastDot);
    await tester.pump();
    final tipped = weightChart();
    final shownBar = tipped.lineBarsData.last;
    expect(shownBar.showingIndicators, [lastDot]);
    final tip = tipped.showingTooltipIndicators.single.showingSpots;
    final items = tipped.lineTouchData.touchTooltipData.getTooltipItems(tip);
    expect(items.single?.text, endsWith('80.5 kg'));
    expect(tipped.lineTouchData.getTouchedSpotIndicator(shownBar, [lastDot]), [
      isNotNull,
    ]);
    tapDot(lastDot);
    await tester.pump();
    expect(weightChart().showingTooltipIndicators, isEmpty);

    // Protein per ringgit over 4 weeks: 45 g of chicken for RM 2.79.
    await tester.scrollUntilVisible(
      find.text('16.1 g per RM'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await settle();
    expect(find.text('Protein per Ringgit'), findsOneWidget);
    expect(find.text('Chicken breast'), findsOneWidget);
    expect(
      // The card reads as one block, so match this line within it.
      find.bySemanticsLabel(
        RegExp('1st, Chicken breast, 16.1 grams of protein per ringgit'),
      ),
      findsWidgets,
    );

    // Bench: 80 × 8 = 101.3 → 85 × 8 = 107.7 kg. One lift, so its name
    // is plain text, and it's out of the card's title.
    await tester.scrollUntilVisible(
      find.text('Up 6.3 kg in 3 weeks'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await settle();
    expect(find.widgetWithText(CardTitle, 'Strength'), findsOneWidget);
    final strength = find.ancestor(
      of: find.text('107.7 kg'),
      matching: find.byType(SectionCard),
    );
    expect(
      find.descendant(of: strength, matching: find.text('Bench press')),
      findsOneWidget,
    );
    expect(find.text('107.7 kg'), findsOneWidget);
    expect(find.byType(PopupMenuButton<String>), findsNothing);

    // The week's cards, under the switcher. Calories and protein so far
    // today.
    await tester.scrollUntilVisible(
      find.text('Avg 240 kcal'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await settle();
    expect(find.text('This Week'), findsOneWidget);
    expect(find.text('Protein avg 45 g of 160 g'), findsOneWidget);

    // The same chart for protein, then back to calories. The chosen chip
    // has a tick, not only a fill.
    expect(
      tester
          .widget<ChoiceChip>(find.widgetWithText(ChoiceChip, 'Calories'))
          .showCheckmark,
      isTrue,
    );
    await tester.tap(find.widgetWithText(ChoiceChip, 'Protein'));
    await settle();
    expect(find.widgetWithText(CardTitle, 'Protein'), findsOneWidget);
    expect(find.text('Avg 45 g'), findsOneWidget);
    await tester.tap(find.widgetWithText(ChoiceChip, 'Calories'));
    await settle();
    expect(find.widgetWithText(CardTitle, 'Calories'), findsOneWidget);

    // Spend: RM 2.79 so far, in the tab's colour, under budget.
    await tester.scrollUntilVisible(
      find.text('RM 2.79'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await settle();
    expect(find.text('Budget RM 150.00'), findsOneWidget);
    expect(find.textContaining(' Over'), findsNothing);
    final bar = tester.widget<FillBar>(find.byType(FillBar));
    expect(bar.striped, isFalse);

    // This week's workout: bench 85 × 8, one set, an hour.
    await tester.scrollUntilVisible(
      find.text('All Workouts'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await settle();
    expect(find.widgetWithText(CardTitle, 'Workouts'), findsOneWidget);
    expect(find.text('1 session'), findsOneWidget);
    expect(find.text('1 set · top 85 kg × 8'), findsOneWidget);
    expect(find.text('1 set · 680 kg · 60 min'), findsOneWidget);
    expect(
      tester.getSize(find.widgetWithText(TextButton, 'Sets per Muscle')).height,
      greaterThanOrEqualTo(48),
    );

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
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await settle();
    await tester.tap(find.byTooltip('Next week'));
    await settle();
    expect(find.text('This Week'), findsOneWidget);

    // Step back a week: nothing was logged then; step forward again. The
    // weight and strength cards don't move with the week.
    await tester.tap(find.byTooltip('Previous week'));
    await settle();
    expect(find.text('Last Week'), findsOneWidget);

    // BUG-032: "N Weeks Ago" with a range across months used to push the
    // arrows onto a second line, moving the cards below. The arrows and the
    // card under them stay put for every week. The view is made wide enough that "Last Week" and its dates fit on one row with the
    // arrows in the test font, but "N Weeks Ago" with a range across months
    // doesn't: the case that used to wrap. (The test font is wider than the
    // app's, so a real phone width wouldn't show the difference.)
    tester.view.physicalSize = const Size(1320, 2400);
    await settle();
    Offset arrows() => tester.getTopLeft(find.byTooltip('Previous week'));
    Offset card() =>
        tester.getTopLeft(find.widgetWithText(CardTitle, 'Calories'));
    final (arrowsAt, cardAt) = (arrows(), card());
    for (var i = 0; i < 5; i++) {
      await tester.tap(find.byTooltip('Previous week'));
      await settle();
      expect(arrows(), arrowsAt);
      expect(card(), cardAt);
    }
    expect(find.text('6 Weeks Ago'), findsOneWidget);
    for (var i = 0; i < 5; i++) {
      await tester.tap(find.byTooltip('Next week'));
      await settle();
    }
    expect(find.text('Last Week'), findsOneWidget);
    tester.view.physicalSize = const Size(1080, 2400);
    await settle();
    expect(find.widgetWithText(CardTitle, 'Calories'), findsOneWidget);
    expect(find.widgetWithText(CardTitle, 'Food Spend'), findsOneWidget);
    expect(find.text('RM 2.79'), findsNothing);
    expect(find.text('Avg 240 kcal'), findsNothing);
    await tester.scrollUntilVisible(
      find.text('No workouts that week.'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Start a Workout'), findsNothing);
    await tester.scrollUntilVisible(
      find.text('80.2 kg'),
      -200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('16.1 g per RM'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.byTooltip('Next week'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.byTooltip('Next week'));
    await settle();
    expect(find.text('This Week'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('RM 2.79'),
      200,
      scrollable: find.byType(Scrollable).first,
    );

    await tester.pumpWidget(const SizedBox());
    await tester.runAsync(db.close);
    semantics.dispose();
  });

  testWidgets('Progress for a new user: empty states, and over budget', (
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

    await tester.runAsync(() async {
      await db.saveOnboarding(
        profile: ProfilesCompanion.insert(
          sex: Sex.female,
          birthYear: 2000,
          heightCm: 160,
          activityLevel: ActivityLevel.mostlySitting,
          trainingDaysPerWeek: 3,
          state: 'Selangor',
          district: 'Petaling',
          weeklyBudgetRm: const Value(2),
        ),
        goal: GoalsCompanion.insert(
          type: GoalType.cut,
          rateKgPerWeek: 0.25,
          kcalTarget: 1700,
          proteinG: 110,
          carbG: 180,
          fatG: 55,
          startDate: daysAgo(40),
        ),
        // Before the 4-week window: no weigh-ins to chart.
        weight: BodyMetricsCompanion.insert(date: daysAgo(40), weightKg: 60),
      );
      // RM 2.79 against a RM 2 budget. Mostly carbs, so it isn't on the
      // protein list (10% of its calories from protein).
      final nasi = await db
          .into(db.foods)
          .insertReturning(
            FoodsCompanion.insert(
              name: 'Nasi lemak',
              source: FoodSource.custom,
              kind: FoodKind.dish,
              kcal100g: 200,
              protein100g: 5,
              carb100g: 27,
              fat100g: 8,
            ),
          );
      await db
          .into(db.mealEntries)
          .insert(
            MealEntriesCompanion.insert(
              date: daysAgo(0),
              slot: MealSlot.lunch,
              foodId: Value(nasi.id),
              name: 'Nasi lemak',
              grams: 300,
              kcal: 600,
              proteinG: 15,
              carbG: 80,
              fatG: 25,
              costRm: const Value(2.79),
            ),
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
    await waitFor(find.text('Progress'));
    await tester.tap(find.text('Progress').last);
    await waitFor(find.text('Weigh in to see your trend.'));
    await settle();
    final container = ProviderScope.containerOf(
      tester.element(find.byType(PingganApp)),
    );

    // Weight: an empty state whose button weighs in.
    expect(find.text('Weigh-In'), findsNothing);
    await tester.tap(find.widgetWithText(OutlinedButton, 'Log Weight'));
    await settle();
    expect(find.text('Today\'s Weight'), findsOneWidget);
    await tester.tap(find.text('Cancel'));
    await settle();

    // Nothing that counts as a protein source: point to Log Food.
    await tester.scrollUntilVisible(
      find.textContaining('the most protein for your money'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await settle();
    expect(find.text('Nasi lemak'), findsNothing);
    await tester.tap(find.widgetWithText(OutlinedButton, 'Log Food'));
    await settle();
    expect(container.read(homeTabProvider), HomeShell.logFoodTab);
    container.read(homeTabProvider.notifier).show(HomeShell.progressTab);
    await settle();

    // No lifts yet: Start a Workout opens the Workout tab.
    await tester.scrollUntilVisible(
      find.textContaining('see your strength trend'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await settle();
    // The Strength card's button; the Workouts card further down has one.
    await tester.tap(
      find.widgetWithText(OutlinedButton, 'Start a Workout').first,
    );
    await settle();
    expect(container.read(homeTabProvider), HomeShell.workoutTab);
    container.read(homeTabProvider.notifier).show(HomeShell.progressTab);
    await settle();

    // Over budget: orange with stripes, and by how much, never red.
    await tester.scrollUntilVisible(
      find.text('RM 0.79 Over'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await settle();
    final bar = tester.widget<FillBar>(find.byType(FillBar));
    final colors = tester.element(find.byType(FillBar)).colors;
    expect(bar.striped, isTrue);
    expect(bar.color, colors.warning);
    expect(bar.color, isNot(colors.danger));

    await tester.scrollUntilVisible(
      find.text('No workouts finished this week yet.'),
      200,
      scrollable: find.byType(Scrollable).first,
    );

    await tester.pumpWidget(const SizedBox());
    await tester.runAsync(db.close);
  });

  testWidgets('A few days of weigh-ins: dots only, and when they are from', (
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

    // Six weigh-ins over five days, the last 10 days ago: too short a
    // span for a trend (as on Law's phone, 19 Dec).
    await tester.runAsync(() async {
      await db.saveOnboarding(
        profile: ProfilesCompanion.insert(
          sex: Sex.male,
          birthYear: 2000,
          heightCm: 170,
          activityLevel: ActivityLevel.mostlySitting,
          trainingDaysPerWeek: 3,
          state: 'Selangor',
          district: 'Petaling',
        ),
        goal: GoalsCompanion.insert(
          type: GoalType.cut,
          rateKgPerWeek: 0.5,
          kcalTarget: 2000,
          proteinG: 140,
          carbG: 200,
          fatG: 60,
          startDate: daysAgo(15),
        ),
        weight: BodyMetricsCompanion.insert(date: daysAgo(15), weightKg: 72.3),
      );
      for (var d = 14; d >= 10; d--) {
        await db.saveWeight(date: daysAgo(d), kg: 72.3 - (15 - d) * 0.5);
      }
    });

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
    await waitFor(find.text('Progress'));
    await tester.tap(find.text('Progress').last);
    await waitFor(find.text('69.8 kg'));
    await tester.pump(const Duration(seconds: 1));

    final lastDay = DateTime(now.year, now.month, now.day - 10);
    expect(
      find.text('Last weighed ${DateFormat('d MMM').format(lastDay)}'),
      findsOneWidget,
    );
    expect(
      find.text('Weigh in over a week or more to see your trend.'),
      findsOneWidget,
    );
    // No trend, so no plan stub to compare with, and no key for either.
    expect(find.text('Plan'), findsNothing);
    expect(find.text('Weigh-In'), findsNothing);

    await tester.pumpWidget(const SizedBox());
    await tester.runAsync(db.close);
  });

  test('tooltips name the day and the amount', () {
    expect(weighInTip((date: '2026-12-12', kg: 76.6)), '12 Dec · 76.6 kg');
    const friday = (
      date: '2026-12-18',
      kcal: 1950.4,
      proteinG: 130.0,
      carbG: 200.0,
      fatG: 60.0,
      logged: true,
    );
    expect(intakeTip(friday, Nutrient.kcal), 'Fri · 1,950 kcal');
    expect(intakeTip(friday, Nutrient.protein), 'Fri · 130 g');
  });
}
