// Drift column checks refer to their own column (e.g. `real().check(grams.isBiggerThanValue(0))`),
// which the linter misreads as a getter calling itself.
// ignore_for_file: recursive_getters

import 'package:drift/drift.dart';

import '../enums.dart';
import 'common.dart';
import 'food_tables.dart';

/// Copy of DOSM's PriceCatcher item lookup (mapped items only).
class PcItems extends Table {
  IntColumn get itemCode => integer()();
  TextColumn get item => text()();
  TextColumn get unit => text()();
  TextColumn get itemGroup => text()();
  TextColumn get itemCategory => text()();

  @override
  Set<Column> get primaryKey => {itemCode};
}

/// Copy of DOSM's premise lookup (premises in the user's state).
class PcPremises extends Table {
  IntColumn get premiseCode => integer()();
  TextColumn get premise => text()();
  TextColumn get premiseType => text().nullable()();
  TextColumn get district => text()();
  TextColumn get state => text()();

  @override
  Set<Column> get primaryKey => {premiseCode};
}

/// Links a food to a PriceCatcher item (FR-COST-1). Curated, ships in the APK.
/// Example: eggs → "10 eggs" item, gramsPerUnit 600.
class FoodPriceMaps extends Table {
  TextColumn get foodId =>
      text().references(Foods, #id, onDelete: KeyAction.cascade)();
  IntColumn get itemCode => integer()();
  RealColumn get gramsPerUnit =>
      real().check(gramsPerUnit.isBiggerThanValue(0))();
  RealColumn get mappingConfidence => real()
      .withDefault(const Constant(1.0))
      .check(mappingConfidence.isBetweenValues(0, 1))();

  @override
  Set<Column> get primaryKey => {foodId};
}

/// 30-day price statistics from the nightly price files. [areaKey] is the
/// premise code, district name, state name, or 'MY' for national.
class PriceSnapshots extends Table {
  IntColumn get itemCode => integer()();
  TextColumn get level => textEnum<SnapshotLevel>()();
  TextColumn get areaKey => text()();
  RealColumn get medianRm => real().check(medianRm.isBiggerThanValue(0))();
  RealColumn get minRm => real()();
  RealColumn get maxRm => real()();
  IntColumn get nObs => integer().check(nObs.isBiggerThanValue(0))();
  TextColumn get asOfDate => text().check(isIsoDate(asOfDate))();

  @override
  Set<Column> get primaryKey => {itemCode, level, areaKey};
}

/// The user's standing price for a food (FR-COST-8): [priceRm] per
/// [unitGrams] grams.
class PriceOverrides extends Table with SyncColumns {
  TextColumn get foodId => text().references(Foods, #id)();
  RealColumn get priceRm => real().check(priceRm.isBiggerOrEqualValue(0))();
  RealColumn get unitGrams => real().check(unitGrams.isBiggerThanValue(0))();

  @override
  Set<Column> get primaryKey => {foodId};
}

/// A scanned receipt (Phase 3). The image never leaves the phone.
class Receipts extends Table with SyncColumns {
  TextColumn get id => text().clientDefault(newId)();
  TextColumn get storeName => text()();
  TextColumn get date => text().check(isIsoDate(date))();
  RealColumn get totalRm => real().check(totalRm.isBiggerOrEqualValue(0))();
  TextColumn get imagePath => text().nullable()();
  TextColumn get status => textEnum<ReceiptStatus>().withDefault(
    Constant(ReceiptStatus.draft.name),
  )();

  @override
  Set<Column> get primaryKey => {id};
}

/// One receipt line. Confirmed food lines act as personal prices
/// (FR-RCPT-5), used for 30 days in price resolution.
@TableIndex(name: 'receipt_lines_food', columns: {#foodId})
class ReceiptLines extends Table with SyncColumns {
  TextColumn get id => text().clientDefault(newId)();
  TextColumn get receiptId =>
      text().references(Receipts, #id, onDelete: KeyAction.cascade)();
  TextColumn get rawText => text()();
  TextColumn get foodId => text().nullable().references(Foods, #id)();
  IntColumn get itemCode => integer().nullable()();
  RealColumn get quantity => real().withDefault(const Constant(1.0))();
  RealColumn get packGrams =>
      real().nullable().check(packGrams.isBiggerThanValue(0))();
  RealColumn get lineTotalRm => real()();
  RealColumn get pricePerG => real().nullable()();
  BoolColumn get confirmed => boolean().withDefault(const Constant(false))();

  @override
  Set<Column> get primaryKey => {id};
}
