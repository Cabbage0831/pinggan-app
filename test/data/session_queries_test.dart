import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart' show Value, driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pinggan_app/data/database.dart';
import 'package:pinggan_app/data/seed/bundled_exercises.dart';
import 'package:pinggan_app/data/session_queries.dart';
import 'package:pinggan_app/data/workout_queries.dart';
import 'package:pinggan_app/domain/splits.dart';

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  late AppDatabase db;
  late SplitDraft split;
  late String pushId;
  const bench = 'ex:bench_press';

  setUp(() async {
    db = AppDatabase(NativeDatabase.memory());
    await importBundledExercises(
      db,
      jsonDecode(File('assets/data/exercises.json').readAsStringSync())
          as Map<String, dynamic>,
    );
    split = splitTemplates.firstWhere((t) => t.key == 'ppl_6').build();
    await db.saveSplit(split);
    pushId = split.days.first.id!;
  });
  tearDown(() => db.close());

  /// A finished session on [date] with bench sets of (kg, reps).
  Future<String> pastSession(String date, List<(double, int)> sets) async {
    final id =
        (await db
                .into(db.workoutSessions)
                .insertReturning(
                  WorkoutSessionsCompanion.insert(
                    date: date,
                    splitDayId: Value(pushId),
                    startedAt: DateTime.parse('${date}T18:00:00'),
                    finishedAt: Value(DateTime.parse('${date}T19:00:00')),
                  ),
                ))
            .id;
    for (final (i, (kg, reps)) in sets.indexed) {
      await db.logSet(
        sessionId: id,
        exerciseId: bench,
        setNo: i + 1,
        reps: reps,
        loadKg: kg,
      );
    }
    return id;
  }

  test('starting twice opens the same session', () async {
    final a = await db.startSession(splitDayId: pushId, date: '2026-11-21');
    final b = await db.startSession(splitDayId: pushId, date: '2026-11-21');
    expect(b, a);
    expect((await db.watchOpenSession().first)!.id, a);
  });

  test('logging a set number again changes it, even after a delete', () async {
    final id = await db.startSession(splitDayId: pushId, date: '2026-11-21');
    await db.logSet(
      sessionId: id,
      exerciseId: bench,
      setNo: 1,
      reps: 8,
      loadKg: 80,
    );
    await db.logSet(
      sessionId: id,
      exerciseId: bench,
      setNo: 1,
      reps: 7,
      loadKg: 82.5,
      rpe: 9,
    );
    var sets = await db.watchSets(id).first;
    expect(sets, hasLength(1));
    expect(
      (sets.single.loadKg, sets.single.reps, sets.single.rpe),
      (82.5, 7, 9.0),
    );

    await db.deleteSet(sets.single.id);
    expect(await db.watchSets(id).first, isEmpty);
    await db.logSet(
      sessionId: id,
      exerciseId: bench,
      setNo: 1,
      reps: 6,
      loadKg: 85,
    );
    sets = await db.watchSets(id).first;
    expect(sets.single.reps, 6);
  });

  test('previous sets: the latest finished session, not this one', () async {
    await pastSession('2026-11-14', [(77.5, 8), (77.5, 8)]);
    await pastSession('2026-11-17', [(80, 8), (80, 7), (80, 6)]);
    final now = await db.startSession(splitDayId: pushId, date: '2026-11-21');
    await db.logSet(
      sessionId: now,
      exerciseId: bench,
      setNo: 1,
      reps: 5,
      loadKg: 90,
    );
    final prev = await db.previousSets(bench, excludeSession: now);
    expect(
      [for (final s in prev) (s.setNo, s.loadKg, s.reps)],
      [(1, 80.0, 8), (2, 80.0, 7), (3, 80.0, 6)],
    );
    expect(await db.previousSets('ex:cable_fly', excludeSession: now), isEmpty);
  });

  test('best 1RM so far ignores this session and unfinished ones', () async {
    await pastSession('2026-11-14', [(80, 8)]); // 101.3
    final now = await db.startSession(splitDayId: pushId, date: '2026-11-21');
    await db.logSet(
      sessionId: now,
      exerciseId: bench,
      setNo: 1,
      reps: 8,
      loadKg: 100,
    );
    expect(
      await db.best1RmBefore(bench, excludeSession: now),
      closeTo(101.333, 0.001),
    );
  });

  test('finish and discard', () async {
    final a = await db.startSession(splitDayId: pushId, date: '2026-11-20');
    await db.finishSession(a);
    expect(await db.watchOpenSession().first, isNull);
    expect(
      [
        for (final s
            in await db.watchFinishedSessions('2026-11-16', '2026-11-22').first)
          s.id,
      ],
      [a],
    );

    final b = await db.startSession(splitDayId: pushId, date: '2026-11-21');
    await db.logSet(
      sessionId: b,
      exerciseId: bench,
      setNo: 1,
      reps: 8,
      loadKg: 80,
    );
    await db.discardSession(b);
    expect(await db.watchOpenSession().first, isNull);
    expect(await db.watchSets(b).first, isEmpty);
    expect(await db.previousSets(bench, excludeSession: 'x'), isEmpty);
  });

  test('a day deleted from the split still loads for old sessions', () async {
    final edit = await db.loadSplit(split.id!);
    edit.days.removeAt(0);
    await db.saveSplit(edit);
    final day = await db.loadDay(pushId);
    expect(day!.name, 'Push A');
    expect(day.exercises.first.exerciseId, bench);
  });

  test('watching a day emits it again after the split is edited', () async {
    final sets = db
        .watchDay(pushId)
        .map((d) => d!.exercises.first.sets)
        .asBroadcastStream();
    expect(await sets.first, 4);
    final edit = await db.loadSplit(split.id!);
    edit.days.first.exercises.first.sets = 6;
    final next = sets.firstWhere((n) => n == 6);
    await db.saveSplit(edit);
    expect(await next, 6);
  });
}
