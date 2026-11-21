import 'dart:io';

import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pinggan_app/data/database.dart';
import 'package:pinggan_app/data/food_queries.dart';
import 'package:pinggan_app/domain/nutrition.dart';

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
}
