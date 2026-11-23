import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart' show Value, driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pinggan_app/data/database.dart';
import 'package:pinggan_app/data/progress_queries.dart';
import 'package:pinggan_app/data/seed/bundled_exercises.dart';

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  late AppDatabase db;

  setUp(() => db = AppDatabase(NativeDatabase.memory()));
  tearDown(() => db.close());

  test('one weight a day: saving again replaces it', () async {
    await db.saveWeight(date: '2026-11-20', kg: 81);
    await db.saveWeight(date: '2026-11-22', kg: 80.6);
    await db.saveWeight(date: '2026-11-22', kg: 80.4);
    await db.saveWeight(date: '2026-10-01', kg: 84);

    final weights = await db
        .watchWeightsBetween('2026-10-26', '2026-11-22')
        .first;
    expect(weights.map((w) => (w.date, w.weightKg)), [
      ('2026-11-20', 81.0),
      ('2026-11-22', 80.4),
    ]);
  });

  test('sets since a day, finished sessions only', () async {
    await importBundledExercises(
      db,
      jsonDecode(File('assets/data/exercises.json').readAsStringSync())
          as Map<String, dynamic>,
    );
    Future<void> session(String date, {bool finished = true}) async {
      final s = await db
          .into(db.workoutSessions)
          .insertReturning(
            WorkoutSessionsCompanion.insert(
              date: date,
              startedAt: DateTime.parse('${date}T18:00:00'),
              finishedAt: Value(
                finished ? DateTime.parse('${date}T19:00:00') : null,
              ),
            ),
          );
      await db
          .into(db.setLogs)
          .insert(
            SetLogsCompanion.insert(
              sessionId: s.id,
              exerciseId: 'ex:bench_press',
              setNo: 1,
              reps: 5,
              loadKg: 80,
            ),
          );
    }

    await session('2026-08-01');
    await session('2026-11-10');
    await session('2026-11-22', finished: false);

    final sets = await db.watchSetsSince('2026-09-01').first;
    expect(sets, [
      (exerciseId: 'ex:bench_press', date: '2026-11-10', loadKg: 80.0, reps: 5),
    ]);
  });
}
