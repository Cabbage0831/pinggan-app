import 'dart:io';

import 'package:drift/drift.dart' show Value, driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pinggan_app/data/adaptive_queries.dart';
import 'package:pinggan_app/data/barcode_queries.dart';
import 'package:pinggan_app/data/database.dart';
import 'package:pinggan_app/data/food_queries.dart';
import 'package:pinggan_app/data/plan_queries.dart';
import 'package:pinggan_app/data/queries.dart';
import 'package:pinggan_app/data/settings_queries.dart';
import 'package:pinggan_app/data/workout_queries.dart';
import 'package:pinggan_app/domain/nutrition.dart';
import 'package:pinggan_app/domain/reminders.dart';

import '../support/seed_profile.dart';

/// Takes away what schema 9 (barcodes) added, to build an older database.
Future<void> dropSchema9(AppDatabase db) =>
    db.customStatement('DROP TABLE food_barcodes');

/// Takes away what schemas 8 (item 12) and 9 added, to build an older
/// database.
Future<void> dropSchema8(AppDatabase db) async {
  await dropSchema9(db);
  await db.customStatement('ALTER TABLE reminders DROP COLUMN weekday');
}

/// Takes away what schemas 7 (item 16) to 9 added, to build an older
/// database.
Future<void> dropSchema7(AppDatabase db) async {
  await dropSchema8(db);
  await db.customStatement('DROP TABLE target_adjustments');
  await db.customStatement('DROP TABLE adaptive_pauses');
  await db.customStatement('DROP TABLE day_marks');
}

/// Takes away what schemas 6 to 9 added, to build an older database.
Future<void> dropSchema6(AppDatabase db) async {
  await dropSchema7(db);
  await db.customStatement('ALTER TABLE splits DROP COLUMN queue_start');
}

/// Takes away what schemas 5 (item 14) to 9 added, to build an older
/// database.
Future<void> dropSchema5(AppDatabase db) async {
  await dropSchema6(db);
  await db.customStatement('DROP TABLE meal_plan_items');
  await db.customStatement('DROP TABLE meal_plans');
  await db.customStatement(
    'ALTER TABLE profiles DROP COLUMN more_on_training_days',
  );
}

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  test('a schema 1 database on a phone upgrades and keeps its data', () async {
    final dir = await Directory.systemTemp.createTemp('pinggan_migration');
    addTearDown(() => dir.delete(recursive: true));
    final file = File('${dir.path}/pinggan.sqlite');

    // Build what schema 1 looked like: today's tables without the column
    // schema 2 added, and a food the user made.
    final old = AppDatabase(NativeDatabase(file));
    final food = await old.addLabelFood(
      name: 'Granola',
      values: const Per100g(kcal: 450, proteinG: 10, carbG: 60, fatG: 18),
    );
    await old.customStatement('ALTER TABLE foods DROP COLUMN macros_estimated');
    await old.customStatement('ALTER TABLE foods DROP COLUMN search_names');
    await old.customStatement('ALTER TABLE meal_entries DROP COLUMN photo');
    await dropSchema5(old);
    await old.customStatement('PRAGMA user_version = 1');
    await old.close();

    final db = AppDatabase(NativeDatabase(file));
    addTearDown(db.close);
    final kept = (await db.foodById(food.id))!;
    expect(kept.name, 'Granola');
    expect(kept.macrosEstimated, isFalse);
    final dish = await db.addDish(
      name: 'Chicken rice',
      plate: const Macros(kcal: 600, proteinG: 30, carbG: 70, fatG: 22),
      estimated: true,
    );
    expect((await db.foodById(dish.id))!.macrosEstimated, isTrue);
  });

  test('a schema 2 database upgrades: meals can keep a photo', () async {
    final dir = await Directory.systemTemp.createTemp('pinggan_migration');
    addTearDown(() => dir.delete(recursive: true));
    final file = File('${dir.path}/pinggan.sqlite');

    final old = AppDatabase(NativeDatabase(file));
    final dish = await old.addDish(
      name: 'Chicken rice',
      plate: const Macros(kcal: 600, proteinG: 30, carbG: 70, fatG: 22),
    );
    await old.logFood(
      food: dish,
      day: '2026-12-01',
      slot: MealSlot.lunch,
      grams: dishPlateGrams,
    );
    await old.customStatement('ALTER TABLE meal_entries DROP COLUMN photo');
    await old.customStatement('ALTER TABLE foods DROP COLUMN search_names');
    await dropSchema5(old);
    await old.customStatement('PRAGMA user_version = 2');
    await old.close();

    final db = AppDatabase(NativeDatabase(file));
    addTearDown(db.close);
    final entries = await db.watchEntriesForDay('2026-12-01').first;
    expect(entries.single.name, 'Chicken rice');
    expect(entries.single.photo, isNull);
  });

  test('a schema 3 database upgrades: foods get other names', () async {
    final dir = await Directory.systemTemp.createTemp('pinggan_migration');
    addTearDown(() => dir.delete(recursive: true));
    final file = File('${dir.path}/pinggan.sqlite');

    final old = AppDatabase(NativeDatabase(file));
    final food = await old.addLabelFood(
      name: 'Granola',
      values: const Per100g(kcal: 450, proteinG: 10, carbG: 60, fatG: 18),
    );
    await old.customStatement('ALTER TABLE foods DROP COLUMN search_names');
    await dropSchema5(old);
    await old.customStatement('PRAGMA user_version = 3');
    await old.close();

    final db = AppDatabase(NativeDatabase(file));
    addTearDown(db.close);
    final kept = (await db.foodById(food.id))!;
    expect(kept.name, 'Granola');
    expect(kept.searchNames, isNull);
    expect((await db.searchFoods('granola')).single.id, food.id);
  });

  test('a schema 4 database upgrades: meal plans and training days', () async {
    final dir = await Directory.systemTemp.createTemp('pinggan_migration');
    addTearDown(() => dir.delete(recursive: true));
    final file = File('${dir.path}/pinggan.sqlite');

    final old = AppDatabase(NativeDatabase(file));
    await old.saveOnboarding(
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
    await dropSchema5(old);
    await old.customStatement('PRAGMA user_version = 4');
    await old.close();

    final db = AppDatabase(NativeDatabase(file));
    addTearDown(db.close);
    final profile = await db.watchProfile().first;
    expect(profile!.heightCm, 175);
    expect(profile.moreOnTrainingDays, isFalse);
    expect(await db.watchPlans().first, isEmpty);
    await db.setMoreOnTrainingDays(true);
    expect((await db.watchProfile().first)!.moreOnTrainingDays, isTrue);
  });

  test('a schema 5 database upgrades: splits keep their calendar', () async {
    final dir = await Directory.systemTemp.createTemp('pinggan_migration');
    addTearDown(() => dir.delete(recursive: true));
    final file = File('${dir.path}/pinggan.sqlite');

    final old = AppDatabase(NativeDatabase(file));
    await old.customStatement('PRAGMA foreign_keys = OFF');
    await old
        .into(old.splits)
        .insert(
          SplitsCompanion.insert(
            id: const Value('s'),
            name: 'Bro Split',
            startDate: const Value('2026-11-23'),
            rollMissedDays: const Value(true),
            isActive: const Value(true),
          ),
        );
    await dropSchema6(old);
    await old.customStatement('PRAGMA user_version = 5');
    await old.close();

    final db = AppDatabase(NativeDatabase(file));
    addTearDown(db.close);
    final split = await db.loadSplit('s');
    expect(split.startDate, '2026-11-23');
    expect(split.rollMissedDays, isTrue);
    expect(split.queueStart, isNull);
  });

  test('a schema 6 database upgrades: check-ins can be saved', () async {
    final dir = await Directory.systemTemp.createTemp('pinggan_migration');
    addTearDown(() => dir.delete(recursive: true));
    final file = File('${dir.path}/pinggan.sqlite');

    final old = AppDatabase(NativeDatabase(file));
    await seedProfile(old, day: '2026-12-01');
    await dropSchema7(old);
    await old.customStatement('PRAGMA user_version = 6');
    await old.close();

    final db = AppDatabase(NativeDatabase(file));
    addTearDown(db.close);
    expect((await db.watchActiveGoal().first)!.kcalTarget, 2000);
    expect(await db.watchCheckIns().first, isEmpty);
    await db.pauseAdaptive('2026-12-10', PauseReason.sick);
    expect(await db.watchPauses().first, hasLength(1));
    await db.setPartlyLogged('2026-12-10', true);
    expect(
      await db.watchDayMarks('2026-12-10', '2026-12-10').first,
      hasLength(1),
    );
  });

  for (final (version, drop) in [(6, dropSchema7), (7, dropSchema8)]) {
    test('a schema $version database upgrades: reminders by weekday', () async {
      final dir = await Directory.systemTemp.createTemp('pinggan_migration');
      addTearDown(() => dir.delete(recursive: true));
      final file = File('${dir.path}/pinggan.sqlite');

      final old = AppDatabase(NativeDatabase(file));
      await old.saveReminder(
        ReminderKind.workout,
        null,
        minuteOfDay: 1080,
        enabled: true,
      );
      await drop(old);
      await old.customStatement('PRAGMA user_version = $version');
      await old.close();

      final db = AppDatabase(NativeDatabase(file));
      addTearDown(db.close);
      ReminderSetting of(List<Reminder> rows, ReminderKind kind) =>
          reminderSettings(rows).firstWhere((r) => r.kind == kind);
      var rows = await db.watchReminders().first;
      final workout = of(rows, ReminderKind.workout);
      expect((workout.minuteOfDay, workout.enabled), (1080, true));
      expect(of(rows, ReminderKind.workoutFollowUp).enabled, isTrue);
      expect(of(rows, ReminderKind.weighIn).enabled, isFalse);

      await db.saveReminder(
        ReminderKind.workout,
        null,
        weekday: 3,
        minuteOfDay: 540,
        enabled: true,
      );
      rows = await db.watchReminders().first;
      expect(of(rows, ReminderKind.workout).dayMinutes, {3: 540});
      expect(of(rows, ReminderKind.workout).minuteOfDay, 1080);
    });
  }

  test('a schema 8 database upgrades: foods can have barcodes', () async {
    final dir = await Directory.systemTemp.createTemp('pinggan_migration');
    addTearDown(() => dir.delete(recursive: true));
    final file = File('${dir.path}/pinggan.sqlite');

    final old = AppDatabase(NativeDatabase(file));
    final food = await old.addLabelFood(
      name: 'Oat Bar',
      values: const Per100g(kcal: 400, proteinG: 20, carbG: 50, fatG: 13),
    );
    await dropSchema9(old);
    await old.customStatement('PRAGMA user_version = 8');
    await old.close();

    final db = AppDatabase(NativeDatabase(file));
    addTearDown(db.close);
    expect(await db.foodByBarcode('9556001000002'), isNull);
    await db.linkBarcode('9556001000002', food.id);
    expect((await db.foodByBarcode('9556001000002'))!.name, 'Oat Bar');
  });
}
