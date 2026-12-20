import 'package:clock/clock.dart';
import 'package:drift/drift.dart';

import '../domain/nutrition.dart';
import '../domain/places.dart';
import '../domain/pricing.dart';
import 'database.dart';
import 'food_queries.dart';
import 'queries.dart';
import 'seed/shop_locations.dart';

extension PriceQueries on AppDatabase {
  /// Everything needed to price foods for the user's area (FR-COST-3).
  /// [shops] are the shops' places, for finding the shops nearest the
  /// favourite one; by default they're read from the app's assets.
  Future<PriceBook> loadPriceBook({
    DateTime? today,
    Map<int, ShopLocation>? shops,
  }) async {
    final now = today ?? clock.now();
    final profile = await (select(
      profiles,
    )..where((p) => p.id.equals(1))).getSingleOrNull();
    final premise = profile?.favouritePremiseCode;
    final nearby = premise == null
        ? const <NearbyShop>[]
        : await _shopsNear(premise, shops ?? await cachedShopLocations());
    final premiseKeys = [
      if (premise != null) '$premise',
      for (final s in nearby) '${s.code}',
    ];

    final snaps =
        await (select(priceSnapshots)..where(
              (s) =>
                  s.level.equalsValue(SnapshotLevel.national) |
                  (s.level.equalsValue(SnapshotLevel.state) &
                      s.areaKey.equals(profile?.state ?? '')) |
                  (s.level.equalsValue(SnapshotLevel.district) &
                      s.areaKey.equals(profile?.district ?? '')) |
                  (s.level.equalsValue(SnapshotLevel.premise) &
                      s.areaKey.isIn(premiseKeys)),
            ))
            .get();
    final shop = premise == null
        ? null
        : await (select(
            pcPremises,
          )..where((p) => p.premiseCode.equals(premise))).getSingleOrNull();

    final items = await select(pcItems).get();
    return PriceBook(
      today: now,
      state: profile?.state,
      district: profile?.district,
      premiseCode: premise,
      premiseName: shop?.premise,
      nearbyShops: nearby,
      overrides: {
        for (final o in await (select(
          priceOverrides,
        )..where((o) => o.deleted.equals(false))).get())
          o.foodId: o,
      },
      maps: {for (final m in await select(foodPriceMaps).get()) m.foodId: m},
      snapshots: {for (final s in snaps) (s.itemCode, s.level, s.areaKey): s},
      units: {for (final i in items) i.itemCode: i.unit},
      groups: {for (final i in items) i.itemCode: i.itemGroup},
    );
  }

  /// PriceCatcher shops with prices on the phone, nearest [premise] first,
  /// without it: the [nearbyShopCount] nearest within [nearbyShopMaxKm]
  /// (item 13). Distance is from the favourite shop, so the phone's
  /// location is never needed. None when the favourite shop's place isn't
  /// known.
  Future<List<NearbyShop>> _shopsNear(
    int premise,
    Map<int, ShopLocation> places,
  ) async {
    final here = places[premise];
    if (here == null) return const [];
    final origin = (lat: here.lat, lng: here.lng);
    final known = await select(pcPremises).get();
    final ranked = [
      for (final p in known)
        if (p.premiseCode != premise)
          if (places[p.premiseCode] case final at?)
            if (distanceKm(origin, (lat: at.lat, lng: at.lng)) case final km
                when km <= nearbyShopMaxKm)
              (code: p.premiseCode, name: p.premise, km: km),
    ]..sort((a, b) => a.km.compareTo(b.km));
    return ranked.take(nearbyShopCount).toList();
  }

  /// Saves the user's standing price for a food: [priceRm] for [unitGrams]
  /// grams as logged (FR-COST-7, 8).
  Future<void> setPersonalPrice(
    String foodId, {
    required double priceRm,
    required double unitGrams,
  }) => into(priceOverrides).insertOnConflictUpdate(
    PriceOverridesCompanion.insert(
      foodId: foodId,
      priceRm: priceRm,
      unitGrams: unitGrams,
      deleted: const Value(false),
      updatedAt: Value(clock.now()),
    ),
  );

  /// The cost columns for [rawGrams] of [food] at today's prices.
  MealEntriesCompanion costColumns(
    PriceBook book,
    Food food, {
    required double grams,
    required bool cooked,
  }) {
    final quote = book.quoteFor(food);
    final raw = rawGrams(
      grams: grams,
      cooked: cooked,
      cookedYieldFactor: food.cookedYieldFactor,
    );
    return MealEntriesCompanion(
      costRm: Value(quote == null ? null : roundSen(quote.costFor(raw))),
      priceLevel: Value(quote?.level),
      priceDate: Value(quote?.date),
      costMethod: const Value(CostMethod.ingredients),
      mealPaymentId: const Value(null),
    );
  }

  /// Sets one entry's cost by hand (FR-COST-8, per entry). With [remember],
  /// the same price per gram becomes the food's standing price.
  Future<void> setEntryPrice(
    MealEntry entry, {
    required double priceRm,
    bool remember = false,
  }) => transaction(() async {
    await (update(mealEntries)..where((e) => e.id.equals(entry.id))).write(
      MealEntriesCompanion(
        costRm: Value(priceRm),
        priceLevel: const Value(PriceLevel.personal),
        priceDate: Value(isoDay(clock.now())),
        costMethod: const Value(CostMethod.ingredients),
        mealPaymentId: const Value(null),
        updatedAt: Value(clock.now()),
      ),
    );
    if (remember && entry.foodId != null) {
      final food = await foodById(entry.foodId!);
      final raw = food == null
          ? entry.grams
          : rawGrams(
              grams: entry.grams,
              cooked: entry.isCooked,
              cookedYieldFactor: food.cookedYieldFactor,
            );
      await setPersonalPrice(entry.foodId!, priceRm: priceRm, unitGrams: raw);
    }
  });

  /// The price paid for a meal eaten out, if any (FR-COST-13).
  Future<MealPayment?> paymentFor(String day, MealSlot slot) =>
      (select(mealPayments)
            ..where(
              (p) =>
                  p.date.equals(day) &
                  p.slot.equalsValue(slot) &
                  p.deleted.equals(false),
            )
            ..limit(1))
          .getSingleOrNull();

  Stream<List<MealPayment>> watchPaymentsBetween(String from, String to) =>
      (select(mealPayments)..where(
            (p) => p.date.isBetweenValues(from, to) & p.deleted.equals(false),
          ))
          .watch();

  /// Sets what was paid for a meal eaten out and splits it across the
  /// meal's items by calories (FR-COST-13, 14). Items logged later join
  /// the split. The meal must have items: log a food or snap the meal
  /// first.
  Future<void> setMealPrice(String day, MealSlot slot, double priceRm) =>
      transaction(() async {
        if ((await _slotEntries(day, slot)).isEmpty) {
          throw StateError('No items in $day ${slot.name} to share a price');
        }
        final existing = await paymentFor(day, slot);
        if (existing == null) {
          await into(mealPayments).insert(
            MealPaymentsCompanion.insert(
              date: day,
              slot: slot,
              priceRm: priceRm,
            ),
          );
        } else {
          await (update(
            mealPayments,
          )..where((p) => p.id.equals(existing.id))).write(
            MealPaymentsCompanion(
              priceRm: Value(priceRm),
              updatedAt: Value(clock.now()),
            ),
          );
        }
        await refreshSlotCosts(day, slot);
      });

  /// Goes back to costing a meal from its items at today's prices.
  Future<void> removeMealPrice(String day, MealSlot slot) => transaction(
    () async {
      final payment = await paymentFor(day, slot);
      if (payment == null) return;
      await (update(mealPayments)..where((p) => p.id.equals(payment.id))).write(
        MealPaymentsCompanion(
          deleted: const Value(true),
          updatedAt: Value(clock.now()),
        ),
      );
      final book = await loadPriceBook();
      for (final e in await _slotEntries(day, slot)) {
        final food = e.foodId == null ? null : await foodById(e.foodId!);
        if (food == null) continue;
        await (update(mealEntries)..where((x) => x.id.equals(e.id))).write(
          costColumns(
            book,
            food,
            grams: e.grams,
            cooked: e.isCooked,
          ).copyWith(updatedAt: Value(clock.now())),
        );
      }
    },
  );

  /// Re-splits a meal's price paid after its items change. Does nothing for
  /// meals costed from their items.
  Future<void> refreshSlotCosts(String day, MealSlot slot) async {
    final payment = await paymentFor(day, slot);
    if (payment == null) return;
    final entries = await _slotEntries(day, slot);
    final shares = splitByCalories(payment.priceRm, [
      for (final e in entries) e.kcal,
    ]);
    for (final (i, e) in entries.indexed) {
      await (update(mealEntries)..where((x) => x.id.equals(e.id))).write(
        MealEntriesCompanion(
          updatedAt: Value(clock.now()),
          costRm: Value(shares[i]),
          priceLevel: const Value(PriceLevel.mealPrice),
          priceDate: Value(payment.date),
          costMethod: const Value(CostMethod.mealPrice),
          mealPaymentId: Value(payment.id),
        ),
      );
    }
  }

  /// Call after items leave a meal. A meal with no items left loses its
  /// price paid.
  Future<void> refreshAfterItemsLeft(String day, MealSlot slot) async {
    final entries = await _slotEntries(day, slot);
    if (entries.isEmpty) {
      await removeMealPrice(day, slot);
    } else {
      await refreshSlotCosts(day, slot);
    }
  }

  Future<List<MealEntry>> _slotEntries(String day, MealSlot slot) =>
      (select(mealEntries)
            ..where(
              (e) =>
                  e.date.equals(day) &
                  e.slot.equalsValue(slot) &
                  e.deleted.equals(false),
            )
            ..orderBy([(e) => OrderingTerm.asc(e.createdAt)]))
          .get();
}

/// Rounds to whole sen.
double roundSen(double rm) => (rm * 100).roundToDouble() / 100;
