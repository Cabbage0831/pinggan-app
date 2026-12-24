import 'package:clock/clock.dart';
import 'package:drift/drift.dart';

import 'database.dart';

/// Barcodes of foods on this phone (FR-LOG-13). They come from the user's
/// own scans; nothing is looked up online.
extension BarcodeQueries on AppDatabase {
  /// The food saved under [barcode], or null when it's new or its food was
  /// deleted.
  Future<Food?> foodByBarcode(String barcode) =>
      (select(foods).join([
            innerJoin(
              foodBarcodes,
              foodBarcodes.foodId.equalsExp(foods.id),
              useColumns: false,
            ),
          ])..where(
            foodBarcodes.barcode.equals(barcode) & foods.deleted.equals(false),
          ))
          .map((row) => row.readTable(foods))
          .getSingleOrNull();

  /// Makes [barcode] open [foodId], instead of any food it opened before.
  Future<void> linkBarcode(String barcode, String foodId) =>
      into(foodBarcodes).insertOnConflictUpdate(
        FoodBarcodesCompanion.insert(
          barcode: barcode,
          foodId: foodId,
          updatedAt: Value(clock.now()),
        ),
      );
}
