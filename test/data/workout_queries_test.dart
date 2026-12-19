import 'dart:convert';
import 'dart:io';

import 'package:clock/clock.dart';
import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pinggan_app/data/database.dart';
import 'package:pinggan_app/data/seed/bundled_exercises.dart';
import 'package:pinggan_app/data/workout_queries.dart';
import 'package:pinggan_app/domain/splits.dart';

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  late AppDatabase db;
  final data = jsonDecode(
    File('assets/data/exercises.json').readAsStringSync(),
  ) as Map<String, dynamic>;

  setUp(() async {
    db = AppDatabase(NativeDatabase.memory());
    await importBundledExercises(db, data);
  });
  tearDown(() => db.close());

  SplitDraft template(String key) =>
      splitTemplates.firstWhere((t) => t.key == key).build();

  test('the bundled library loads once per version', () async {
    final all = await db.watchExercises().first;
    expect(all, hasLength((data['exercises'] as List).length));
    expect(all['ex:bench_press']!.secondaryMuscles, [
      Muscle.triceps,
      Muscle.shoulders,
    ]);
    expect(await importBundledExercises(db, data), isFalse);
  });

  test('a custom exercise joins the library (FR-SPLIT-9)', () async {
    final e = await db.addCustomExercise(
      name: 'Landmine press',
      primary: Muscle.shoulders,
      secondary: [Muscle.shoulders, Muscle.chest],
      equipment: Equipment.barbell,
    );
    expect(e.isCustom, isTrue);
    expect(e.secondaryMuscles, [Muscle.chest]); // primary isn't repeated
    expect((await db.watchExercises().first)[e.id]!.name, 'Landmine press');
  });

  test('a custom exercise can be changed; bundled ones cannot', () async {
    final e = await db.addCustomExercise(
      name: 'Landmine press',
      primary: Muscle.shoulders,
      equipment: Equipment.barbell,
    );
    await db.updateCustomExercise(
      e.id,
      name: 'Landmine row',
      primary: Muscle.back,
      secondary: [Muscle.back, Muscle.biceps],
      equipment: Equipment.barbell,
    );
    final back = (await db.watchExercises().first)[e.id]!;
    expect(back.name, 'Landmine row');
    expect(back.primaryMuscle, Muscle.back);
    expect(back.secondaryMuscles, [Muscle.biceps]);
    expect(
      () => db.updateCustomExercise(
        'ex:bench_press',
        name: 'x',
        primary: Muscle.chest,
        equipment: Equipment.barbell,
      ),
      throwsStateError,
    );
  });

  test(
    'a custom exercise in a split cannot be deleted until removed',
    () async {
      final e = await db.addCustomExercise(
        name: 'Landmine press',
        primary: Muscle.shoulders,
        equipment: Equipment.barbell,
      );
      final draft = template('ppl_6');
      draft.days.first.exercises.add(
        ExerciseTarget(
          exerciseId: e.id,
          sets: 3,
          repMin: 8,
          repMax: 12,
          restS: 90,
        ),
      );
      await db.saveSplit(draft);
      expect(await db.splitsUsingExercise(e.id), ['Push/Pull/Legs']);
      await expectLater(db.deleteCustomExercise(e.id), throwsStateError);

      draft.days.first.exercises.removeLast();
      await db.saveSplit(draft);
      expect(await db.splitsUsingExercise(e.id), isEmpty);
      await db.deleteCustomExercise(e.id);
      // Kept, marked deleted, so past workouts still show its name.
      expect((await db.watchExercises().first)[e.id]!.deleted, isTrue);
      await expectLater(
        db.deleteCustomExercise('ex:bench_press'),
        throwsStateError,
      );
    },
  );

  test('a saved template loads back the same', () async {
    final draft = template('ppl_6');
    final id = await db.saveSplit(draft);
    final back = await db.loadSplit(id);
    expect(back.name, 'Push/Pull/Legs');
    expect(
      [for (final d in back.days) (d.name, d.weekday, d.isRest)],
      [
        ('Push A', 1, false),
        ('Pull A', 2, false),
        ('Legs A', 3, false),
        ('Push B', 4, false),
        ('Pull B', 5, false),
        ('Legs B', 6, false),
        ('Rest', 7, true),
      ],
    );
    final push = back.days.first.exercises;
    expect(push.first.exerciseId, 'ex:bench_press');
    expect(targetLabel(push.first), '4 × 6–8 · RPE 8 · rest 3:00');
    expect(push.every((e) => e.id != null), isTrue);
  });

  test(
    'edits keep IDs, and removed days and exercises are tombstoned',
    () async {
      final draft = template('upper_lower');
      final id = await db.saveSplit(draft);
      final edit = await db.loadSplit(id);
      final upperA = edit.days.first;
      final keptId = upperA.exercises[1].id;
      final dropped = upperA.exercises.removeAt(0); // bench press
      upperA.exercises.add(
        ExerciseTarget.forRange(
          'ex:cable_fly',
          sets: 3,
          repMin: 12,
          repMax: 15,
        ),
      );
      final droppedDay = edit.days.removeLast(); // Lower B
      edit.name = 'UL';
      await db.saveSplit(edit);

      final back = await db.loadSplit(id);
      expect(back.name, 'UL');
      expect(back.days, hasLength(3));
      expect(back.days.first.exercises.first.id, keptId);
      expect(back.days.first.exercises.last.exerciseId, 'ex:cable_fly');
      final gone = await (db.select(
        db.splitExercises,
      )..where((e) => e.id.equals(dropped.id!))).getSingle();
      expect(gone.deleted, isTrue);
      final goneDay = await (db.select(
        db.splitDays,
      )..where((d) => d.id.equals(droppedDay.id!))).getSingle();
      expect(goneDay.deleted, isTrue);
    },
  );

  test('one split is active at a time', () async {
    final stream = db.watchActiveSplit();
    expect(await stream.first, isNull);
    await db.saveSplit(template('full_body'));
    final second = await db.saveSplit(template('bro'));
    final active = await db.watchActiveSplit().first;
    expect(active!.id, second);
    expect(active.name, 'Bro Split');
    final rows = await db.select(db.splits).get();
    expect(rows.where((s) => s.isActive), hasLength(1));
  });

  test('a split with a problem is refused, not half-saved', () async {
    final bad = template('full_body')..days.first.exercises.clear();
    await expectLater(db.saveSplit(bad), throwsStateError);
    expect(await db.select(db.splits).get(), isEmpty);
  });

  test('block and calendar settings save, and a new block restarts', () async {
    final draft = template('ppl_3')
      ..weeks = 6
      ..deloadWeek = 6
      ..startDate = '2026-11-16'
      ..rollMissedDays = true;
    final id = await db.saveSplit(draft);
    var back = await db.loadSplit(id);
    expect(
      (back.weeks, back.deloadWeek, back.startDate, back.rollMissedDays),
      (6, 6, '2026-11-16', true),
    );
    await db.startNewBlock(id, '2026-12-28');
    back = await db.loadSplit(id);
    expect(back.startDate, '2026-12-28');
    expect(back.weeks, 6);
  });

  test('a new block started midweek doesn\'t mark the days before as '
      'missed', () async {
    final id = await withClock(
      Clock.fixed(DateTime(2026, 11, 16, 9)),
      () => db.saveSplit(
        template('ppl_3')
          ..weeks = 4
          ..startDate = '2026-11-16'
          ..rollMissedDays = true,
      ),
    );
    // Started again on Wednesday 30 Dec: the block counts from Monday,
    // the rolling calendar from Wednesday.
    final wednesday = DateTime(2026, 12, 30, 18);
    await withClock(
      Clock.fixed(wednesday),
      () => db.startNewBlock(id, '2026-12-28'),
    );
    final back = await db.loadSplit(id);
    expect(back.startDate, '2026-12-28');
    expect(back.queueStart, '2026-12-30');
    final week = weekSchedule(back, today: wednesday, finished: []);
    expect(week.where((p) => p?.missed ?? false), isEmpty);
  });

  test(
    'a new rolling split saved midweek starts its calendar that day',
    () async {
      final wednesday = DateTime(2026, 12, 16, 10);
      final id = await withClock(
        Clock.fixed(wednesday),
        () => db.saveSplit(
          template('ppl_3')
            ..startDate = '2026-12-14'
            ..rollMissedDays = true,
        ),
      );
      final back = await db.loadSplit(id);
      expect(back.queueStart, '2026-12-16');
      final week = weekSchedule(back, today: wednesday, finished: []);
      expect(week.where((p) => p?.missed ?? false), isEmpty);
    },
  );

  test(
    'moving a training day restarts the rolling calendar from today',
    () async {
      final draft = template('bro')
        ..weeks = 4
        ..deloadWeek = 4
        ..startDate = '2026-11-23'
        ..rollMissedDays = true;
      final id = await withClock(
        Clock.fixed(DateTime(2026, 11, 23, 9)),
        () => db.saveSplit(draft),
      );
      expect((await db.loadSplit(id)).queueStart, '2026-11-23');
      final monday = Clock.fixed(DateTime(2026, 12, 14, 12));

      // A change that keeps every weekday leaves the calendar alone.
      var edit = await db.loadSplit(id);
      edit.days.first.exercises.first.sets = 2;
      await withClock(monday, () => db.saveSplit(edit));
      expect((await db.loadSplit(id)).queueStart, '2026-11-23');

      // Legs to Monday, Chest to Wednesday.
      edit = await db.loadSplit(id);
      edit.days.firstWhere((d) => d.name == 'Chest').weekday = 3;
      edit.days.firstWhere((d) => d.name == 'Shoulders').weekday = 7;
      edit.days.firstWhere((d) => d.name == 'Legs').weekday = 1;
      await withClock(monday, () => db.saveSplit(edit));
      final back = await db.loadSplit(id);
      expect(back.queueStart, '2026-12-14');
      // The block keeps counting from its own start.
      expect(back.startDate, '2026-11-23');
      expect(blockLabel(back, DateTime(2026, 12, 14)), 'deload · week 4 of 4');
    },
  );

  test('turning rolling on starts it from today', () async {
    final id = await db.saveSplit(template('ppl_3'));
    final edit = await db.loadSplit(id)
      ..rollMissedDays = true;
    await withClock(
      Clock.fixed(DateTime(2026, 12, 17)),
      () => db.saveSplit(edit),
    );
    expect((await db.loadSplit(id)).queueStart, '2026-12-17');
  });
}
