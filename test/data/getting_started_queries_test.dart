import 'dart:convert';
import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pinggan_app/data/backup.dart';
import 'package:pinggan_app/data/database.dart';
import 'package:pinggan_app/data/food_queries.dart';
import 'package:pinggan_app/data/getting_started_queries.dart';
import 'package:pinggan_app/data/meal_scan_queries.dart';
import 'package:pinggan_app/data/progress_queries.dart';
import 'package:pinggan_app/data/seed/bundled_exercises.dart';
import 'package:pinggan_app/data/session_queries.dart';
import 'package:pinggan_app/data/workout_queries.dart';
import 'package:pinggan_app/domain/getting_started.dart';
import 'package:pinggan_app/domain/nutrition.dart';
import 'package:pinggan_app/domain/splits.dart';

import '../support/seed_profile.dart';

void main() {
  late AppDatabase db;
  setUp(() => db = AppDatabase(NativeDatabase.memory()));
  tearDown(() => db.close());

  Future<Set<GettingStartedStep>?> done() => db.watchGettingStarted().first;

  Future<void> snap() => db.logScannedMeal(
    day: '2026-12-12',
    slot: MealSlot.lunch,
    name: 'Nasi lemak',
    plate: const Macros(kcal: 600, proteinG: 20, carbG: 70, fatG: 25),
  );

  test('off for someone who set up before the card existed', () async {
    await seedProfile(db);
    expect(await done(), isNull);
  });

  test('the weight from setup isn\'t a second weigh-in', () async {
    await seedProfile(db, day: '2026-12-12');
    await db.saveGettingStartedOn(true);
    expect(await done(), isEmpty);

    // The same day again only changes that day's weight.
    await db.saveWeight(date: '2026-12-12', kg: 61);
    expect(await done(), isEmpty);

    await db.saveWeight(date: '2026-12-13', kg: 60.5);
    expect(await done(), {GettingStartedStep.weighInAgain});
  });

  test('a snapped meal is a food logged too; deleting it unticks', () async {
    await db.saveGettingStartedOn(true);
    await snap();
    expect(await done(), {
      GettingStartedStep.logFood,
      GettingStartedStep.snapMeal,
    });

    final entry = await db.select(db.mealEntries).getSingle();
    await db.deleteEntries([entry.id]);
    expect(await done(), isEmpty);
  });

  test('a workout counts once finished, not when discarded', () async {
    await importBundledExercises(
      db,
      jsonDecode(File('assets/data/exercises.json').readAsStringSync())
          as Map<String, dynamic>,
    );
    final split = splitTemplates.first.build();
    await db.saveSplit(split);
    final day = split.days.firstWhere((d) => !d.isRest).id!;
    await db.saveGettingStartedOn(true);
    final first = await db.startSession(splitDayId: day, date: '2026-12-12');
    expect(await done(), isEmpty);
    await db.discardSession(first);
    expect(await done(), isEmpty);

    final second = await db.startSession(splitDayId: day, date: '2026-12-12');
    await db.finishSession(second);
    expect(await done(), {GettingStartedStep.finishWorkout});
  });

  test('a restore keeps the card as it was on the old phone', () async {
    await seedProfile(db);
    final hidden = await db.exportBackup();
    await db.saveGettingStartedOn(true);
    final shown = await db.exportBackup();

    await db.restoreBackup(hidden);
    expect(await done(), isNull);
    await db.restoreBackup(shown);
    expect(await done(), isEmpty);
  });
}
