import 'dart:convert';
import 'dart:io';

import 'package:clock/clock.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pinggan_app/data/backup.dart';
import 'package:pinggan_app/data/database.dart';
import 'package:pinggan_app/data/food_queries.dart';
import 'package:pinggan_app/data/meal_scan_queries.dart';
import 'package:pinggan_app/data/plan_queries.dart';
import 'package:pinggan_app/data/price_queries.dart';
import 'package:pinggan_app/data/queries.dart';
import 'package:pinggan_app/data/settings_queries.dart';
import 'package:pinggan_app/data/seed/bundled_foods.dart';
import 'package:pinggan_app/domain/meal_planner.dart';
import 'package:pinggan_app/domain/nutrition.dart';
import 'package:pinggan_app/domain/targets.dart';

const _targets = DayTargets(kcal: 2400, proteinG: 140, carbG: 290, fatG: 72);

void main() {
  late AppDatabase db;

  setUp(() async {
    db = AppDatabase(NativeDatabase.memory());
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
      ),
      goal: GoalsCompanion.insert(
        type: GoalType.maintain,
        rateKgPerWeek: 0,
        kcalTarget: 2400,
        proteinG: 140,
        carbG: 290,
        fatG: 72,
        startDate: '2026-12-01',
      ),
      weight: BodyMetricsCompanion.insert(date: '2026-12-01', weightKg: 70),
    );
    // Own prices for every plannable bundled food, so the planner has a
    // full choice offline: RM 10 a kg, eggs and rice cheaper.
    final all = await db.select(db.foods).get();
    for (final f in all.where(plannable)) {
      await db.setPersonalPrice(
        f.id,
        priceRm: switch (f.name) {
          'Eggs' => 7.6,
          'Rice, white' => 3.2,
          _ => 10,
        },
        unitGrams: 1000,
      );
    }
  });
  tearDown(() => db.close());

  Future<WeekPlan> makeWeek() async {
    final foods = await db.planFoods(await db.loadPriceBook());
    return planWeek([
      for (var w = 1; w <= 7; w++)
        DayRequest(
          weekday: w,
          targets: _targets,
          cooking: {MealSlot.breakfast, MealSlot.dinner},
          eatingOut: {MealSlot.lunch: EatingOut.placeholder},
        ),
    ], foods);
  }

  test('plan foods: priced, plannable, with servings', () async {
    final foods = await db.planFoods(await db.loadPriceBook());
    expect(foods, isNotEmpty);
    expect(foods.every((f) => plannable(f.food)), isTrue);
    final eggs = foods.firstWhere((f) => f.food.name == 'Eggs');
    expect(eggs.serving?.grams, 50);
  });

  test('save, follow one at a time, rename, delete', () async {
    final week = await makeWeek();
    final a = await db.savePlan('Week A', week, follow: true);
    final b = await db.savePlan('Week B', week, follow: true);
    expect((await db.watchFollowedPlan().first)!.id, b);
    await db.followPlan(a);
    expect((await db.watchFollowedPlan().first)!.id, a);
    await db.renamePlan(a, 'Cheap week');
    final plans = await db.watchPlans().first;
    expect(plans.map((p) => p.name), containsAll(['Cheap week', 'Week B']));
    await db.deletePlan(a);
    expect(await db.watchFollowedPlan().first, isNull);
    expect((await db.watchPlans().first).single.id, b);
  });

  test('a saved plan reads back the same meals', () async {
    final week = await makeWeek();
    final id = await db.savePlan('Week', week);
    final rows = await db.watchPlanItems(id).first;
    final foods = await db.planFoods(await db.loadPriceBook());
    final back = planFromRows(rows, {
      for (final f in foods) f.id: f,
    }, (_) => _targets);
    for (var d = 0; d < 7; d++) {
      expect(back.days[d].total.kcal, closeTo(week.days[d].total.kcal, 0.01));
      expect(back.days[d].meals.keys, week.days[d].meals.keys);
      expect(back.days[d].meals[MealSlot.lunch]!.single.isEatingOut, isTrue);
    }
    expect(back.groceriesRm, closeTo(week.groceriesRm, 0.01));
    expect(back.eatingOutRm, 70);

    // A swap is saved over the old meals.
    final day = back.days.first;
    final from = day.items.firstWhere((i) => i.food != null).food!;
    final to = swapChoices(from, foods).first;
    final swapped = swapFood(day, from, to, foods);
    await db.replacePlanItems(id, WeekPlan([swapped, ...back.days.skip(1)]));
    final again = planFromRows(await db.watchPlanItems(id).first, {
      for (final f in foods) f.id: f,
    }, (_) => _targets);
    expect(again.days.first.items.any((i) => i.food?.id == from.id), isFalse);
  });

  test('logging a planned meal adds its foods, priced', () async {
    final week = await makeWeek();
    final breakfast = week.days.first.meals[MealSlot.breakfast]!;
    final n = await db.logPlannedMeal(
      '2026-12-14',
      MealSlot.breakfast,
      breakfast,
      await db.loadPriceBook(),
    );
    expect(n, breakfast.length);
    final logged = await db.watchEntriesForDay('2026-12-14').first;
    expect(logged, hasLength(breakfast.length));
    expect(logged.every((e) => e.costRm != null), isTrue);
    expect(
      totalOf(logged).kcal,
      closeTo(breakfast.fold(0.0, (a, i) => a + i.macros.kcal), 0.5),
    );
  });

  test(
    'eating out: placeholder until 3 Ate Out meals, then their average',
    () async {
      final today = DateTime(2026, 12, 14);
      expect(
        await db.eatingOutAverage(today: today),
        same(EatingOut.placeholder),
      );
      for (final (i, day) in [
        '2026-12-10',
        '2026-12-11',
        '2026-12-12',
      ].indexed) {
        final dish = await db.addDish(
          name: 'Dish $i',
          plate: Macros(kcal: 600 + i * 100, proteinG: 30, carbG: 70, fatG: 20),
        );
        await db.logDishEatenOut(
          dish: dish,
          day: day,
          slot: MealSlot.lunch,
          grams: dishPlateGrams,
          priceRm: 9 + i.toDouble(),
        );
      }
      final avg = await db.eatingOutAverage(today: today);
      expect(avg.kcal, 700);
      expect(avg.proteinG, 30);
      expect(avg.priceRm, 10);
    },
  );

  test('only priced meals count as eaten out', () async {
    final today = DateTime(2026, 12, 19);
    for (final (i, day) in ['2026-12-16', '2026-12-17', '2026-12-18'].indexed) {
      await db.logScannedMeal(
        day: day,
        slot: MealSlot.lunch,
        name: 'Dish $i',
        plate: Macros(kcal: 600 + i * 100, proteinG: 30, carbG: 70, fatG: 20),
      );
    }

    for (final (i, day) in ['2026-12-10', '2026-12-11', '2026-12-12'].indexed) {
      final dish = await db.addDish(
        name: 'Dish $i',
        plate: Macros(kcal: 600 + i * 100, proteinG: 30, carbG: 70, fatG: 20),
      );
      await db.logDishEatenOut(
        dish: dish,
        day: day,
        slot: MealSlot.lunch,
        grams: dishPlateGrams,
        priceRm: 9 + i.toDouble(),
      );
    }

    final avg = await db.eatingOutAverage(today: today);
    expect(avg.kcal, 700);
    expect(avg.proteinG, 30);
    expect(avg.priceRm, 10);
  });

  test('leave-out foods are a setting kept in backups', () async {
    await db.setPlanLeaveOut({'usda:171287'});
    expect(await db.readPlanLeaveOut(), {'usda:171287'});
    final id = await db.savePlan('Week', await makeWeek(), follow: true);
    final json = await db.exportBackup();

    final other = AppDatabase(NativeDatabase.memory());
    addTearDown(other.close);
    await other.restoreBackup(json);
    expect(await other.readPlanLeaveOut(), {'usda:171287'});
    expect((await other.watchFollowedPlan().first)!.id, id);
    expect(await other.watchPlanItems(id).first, isNotEmpty);
  });

  group('shopping-list ticks', () {
    // A Saturday, then the Monday after.
    final saturday = DateTime(2026, 12, 12, 10);
    final monday = DateTime(2026, 12, 14, 8);

    test('kept per plan for the week, then cleared', () async {
      final id = await db.savePlan('Week', await makeWeek());
      final other = await db.savePlan('Other', await makeWeek());
      await withClock(Clock.fixed(saturday), () async {
        await db.setPlanTicks(id, {'a', 'b'});
        expect(await db.watchPlanTicks(id).first, {'a', 'b'});
        expect(await db.watchPlanTicks(other).first, isEmpty);
      });
      // A new week, a new shop: last week's ticks are gone.
      await withClock(Clock.fixed(monday), () async {
        expect(await db.watchPlanTicks(id).first, isEmpty);
      });
    });

    test('a tick on Monday doesn\'t carry last week\'s over', () async {
      final id = await db.savePlan('Week', await makeWeek());
      await withClock(Clock.fixed(saturday), () async {
        await db.togglePlanTick(id, 'eggs');
        await db.togglePlanTick(id, 'rice');
        await db.togglePlanTick(id, 'rice');
        expect(await db.watchPlanTicks(id).first, {'eggs'});
      });
      await withClock(Clock.fixed(monday), () async {
        await db.togglePlanTick(id, 'chicken');
        expect(await db.watchPlanTicks(id).first, {'chicken'});
      });
    });

    test('cleared by none, and with the plan', () async {
      final id = await db.savePlan('Week', await makeWeek());
      await db.setPlanTicks(id, {'a'});
      await db.setPlanTicks(id, const {});
      expect(await db.readMeta('$planTicksKeyPrefix$id'), isNull);
      await db.setPlanTicks(id, {'a'});
      await db.deletePlan(id);
      expect(await db.readMeta('$planTicksKeyPrefix$id'), isNull);
    });

    test('not in backups: they belong to this phone\'s shop trip', () async {
      final id = await db.savePlan('Week', await makeWeek());
      await db.setPlanTicks(id, {'a'});
      final json = await db.exportBackup();
      final other = AppDatabase(NativeDatabase.memory());
      addTearDown(other.close);
      await other.restoreBackup(json);
      expect(await other.watchPlanTicks(id).first, isEmpty);
    });
  });
}
