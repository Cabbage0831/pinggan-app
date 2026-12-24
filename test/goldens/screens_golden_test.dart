@Tags(['golden'])
library;

import 'dart:convert';
import 'dart:io';

import 'package:clock/clock.dart';
import 'package:drift/drift.dart'
    show DatabaseConnection, Value, driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pinggan_app/app/app.dart';
import 'package:pinggan_app/app/providers.dart';
import 'package:pinggan_app/app/rest_alarm.dart';
import 'package:pinggan_app/data/database.dart';
import 'package:pinggan_app/data/food_queries.dart';
import 'package:pinggan_app/data/price_queries.dart';
import 'package:pinggan_app/data/progress_queries.dart';
import 'package:pinggan_app/data/queries.dart';
import 'package:pinggan_app/data/seed/bundled_exercises.dart';
import 'package:pinggan_app/data/session_queries.dart';
import 'package:pinggan_app/data/settings_queries.dart';
import 'package:pinggan_app/data/seed/bundled_foods.dart';
import 'package:pinggan_app/data/workout_queries.dart';
import 'package:pinggan_app/domain/meal_planner.dart';
import 'package:pinggan_app/domain/splits.dart';
import 'package:pinggan_app/theme/tokens.dart';

import '../support/fake_prices.dart';
import '../support/golden_fonts.dart';

/// Screenshots of the main screens, on a Galaxy-sized phone with a month of
/// made-up data, compared with the PNGs in `screens/`. Text renders a
/// little differently on each OS, so they only run on Linux (CI). After a
/// deliberate change to a screen, refresh them with
/// `flutter test --update-goldens test/goldens`.
void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  setUpAll(loadAppFonts);

  // A Saturday, so the week has five days of logs behind it.
  final now = DateTime(2026, 12, 12, 10);

  testWidgets('main screens', skip: !Platform.isLinux, (tester) async {
    await withClock(Clock.fixed(now), () async {
      tester.view.physicalSize = const Size(1080, 2340);
      tester.view.devicePixelRatio = 2.75;
      addTearDown(tester.view.reset);
      // A failed shot mid large-text mustn't leave the next test's text
      // doubled.
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

      final db = AppDatabase(
        DatabaseConnection(
          NativeDatabase.memory(),
          closeStreamsSynchronously: true,
        ),
      );
      await tester.runAsync(() => _seed(db, now));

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

      Future<void> tab(String label) async {
        await tester.tap(
          find.descendant(
            of: find.byType(NavigationBar),
            matching: find.text(label),
          ),
        );
      }

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            databaseProvider.overrideWithValue(db),
            httpClientProvider.overrideWithValue(offlineClient()),
            restAlarmProvider.overrideWithValue(_NoAlarm()),
          ],
          child: const PingganApp(),
        ),
      );
      await settle(40);
      await shot('today');
      await tester.drag(find.byType(Scrollable).first, const Offset(0, -700));
      await shot('today_meals');
      // Double-size text (A5): nothing clips on the Day Receipt or the nav.
      await tester.drag(find.byType(Scrollable).first, const Offset(0, 3000));
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      await shot('today_large_text');
      expect(tester.takeException(), isNull);
      tester.platformDispatcher.clearTextScaleFactorTestValue();

      await tab('Workout');
      await shot('workout');
      // Every day's label and dot on one line, however long its name.
      final top = tester.getTopLeft(find.text('Mon')).dy;
      for (final d in ['Tue', 'Wed', 'Thu', 'Fri', 'Sun']) {
        expect(tester.getTopLeft(find.text(d)).dy, top, reason: d);
      }
      // Missed days are a quiet grey, not the warning colour.
      final muted = PingganColors.light.textMuted;
      for (final e in tester.widgetList<Icon>(find.byIcon(Icons.close))) {
        expect(e.color, muted);
      }
      expect(
        tester
            .getSize(find.widgetWithText(OutlinedButton, 'Train Anyway'))
            .height,
        greaterThanOrEqualTo(48),
      );
      await tab('Log Food');
      await shot('log_food');
      // Best Value: the most protein per ringgit first (item 18, PR 4).
      final best = find.widgetWithText(ChoiceChip, 'Best Value');
      await tester.ensureVisible(best);
      await settle(3);
      await tester.tap(best);
      await shot('log_food_best_value');
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      await shot('log_food_large_text');
      expect(tester.takeException(), isNull);
      tester.platformDispatcher.clearTextScaleFactorTestValue();
      await tester.tap(find.widgetWithText(TextButton, 'Ate Out'));
      await shot('ate_out');
      await tester.tapAt(const Offset(20, 40)); // close the sheet
      await settle(10);
      final all = find.widgetWithText(ChoiceChip, 'All');
      await tester.ensureVisible(all);
      await settle(3);
      await tester.tap(all);
      await tab('Progress');
      await shot('progress');
      // Item 18, PR 7: the rest of Progress, and the week's cards at
      // double-size text (the switcher wraps under its title).
      final progress = find.byType(Scrollable).first;
      await tester.drag(progress, const Offset(0, -700));
      await shot('progress_scrolled');
      await tester.drag(progress, const Offset(0, -700));
      await shot('progress_scrolled2');
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      await settle(5);
      await tester.scrollUntilVisible(
        find.text('This Week'),
        -300,
        scrollable: progress,
      );
      await shot('progress_large_text');
      expect(tester.takeException(), isNull);
      tester.platformDispatcher.clearTextScaleFactorTestValue();
      await tester.drag(progress, const Offset(0, 5000));
      await tab('Settings');
      await shot('settings');

      // Plan My Week, from Today's Plan view.
      await tab('Home');
      await settle(5);
      await tester.drag(find.text('Meals').first, const Offset(0, 3000));
      await settle(5);
      await tester.ensureVisible(find.text('Plan').first);
      await settle(3);
      await tester.tap(find.text('Plan').first);
      await settle(5);
      final plan = find.widgetWithText(OutlinedButton, 'Plan My Week').first;
      await tester.ensureVisible(plan);
      await settle(3);
      await tester.tap(plan);
      await settle(40);
      await shot('plan_setup');
      final choose = find.text('Choose');
      await tester.scrollUntilVisible(
        choose,
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.tap(choose);
      await shot('plan_leave_out');
      await tester.tap(find.text('Done'));
      await settle(10);
      await tester.tap(find.text('Make My Plan'));
      await settle(60);
      await shot('plan_meals');
      // Item 18, PR 8: double-size text grows the day tiles instead of
      // overflowing them, and "+3 kcal Over" wraps instead of being cut.
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      await shot('plan_meals_large_text');
      expect(tester.takeException(), isNull);
      tester.platformDispatcher.clearTextScaleFactorTestValue();
      await tester.tap(find.text('Shopping List').first);
      await shot('plan_shopping');
      final shopping = find.byType(Scrollable).last;
      await tester.drag(shopping, const Offset(0, -1400));
      await shot('plan_shopping_scrolled');
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      await shot('plan_shopping_large_text');
      expect(tester.takeException(), isNull);
      tester.platformDispatcher.clearTextScaleFactorTestValue();
      await tester.drag(shopping, const Offset(0, 5000));
      await settle(5);
      await tester.tap(find.text('Meals'));
      await settle(5);
      // Item 18, PR 10: saving prints the Week Receipt.
      await tester.tap(find.text('Save and Follow'));
      await settle(5);
      await tester.tap(find.text('Save'));
      await shot('plan_saved');
      // Double-size text: the printed receipt still fits.
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      await shot('plan_saved_large_text');
      expect(tester.takeException(), isNull);
      tester.platformDispatcher.clearTextScaleFactorTestValue();

      // A session mid-rest: Train Anyway on the rest day, log a set.
      await tester.pageBack();
      await settle(10);
      await tab('Workout');
      await settle(5);
      await tester.tap(find.text('Train Anyway'));
      await settle(10);
      await tester.tap(find.text('Upper A').last);
      await settle(20);
      await tester.enterText(find.byType(TextField).at(0), '40');
      await tester.enterText(find.byType(TextField).at(1), '8');
      await tester.tap(find.byTooltip('Set 1 done'));
      await shot('session');
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      await settle(3);
      await tester.drag(find.byType(Scrollable).first, const Offset(0, -500));
      await shot('session_large_text');
      expect(tester.takeException(), isNull);
      tester.platformDispatcher.clearTextScaleFactorTestValue();

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.runAsync(db.close);
    });
  });

  // Item 18, PR 9: the key screens in the dark theme, following the phone
  // (Theme: System).
  testWidgets('main screens in dark', skip: !Platform.isLinux, (tester) async {
    await withClock(Clock.fixed(now), () async {
      tester.view.physicalSize = const Size(1080, 2340);
      tester.view.devicePixelRatio = 2.75;
      addTearDown(tester.view.reset);
      tester.platformDispatcher.platformBrightnessTestValue = Brightness.dark;
      addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);

      final db = AppDatabase(
        DatabaseConnection(
          NativeDatabase.memory(),
          closeStreamsSynchronously: true,
        ),
      );
      await tester.runAsync(() => _seed(db, now));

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
          matchesGoldenFile('screens/${name}_dark.png'),
        );
      }

      Future<void> tab(String label) async {
        await tester.tap(
          find.descendant(
            of: find.byType(NavigationBar),
            matching: find.text(label),
          ),
        );
      }

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            databaseProvider.overrideWithValue(db),
            httpClientProvider.overrideWithValue(offlineClient()),
            restAlarmProvider.overrideWithValue(_NoAlarm()),
          ],
          child: const PingganApp(),
        ),
      );
      await settle(40);
      expect(
        Theme.of(tester.element(find.byType(NavigationBar))).brightness,
        Brightness.dark,
      );
      await shot('today');
      await tab('Workout');
      await shot('workout');
      await tab('Log Food');
      await shot('log_food');
      await tab('Progress');
      await shot('progress');
      await tab('Settings');
      await shot('settings');

      await tab('Home');
      await settle(5);
      await tester.drag(find.text('Meals').first, const Offset(0, 3000));
      await settle(5);
      await tester.ensureVisible(find.text('Plan').first);
      await settle(3);
      await tester.tap(find.text('Plan').first);
      await settle(5);
      final plan = find.widgetWithText(OutlinedButton, 'Plan My Week').first;
      await tester.ensureVisible(plan);
      await settle(3);
      await tester.tap(plan);
      await settle(40);
      await tester.tap(find.text('Make My Plan'));
      await settle(60);
      await shot('plan_meals');
      await tester.tap(find.text('Shopping List').first);
      await shot('plan_shopping');
      await tester.tap(find.text('Meals'));
      await settle(5);

      await tester.pageBack();
      await settle(10);
      await tab('Workout');
      await settle(5);
      await tester.tap(find.text('Train Anyway'));
      await settle(10);
      await tester.tap(find.text('Upper A').last);
      await settle(20);
      await tester.enterText(find.byType(TextField).at(0), '40');
      await tester.enterText(find.byType(TextField).at(1), '8');
      await tester.tap(find.byTooltip('Set 1 done'));
      await shot('session');

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.runAsync(db.close);
    });
  });

  testWidgets('plan shopping list from shop prices', skip: !Platform.isLinux, (
    tester,
  ) async {
    await withClock(Clock.fixed(now), () async {
      tester.view.physicalSize = const Size(1080, 2340);
      tester.view.devicePixelRatio = 2.75;
      addTearDown(tester.view.reset);

      final db = AppDatabase(
        DatabaseConnection(
          NativeDatabase.memory(),
          closeStreamsSynchronously: true,
        ),
      );
      await tester.runAsync(() async {
        await _seed(db, now);
        await _shopPrices(db);
      });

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
            restAlarmProvider.overrideWithValue(_NoAlarm()),
          ],
          child: const PingganApp(),
        ),
      );
      await settle(40);
      await tester.drag(find.text('Meals').first, const Offset(0, 3000));
      await settle(5);
      await tester.ensureVisible(find.text('Plan').first);
      await settle(3);
      await tester.tap(find.text('Plan').first);
      await settle(5);
      final plan = find.widgetWithText(OutlinedButton, 'Plan My Week').first;
      await tester.ensureVisible(plan);
      await settle(3);
      await tester.tap(plan);
      await settle(40);
      await tester.tap(find.text('Make My Plan'));
      await settle(60);
      await tester.tap(find.text('Shopping List').first);
      await shot('plan_shopping_shops');
      // Ticked: struck through, and Left to Buy drops.
      await tester.scrollUntilVisible(
        find.text('At the Till'),
        400,
        scrollable: find.byType(Scrollable).last,
      );
      await tester.drag(find.byType(Scrollable).last, const Offset(0, -300));
      await settle(5);
      await tester.tap(find.text('Chicken breast fillet').hitTestable());
      await settle(3);
      await shot('plan_shopping_ticked');
      // Your shop's and the nearby shop's groups, with whole packs and
      // the "Cheaper at" hint.
      await tester.drag(find.byType(Scrollable).last, const Offset(0, 650));
      await shot('plan_shopping_groups');
      // TalkBack reads the hint too (BUG-037).
      expect(find.bySemanticsLabel(RegExp('Cheaper at ')), findsWidgets);

      await tester.pumpWidget(const SizedBox());
      await tester.runAsync(db.close);
    });
  });

  testWidgets('Progress for a new user', skip: !Platform.isLinux, (
    tester,
  ) async {
    await withClock(Clock.fixed(now), () async {
      tester.view.physicalSize = const Size(1080, 2340);
      tester.view.devicePixelRatio = 2.75;
      addTearDown(tester.view.reset);

      final db = AppDatabase(
        DatabaseConnection(
          NativeDatabase.memory(),
          closeStreamsSynchronously: true,
        ),
      );
      await tester.runAsync(
        () => db.saveOnboarding(
          profile: ProfilesCompanion.insert(
            sex: Sex.female,
            birthYear: 2000,
            heightCm: 160,
            activityLevel: ActivityLevel.mostlySitting,
            trainingDaysPerWeek: 3,
            state: 'Selangor',
            district: 'Petaling',
            weeklyBudgetRm: const Value(100),
          ),
          goal: GoalsCompanion.insert(
            type: GoalType.cut,
            rateKgPerWeek: 0.25,
            kcalTarget: 1700,
            proteinG: 110,
            carbG: 180,
            fatG: 55,
            startDate: '2026-11-01',
          ),
          // Before the 4-week window, so the weight card is empty too.
          weight: BodyMetricsCompanion.insert(date: '2026-11-01', weightKg: 60),
        ),
      );

      Future<void> settle([int frames = 30]) async {
        for (var i = 0; i < frames; i++) {
          await tester.runAsync(
            () => Future<void>.delayed(const Duration(milliseconds: 20)),
          );
          await tester.pump(const Duration(milliseconds: 100));
        }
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
      await settle();
      await tester.tap(
        find.descendant(
          of: find.byType(NavigationBar),
          matching: find.text('Progress'),
        ),
      );
      await settle();
      await expectLater(
        find.byType(PingganApp),
        matchesGoldenFile('screens/progress_empty.png'),
      );

      await tester.pumpWidget(const SizedBox());
      await tester.runAsync(db.close);
    });
  });
}

/// A 4-week cut with weigh-ins every other day, a week of logged meals at
/// the user's own prices, and the Upper/Lower split.
Future<void> _seed(AppDatabase db, DateTime now) async {
  String day(int ago) => isoDay(now.subtract(Duration(days: ago)));
  await importBundledFoods(
    db,
    jsonDecode(File('assets/data/starter_foods.json').readAsStringSync())
        as Map<String, dynamic>,
  );
  await importBundledExercises(
    db,
    jsonDecode(File('assets/data/exercises.json').readAsStringSync())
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
      type: GoalType.cut,
      rateKgPerWeek: 0.5,
      kcalTarget: 2100,
      proteinG: 150,
      carbG: 220,
      fatG: 65,
      startDate: day(28),
    ),
    weight: BodyMetricsCompanion.insert(date: day(28), weightKg: 78),
  );
  for (var d = 27; d >= 0; d -= 2) {
    await db.saveWeight(date: day(d), kg: 78 - (28 - d) * 0.06 + (d % 3) * 0.2);
  }
  final foods = await db.select(db.foods).get();
  Food named(String n) =>
      foods.firstWhere((f) => f.name.toLowerCase().contains(n));
  // The logged foods keep the prices the other screens were drawn with;
  // the rest get a rough price per kg for their group, so Log Food's
  // Good Value and Best Value have something to tell apart.
  final logged = {
    for (final n in ['egg', 'oat', 'chicken', 'rice']) named(n),
  };
  for (final f in foods.where(plannable)) {
    await db.setPersonalPrice(
      f.id,
      priceRm: f.name == 'Eggs'
          ? 7.6
          : logged.contains(f)
          ? 12
          : _byName(f.name.toLowerCase()) ??
                switch (f.foodGroup) {
                  FoodGroup.poultryEggs => 11,
                  FoodGroup.redMeat => 35,
                  FoodGroup.fishSeafood => 18,
                  FoodGroup.packagedProtein => 16,
                  FoodGroup.plantProtein => 9,
                  FoodGroup.dairy => 8,
                  FoodGroup.carbs => 5,
                  FoodGroup.vegetables => 6,
                  FoodGroup.fruit => 8,
                  _ => 12,
                },
      unitGrams: 1000,
    );
  }
  for (var d = 6; d >= 0; d--) {
    for (final (food, slot, g) in [
      ('egg', MealSlot.breakfast, 150.0),
      ('oat', MealSlot.breakfast, 60.0),
      ('chicken', MealSlot.lunch, 200.0),
      ('rice', MealSlot.lunch, 250.0),
      if (d > 0) ('chicken', MealSlot.dinner, 180.0),
    ]) {
      await db.logFood(food: named(food), day: day(d), slot: slot, grams: g);
    }
  }
  final split = splitTemplates.firstWhere((t) => t.trainingDays == 4).build();
  await db.saveSplit(split);
  // Monday and Tuesday trained, Thursday and Friday missed.
  for (final (ago, d) in [(5, split.days[0]), (4, split.days[1])]) {
    final at = now.subtract(Duration(days: ago));
    final session = await db
        .into(db.workoutSessions)
        .insertReturning(
          WorkoutSessionsCompanion.insert(
            date: day(ago),
            splitDayId: Value(d.id),
            startedAt: at,
            finishedAt: Value(at.add(const Duration(hours: 1))),
          ),
        );
    for (final e in d.exercises) {
      for (var n = 1; n <= e.sets; n++) {
        await db.logSet(
          sessionId: session.id,
          exerciseId: e.exerciseId,
          setNo: n,
          reps: e.repMax,
          loadKg: 40,
        );
      }
    }
  }
}

/// Rough RM per kg for foods that cost much more than the rest of their
/// group, so the made-up prices don't call cheese a bargain.
double? _byName(String name) => switch (name) {
  _ when name.contains('parmesan') => 120,
  _ when name.contains('cheese') => 60,
  _ when name.contains('powder') => 35,
  _ when name.contains('dried') => 35,
  _ when name.contains('beancurd skin') => 30,
  _ when name.contains('nut') || name.contains('almond') => 40,
  _ when name.contains('whey') || name.contains('protein') => 90,
  _ => null,
};

/// The rest timer's notification, which can't run in a test.
class _NoAlarm implements RestAlarm {
  @override
  Future<bool> ensurePermission() async => true;

  @override
  Future<void> schedule(DateTime at, {required String body}) async {}

  @override
  Future<void> cancel() async {}
}

/// Shop prices for the planner's shopping list golden: eggs at the
/// favourite shop (and cheaper at a nearby one), chicken at the nearby
/// shop 2.1 km away, mung beans from the district median, the rest at your
/// own prices.
Future<void> _shopPrices(AppDatabase db) async {
  const shop = 330, nearby = 21279;
  for (final (code, name) in [
    (shop, 'TESCO SEKSYEN 13'),
    (nearby, 'PASAR MINI ASIQ SEK 9 SHAH ALAM'),
  ]) {
    await db
        .into(db.pcPremises)
        .insert(
          PcPremisesCompanion.insert(
            premiseCode: Value(code),
            premise: name,
            district: 'Petaling',
            state: 'Selangor',
          ),
        );
  }
  await db.saveFavouriteShop(shop);
  final foods = await db.select(db.foods).get();
  for (final name in [
    'Eggs',
    'Chicken breast fillet (boneless, skinless)',
    'Mung beans',
  ]) {
    await db.removePersonalPrice(foods.firstWhere((f) => f.name == name).id);
  }
  for (final (item, level, area, rm) in [
    (1110, SnapshotLevel.premise, '$shop', 9.90),
    (1110, SnapshotLevel.premise, '$nearby', 7.90),
    (1551, SnapshotLevel.premise, '$nearby', 9.80),
    (152, SnapshotLevel.district, 'Petaling', 8.50),
  ]) {
    await db
        .into(db.priceSnapshots)
        .insert(
          PriceSnapshotsCompanion.insert(
            itemCode: item,
            level: level,
            areaKey: area,
            medianRm: rm,
            minRm: rm,
            maxRm: rm,
            nObs: 3,
            asOfDate: '2026-12-10',
          ),
        );
  }
}
