import 'dart:convert';

import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pinggan_app/data/backup.dart';
import 'package:pinggan_app/data/barcode_queries.dart';
import 'package:pinggan_app/data/database.dart';
import 'package:pinggan_app/data/food_queries.dart';
import 'package:pinggan_app/domain/nutrition.dart';

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  const bar = '4006381333931', box = '0036000291452';
  const values = Per100g(kcal: 400, proteinG: 20, carbG: 50, fatG: 13);
  late AppDatabase db;

  setUp(() => db = AppDatabase(NativeDatabase.memory()));
  tearDown(() => db.close());

  test('a food saved with its barcode is found by it', () async {
    final food = await db.addLabelFood(
      name: 'Oat Bar',
      values: values,
      barcode: bar,
    );
    expect((await db.foodByBarcode(bar))?.id, food.id);
    expect(await db.foodByBarcode(box), isNull);
  });

  test('a food can have two barcodes, a barcode only one food', () async {
    final oat = await db.addLabelFood(name: 'Oat Bar', values: values);
    final nut = await db.addLabelFood(name: 'Nut Bar', values: values);
    await db.linkBarcode(bar, oat.id);
    await db.linkBarcode(box, oat.id);
    expect((await db.foodByBarcode(box))?.name, 'Oat Bar');

    await db.linkBarcode(bar, nut.id);
    expect((await db.foodByBarcode(bar))?.name, 'Nut Bar');
    expect((await db.foodByBarcode(box))?.name, 'Oat Bar');
  });

  test('a deleted food\'s barcode is new again', () async {
    final old = await db.addLabelFood(
      name: 'Oat Bar',
      values: values,
      barcode: bar,
    );
    await db.deleteMyFood(old.id);
    expect(await db.foodByBarcode(bar), isNull);
    await db.addLabelFood(name: 'Oat Bar 2', values: values, barcode: bar);
    expect((await db.foodByBarcode(bar))?.name, 'Oat Bar 2');
  });

  test(
    'barcodes travel with a backup; one from before them restores',
    () async {
      await db.addLabelFood(name: 'Oat Bar', values: values, barcode: bar);
      final json = await db.exportBackup();
      await db.deleteAllData();
      expect(await db.foodByBarcode(bar), isNull);
      await db.restoreBackup(json);
      expect((await db.foodByBarcode(bar))?.name, 'Oat Bar');

      final old = (jsonDecode(json) as Map<String, dynamic>)
        ..['schemaVersion'] = 8;
      (old['tables'] as Map).remove('food_barcodes');
      await db.restoreBackup(jsonEncode(old));
      expect(await db.searchFoods('oat bar'), hasLength(1));
      expect(await db.foodByBarcode(bar), isNull);
    },
  );
}
