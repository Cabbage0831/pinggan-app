import 'package:clock/clock.dart';

import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:flutter/services.dart';

import '../database.dart';

/// The exercise library shipped in the APK (FR-SPLIT-3).
const bundledExercisesAsset = 'assets/data/exercises.json';

const _versionKey = 'bundled_exercises_version';

/// Loads the bundled exercises when the phone's copy is older. Call once at
/// start-up.
Future<bool> ensureBundledExercises(
  AppDatabase db, {
  AssetBundle? bundle,
}) async {
  final text = await (bundle ?? rootBundle).loadString(
    bundledExercisesAsset,
    cache: false,
  );
  return importBundledExercises(db, jsonDecode(text) as Map<String, dynamic>);
}

/// Upserts every exercise in [data] unless this version is already loaded.
/// The user's own exercises have random IDs, so they're never touched.
/// Exercises dropped from a later list stay: past sets may point at them.
Future<bool> importBundledExercises(
  AppDatabase db,
  Map<String, dynamic> data,
) async {
  final version = data['version'] as int;
  final row = await (db.select(
    db.appMeta,
  )..where((m) => m.key.equals(_versionKey))).getSingleOrNull();
  if (row != null && int.parse(row.value) >= version) return false;

  await db.transaction(() async {
    for (final e in (data['exercises'] as List).cast<Map<String, dynamic>>()) {
      await db
          .into(db.exercises)
          .insertOnConflictUpdate(
            ExercisesCompanion.insert(
              id: Value(e['id'] as String),
              name: e['name'] as String,
              primaryMuscle: Muscle.values.byName(e['primary'] as String),
              secondaryMuscles: Value([
                for (final m in (e['secondary'] as List).cast<String>())
                  Muscle.values.byName(m),
              ]),
              equipment: Equipment.values.byName(e['equipment'] as String),
              updatedAt: Value(clock.now()),
            ),
          );
    }
    await db
        .into(db.appMeta)
        .insertOnConflictUpdate(
          AppMetaCompanion.insert(key: _versionKey, value: '$version'),
        );
  });
  return true;
}
