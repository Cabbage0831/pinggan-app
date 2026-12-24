import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart' show Value, driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pinggan_app/data/backup.dart';
import 'package:pinggan_app/data/database.dart';
import 'package:pinggan_app/data/progress_queries.dart';
import 'package:pinggan_app/data/queries.dart';
import 'package:pinggan_app/data/seed/bundled_exercises.dart';
import 'package:pinggan_app/data/settings_queries.dart';

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  late AppDatabase db;

  setUp(() async {
    db = AppDatabase(NativeDatabase.memory());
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
        startDate: '2026-11-01',
      ),
      weight: BodyMetricsCompanion.insert(date: '2026-11-01', weightKg: 82),
    );
    final food = await db
        .into(db.foods)
        .insertReturning(
          FoodsCompanion.insert(
            id: const Value('my-nasi-lemak'),
            name: 'Nasi lemak, "special", with egg',
            source: FoodSource.custom,
            kind: FoodKind.dish,
            kcal100g: 200,
            protein100g: 6,
            carb100g: 25,
            fat100g: 8,
          ),
        );
    await db
        .into(db.mealEntries)
        .insert(
          MealEntriesCompanion.insert(
            date: '2026-11-20',
            slot: MealSlot.breakfast,
            foodId: Value(food.id),
            name: food.name,
            grams: 350,
            kcal: 700,
            proteinG: 21,
            carbG: 87.5,
            fatG: 28,
            costRm: const Value(6.5),
          ),
        );
    final s = await db
        .into(db.workoutSessions)
        .insertReturning(
          WorkoutSessionsCompanion.insert(
            date: '2026-11-20',
            startedAt: DateTime(2026, 11, 20, 7),
            finishedAt: Value(DateTime(2026, 11, 20, 8)),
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
            loadKg: 80,
          ),
        );
    await db.saveSetsRange((low: 12, high: 18));
    await db.saveThemeChoice(ThemeChoice.dark);
    await db.saveReduceMotion(on: true);
    await db.writeMeta('prices_manifest_etag', 'abc');
  });
  tearDown(() => db.close());

  Future<Map<String, List<Map<String, Object?>>>> dump() async => {
    for (final t in db.allTables)
      if (t.actualTableName != 'app_meta')
        t.actualTableName: [
          for (final r
              in await db
                  .customSelect('SELECT * FROM "${t.actualTableName}"')
                  .get())
            r.data,
        ],
  };

  test('a backup restores the same data', () async {
    final before = await dump();
    final json = await db.exportBackup(now: DateTime(2026, 11, 23));
    expect(json, isNot(contains('prices_manifest_etag')));

    await db.deleteAllData();
    expect(await db.watchProfile().first, isNull);
    await db.writeMeta('prices_manifest_etag', 'xyz');

    await db.restoreBackup(json);
    expect(await dump(), before);
    expect(await db.watchSetsRange().first, (low: 12, high: 18));
    // The Theme setting travels with the backup (item 18, PR 9 Q4).
    expect(await db.readThemeChoice(), ThemeChoice.dark);
    expect(await db.readReduceMotion(), isTrue);
    // This phone's own bookkeeping is left alone.
    expect(await db.readMeta('prices_manifest_etag'), 'xyz');
  });

  test('a restore replaces what is there', () async {
    final json = await db.exportBackup();
    await db.saveWeight(date: '2026-11-22', kg: 80);
    await db.restoreBackup(json);
    final w = await db.watchWeightsBetween('2026-01-01', '2026-12-31').first;
    expect(w.map((m) => m.date), ['2026-11-01']);
  });

  test('a backup from before reminders by weekday restores', () async {
    await db.saveReminder(
      ReminderKind.workout,
      null,
      minuteOfDay: 1080,
      enabled: true,
    );
    final old = (jsonDecode(await db.exportBackup()) as Map<String, dynamic>)
      ..['schemaVersion'] = 7;
    for (final r in (old['tables'] as Map)['reminders'] as List) {
      expect((r as Map).remove('weekday'), isNull);
    }
    await db.restoreBackup(jsonEncode(old));
    final r = (await db.watchReminders().first).singleWhere(
      (r) => r.kind == ReminderKind.workout,
    );
    expect((r.weekday, r.minuteOfDay, r.enabled), (null, 1080, true));
  });

  test('files that are not backups change nothing', () async {
    final json = await db.exportBackup();
    final newer = (jsonDecode(json) as Map<String, dynamic>)
      ..['schemaVersion'] = db.schemaVersion + 1;
    for (final bad in ['not json', '[]', '{"format":"x"}', jsonEncode(newer)]) {
      await expectLater(db.restoreBackup(bad), throwsA(isA<BackupException>()));
    }
    // An entry pointing at a food that isn't in the file.
    final broken = (jsonDecode(json) as Map<String, dynamic>);
    (broken['tables'] as Map)['foods'] = <Object>[];
    await expectLater(db.restoreBackup(jsonEncode(broken)), throwsA(anything));
    expect((await db.watchProfile().first)!.weeklyBudgetRm, 150);
    expect(await db.select(db.mealEntries).get(), hasLength(1));
  });

  test('delete all data empties every table', () async {
    await db.deleteAllData();
    for (final t in db.allTables) {
      final rows = await db
          .customSelect('SELECT COUNT(*) AS n FROM "${t.actualTableName}"')
          .getSingle();
      expect(rows.read<int>('n'), 0, reason: t.actualTableName);
    }
  });

  test('CSV export for a date range', () async {
    final files = await db.exportCsv('2026-11-15', '2026-11-21');
    expect(files.keys, [
      'food_log.csv',
      'meals_eaten_out.csv',
      'weight.csv',
      'workouts.csv',
    ]);
    expect(files['food_log.csv']!.split('\r\n'), [
      'date,meal,food,grams,cooked,kcal,protein_g,carbs_g,fat_g,cost_rm,price_source',
      '2026-11-20,breakfast,"Nasi lemak, ""special"", with egg",350.0,no,700,21.0,87.5,28.0,6.50,',
    ]);
    // The weigh-in on 1 Nov is outside the range.
    expect(files['weight.csv'], 'date,weight_kg');
    expect(
      files['workouts.csv']!.split('\r\n').last,
      '2026-11-20,Bench press,1,80.00,8,,101.3',
    );
  });
}
