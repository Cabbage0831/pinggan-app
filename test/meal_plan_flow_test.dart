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
import 'package:pinggan_app/data/food_queries.dart';
import 'package:pinggan_app/data/plan_queries.dart';
import 'package:pinggan_app/data/price_queries.dart';
import 'package:pinggan_app/data/queries.dart';
import 'package:pinggan_app/data/seed/bundled_foods.dart';
import 'package:pinggan_app/domain/meal_planner.dart';

import 'support/fake_prices.dart';
import 'support/haptics.dart';

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  testWidgets('Plan My Week: make, save and follow, then log from Today', (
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
      await importBundledFoods(
        db,
        jsonDecode(File('assets/data/starter_foods.json').readAsStringSync())
            as Map<String, dynamic>,
      );
      await db.saveOnboarding(
        profile: ProfilesCompanion.insert(
          sex: Sex.male,
          birthYear: 2000,
          heightCm: 175,
          activityLevel: ActivityLevel.mostlySitting,
          trainingDaysPerWeek: 4,
          state: 'Selangor',
          district: 'Petaling',
          weeklyBudgetRm: const Value(150),
        ),
        goal: GoalsCompanion.insert(
          type: GoalType.maintain,
          rateKgPerWeek: 0,
          kcalTarget: 2400,
          proteinG: 140,
          carbG: 290,
          fatG: 72,
          startDate: today,
        ),
        weight: BodyMetricsCompanion.insert(date: today, weightKg: 70),
      );
      for (final f in (await db.select(db.foods).get()).where(plannable)) {
        await db.setPersonalPrice(
          f.id,
          priceRm: f.name == 'Eggs' ? 7.6 : 10,
          unitGrams: 1000,
        );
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

    Future<void> settle() async {
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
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
    await waitFor(find.text('Breakfast'));

    // The Logged/Plan toggle sits right above the card it switches (under
    // Food Spend), at the right edge inside the 16 dp page margin.
    final screenWidth =
        tester.view.physicalSize.width / tester.view.devicePixelRatio;
    expect(
      tester.getTopRight(find.byType(SegmentedButton<bool>)).dx,
      closeTo(screenWidth - 16, 1),
    );
    expect(
      tester.getTopLeft(find.byType(SegmentedButton<bool>)).dy,
      greaterThan(tester.getBottomLeft(find.text('This Week')).dy),
    );

    // Not following a plan yet: the Plan view says so.
    await tester.tap(find.text('Plan'));
    await settle();
    expect(find.textContaining('not following a meal plan'), findsOneWidget);

    // No plans yet: straight to the setup.
    final planButton = find.widgetWithText(OutlinedButton, 'Plan My Week');
    await tester.ensureVisible(planButton);
    await settle();
    await tester.tap(planButton);
    await waitFor(find.text('Make My Plan'));
    await settle();
    for (var i = 0; i < 40; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 50)),
      );
      // Fake time moves with real time, so slides (e.g. to a tab) finish.
      await tester.pump(const Duration(milliseconds: 50));
    }
    // The foods are priced once the price book loads.
    expect(
      tester
          .widget<FilledButton>(
            find.widgetWithText(FilledButton, 'Make My Plan'),
          )
          .onPressed,
      isNotNull,
    );

    // Leave Out: the sheet opens, a food can be ticked, and Done saves it.
    final choose = find.text('Choose');
    await tester.scrollUntilVisible(
      choose,
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await settle();
    await tester.tap(choose);
    await waitFor(find.text('Done'));
    await settle();
    expect(tester.takeException(), isNull);
    // The search narrows the list (Malay names too), and clearing it
    // brings every food back.
    final sheetSearch = find.widgetWithText(TextField, 'Search Foods');
    await tester.enterText(sheetSearch, 'telur');
    await settle();
    final eggTitles = [
      for (final t in tester.widgetList<CheckboxListTile>(
        find.byType(CheckboxListTile),
      ))
        (t.title! as Text).data!,
    ];
    expect(eggTitles, contains('Eggs'));
    // Fewer foods than the whole list (eggs, egg noodles…).
    expect(eggTitles.length, lessThan(20));
    await tester.tap(find.byTooltip('Clear Search'));
    await settle();
    expect(find.byType(CheckboxListTile), findsWidgets);
    final firstFood = find.byType(CheckboxListTile).first;
    final foodName =
        ((tester.widget<CheckboxListTile>(firstFood).title! as Text).data!)
            .split(',')
            .first;
    await tester.tap(firstFood);
    await tester.pump();
    await tester.tap(find.text('Done'));
    await waitFor(find.widgetWithText(InputChip, foodName));
    await settle();

    await tester.tap(find.text('Make My Plan'));
    await waitFor(find.text('Week Receipt'));
    await settle();
    // The Week Receipt: the 7 days against the RM 150 budget.
    expect(find.text('7 Days'), findsOneWidget);
    expect(find.text('Protein per RM'), findsOneWidget);
    expect(find.text('Under Budget'), findsOneWidget);
    expect(find.text('Over Budget'), findsNothing);
    // The day tiles are all the same width, however long the day's name.
    Size tile(String day) => tester.getSize(
      find.ancestor(of: find.text(day), matching: find.byType(InkWell)).first,
    );
    expect(tile('Fri'), tile('Wed'));
    expect(tile('Fri').height, greaterThanOrEqualTo(48));
    // Under double-size text the tiles grow instead of overflowing.
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await settle();
    expect(tester.takeException(), isNull);
    tester.platformDispatcher.clearTextScaleFactorTestValue();
    await settle();
    // Each food is a button that opens its swaps.
    expect(find.bySemanticsLabel(RegExp(r'^Swap .+, RM')), findsWidgets);

    // The shopping list: a till roll to tick off, with totals.
    await tester.tap(find.text('Shopping List').first);
    await settle();
    expect(find.text('Your Prices'), findsOneWidget);
    final boxes = find.byType(Checkbox);
    expect(boxes, findsWidgets);
    await tester.tap(boxes.first);
    await settle();
    expect(tester.widget<Checkbox>(boxes.first).value, isTrue);
    expect(find.textContaining('1 of '), findsOneWidget);
    final list = find.byType(Scrollable).last;
    await tester.scrollUntilVisible(
      find.text('Left to Buy'),
      300,
      scrollable: list,
    );
    expect(find.text('At the Till'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Best Protein per Ringgit'),
      300,
      scrollable: list,
    );
    await tester.drag(list, const Offset(0, 5000));
    await settle();
    await tester.tap(find.text('Meals'));
    await settle();

    await tester.tap(find.text('Save and Follow'));
    await settle();
    expect(find.text('SAVED'), findsNothing);
    final buzzes = recordHaptics(tester);
    await tester.tap(find.text('Save'));
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 200)),
    );
    await settle();
    final followed = await tester.runAsync(() => db.watchFollowedPlan().first);
    expect(followed, isNotNull);
    // The Week Receipt prints with a stamp, and the buzz comes once, with
    // the stamp (the print starts on the frame after the save).
    await settle();
    expect(find.text('SAVED'), findsOneWidget);
    expect(buzzes, ['HapticFeedbackType.mediumImpact']);
    // The draft's tick was saved with it.
    expect(
      await tester.runAsync(() => db.watchPlanTicks(followed!.id).first),
      hasLength(1),
    );

    // Back on Today, the Plan view shows today's planned meals.
    await tester.tap(find.byTooltip('Back'));
    await settle();
    await waitFor(find.text('Log This'));
    final before = await tester.runAsync(
      () => db.watchEntriesForDay(today).first,
    );
    expect(before, isEmpty);
    await tester.ensureVisible(find.text('Log This').first);
    // Clear of the bottom navigation bar.
    await tester.drag(find.byType(Scrollable).first, const Offset(0, -200));
    await settle();
    await tester.tap(find.text('Log This').first);
    // The meal now reads as logged.
    await waitFor(find.textContaining('· logged'));
    final after = await tester.runAsync(
      () => db.watchEntriesForDay(today).first,
    );
    expect(after, isNotEmpty);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.runAsync(db.close);
  });
}
