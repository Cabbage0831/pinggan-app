import 'package:clock/clock.dart';

import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:flutter/services.dart';

import '../database.dart';

/// The starter food list shipped in the APK, built by
/// `tool/build_starter_foods.py` from USDA FoodData Central, plus a few
/// local foods from SG FoodID (`tool/local_foods.csv`).
const bundledFoodsAsset = 'assets/data/starter_foods.json';

const _versionKey = 'bundled_foods_version';

/// Loads the bundled foods from the app's assets when the phone's copy is
/// older. Call once at start-up.
Future<bool> ensureBundledFoods(AppDatabase db, {AssetBundle? bundle}) async {
  final text = await (bundle ?? rootBundle).loadString(
    bundledFoodsAsset,
    cache: false, // read once per launch; no need to keep it in memory
  );
  return importBundledFoods(db, jsonDecode(text) as Map<String, dynamic>);
}

/// Upserts every food in [data] and replaces its servings, unless this
/// version is already loaded. Returns whether anything was imported.
///
/// Only bundled foods are touched: the user's own foods have other IDs.
/// Foods dropped from a later list stay, since past meals may point at them.
Future<bool> importBundledFoods(
  AppDatabase db,
  Map<String, dynamic> data,
) async {
  final version = data['version'] as int;
  final row = await (db.select(
    db.appMeta,
  )..where((m) => m.key.equals(_versionKey))).getSingleOrNull();
  if (row != null && int.parse(row.value) >= version) return false;

  final foods = (data['foods'] as List).cast<Map<String, dynamic>>();
  await db.transaction(() async {
    for (final f in foods) {
      final id = f['id'] as String;
      await db
          .into(db.foods)
          .insertOnConflictUpdate(
            FoodsCompanion.insert(
              id: Value(id),
              name: f['name'] as String,
              source: FoodSource.values.byName(f['source'] as String),
              kind: FoodKind.values.byName(f['kind'] as String),
              foodGroup: Value(FoodGroup.values.byName(f['group'] as String)),
              kcal100g: _num(f['kcal100g'])!,
              protein100g: _num(f['protein100g'])!,
              carb100g: _num(f['carb100g'])!,
              fat100g: _num(f['fat100g'])!,
              sugar100g: Value(_num(f['sugar100g'])),
              fibre100g: Value(_num(f['fibre100g'])),
              sodiumMg100g: Value(_num(f['sodiumMg100g'])),
              cookedYieldFactor: Value(_num(f['cookedYieldFactor'])),
              ediblePortionPct: Value(_num(f['ediblePortionPct']) ?? 100),
              searchNames: Value(_names(f['searchNames'])),
              updatedAt: Value(clock.now()),
            ),
          );
      await (db.delete(
        db.foodServings,
      )..where((s) => s.foodId.equals(id))).go();
      for (final s in (f['servings'] as List).cast<Map<String, dynamic>>()) {
        await db
            .into(db.foodServings)
            .insert(
              FoodServingsCompanion.insert(
                foodId: id,
                name: s['name'] as String,
                grams: _num(s['grams'])!,
              ),
            );
      }
    }
    // FR-COST-1: which PriceCatcher item prices each bundled food. The
    // list is replaced whole, so a food dropped from it loses its link.
    final bundledIds = foods.map((f) => f['id'] as String).toList();
    await (db.delete(
      db.foodPriceMaps,
    )..where((m) => m.foodId.isIn(bundledIds))).go();
    for (final m
        in (data['priceMap'] as List? ?? const [])
            .cast<Map<String, dynamic>>()) {
      await db
          .into(db.foodPriceMaps)
          .insert(
            FoodPriceMapsCompanion.insert(
              foodId: m['foodId'] as String,
              itemCode: m['itemCode'] as int,
              gramsPerUnit: _num(m['gramsPerUnit'])!,
              mappingConfidence: Value(_num(m['confidence']) ?? 1),
            ),
          );
    }
    // Names and units of those items, e.g. "30 biji" for eggs.
    for (final i
        in (data['pcItems'] as List? ?? const [])
            .cast<Map<String, dynamic>>()) {
      await db
          .into(db.pcItems)
          .insertOnConflictUpdate(
            PcItemsCompanion.insert(
              itemCode: Value(i['itemCode'] as int),
              item: i['item'] as String,
              unit: i['unit'] as String,
              itemGroup: i['itemGroup'] as String,
              itemCategory: i['itemCategory'] as String,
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

double? _num(Object? v) => (v as num?)?.toDouble();

/// Blank search names are stored as null.
String? _names(Object? v) {
  final s = (v as String?)?.trim();
  return s == null || s.isEmpty ? null : s;
}
