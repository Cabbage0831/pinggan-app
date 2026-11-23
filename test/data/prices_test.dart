import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pinggan_app/data/database.dart';
import 'package:pinggan_app/data/food_queries.dart';
import 'package:pinggan_app/data/price_queries.dart';
import 'package:pinggan_app/data/prices/price_sync.dart';
import 'package:pinggan_app/data/queries.dart';
import 'package:pinggan_app/data/seed/bundled_foods.dart';
import 'package:pinggan_app/domain/pricing.dart';

import '../support/fake_prices.dart';

void main() {
  late AppDatabase db;
  late FakePriceServer server;
  const day = '2026-11-20';
  final now = DateTime(2026, 11, 20, 8);
  const eggs = 'usda:171287'; // 88% edible, 1,875 g per tray of 30
  const tuna = 'usda:173709'; // no PriceCatcher item

  Future<void> saveProfile({int? premise}) => db.saveOnboarding(
    profile: ProfilesCompanion.insert(
      sex: Sex.male,
      birthYear: 2002,
      heightCm: 178,
      activityLevel: ActivityLevel.onFeetSome,
      trainingDaysPerWeek: 4,
      state: 'Selangor',
      district: 'Petaling',
      favouritePremiseCode: Value(premise),
    ),
    goal: GoalsCompanion.insert(
      type: GoalType.cut,
      rateKgPerWeek: 0.5,
      kcalTarget: 2500,
      proteinG: 160,
      carbG: 300,
      fatG: 70,
      startDate: day,
    ),
    weight: BodyMetricsCompanion.insert(date: day, weightKg: 80),
  );

  Future<PriceSyncResult> sync({DateTime? at, bool force = false}) => PriceSync(
    db,
    server.client,
  ).refresh(state: 'Selangor', now: at ?? now, force: force);

  Future<Food> food(String id) async => (await db.foodById(id))!;

  setUp(() async {
    db = AppDatabase(NativeDatabase.memory());
    await importBundledFoods(
      db,
      jsonDecode(File('assets/data/starter_foods.json').readAsStringSync())
          as Map<String, dynamic>,
    );
    await saveProfile();
    server = FakePriceServer();
  });
  tearDown(() => db.close());

  group('price download', () {
    test('loads the state and national files', () async {
      expect(await sync(), PriceSyncResult.updated);
      final snaps = await db.select(db.priceSnapshots).get();
      expect(
        {for (final s in snaps) (s.level, s.areaKey): s.medianRm},
        {
          (SnapshotLevel.national, 'MY'): 14.80,
          (SnapshotLevel.state, 'Selangor'): 14.50,
          (SnapshotLevel.district, 'Petaling'): 14.19,
          (SnapshotLevel.premise, '10203'): 13.90,
        },
      );
      final shop = await db.select(db.pcPremises).getSingle();
      expect(shop.premise, 'ECONSAVE KOTA KEMUNING');
      expect(shop.district, 'Petaling');
    });

    test('checks again only when due, and skips unchanged files', () async {
      await sync();
      expect(
        await sync(at: now.add(const Duration(hours: 2))),
        PriceSyncResult.notDue,
      );
      server.requests.clear();
      expect(
        await sync(at: now.add(const Duration(days: 1))),
        PriceSyncResult.upToDate,
      );
      expect(server.requests, ['manifest.json']); // answered 304
    });

    test('a new state downloads straight away', () async {
      await sync();
      server.requests.clear();
      final result = await PriceSync(
        db,
        server.client,
      ).refresh(state: 'Johor', now: now);
      expect(result, PriceSyncResult.updated);
      // No Johor file here: national prices only, Selangor's are gone.
      final snaps = await db.select(db.priceSnapshots).get();
      expect(snaps.map((s) => s.level), [SnapshotLevel.national]);
    });

    test('a favourite shop in another state brings its prices only', () async {
      await sync();
      server.requests.clear();
      final result = await PriceSync(db, server.client).refresh(
        state: 'Selangor',
        shopState: 'W.P. Kuala Lumpur',
        now: now.add(const Duration(hours: 1)),
      );
      // Due straight away: the shop's state changed.
      expect(result, PriceSyncResult.updated);
      expect(server.requests, containsAll(['kl.json', 'selangor.json']));
      final snaps = await db.select(db.priceSnapshots).get();
      expect(
        {for (final s in snaps) (s.level, s.areaKey): s.medianRm},
        {
          (SnapshotLevel.national, 'MY'): 14.80,
          (SnapshotLevel.state, 'Selangor'): 14.50,
          (SnapshotLevel.district, 'Petaling'): 14.19,
          (SnapshotLevel.premise, '10203'): 13.90,
          // KL's state and district medians are left out.
          (SnapshotLevel.premise, '17764'): 16.90,
        },
      );
      final shops = await db.select(db.pcPremises).get();
      expect(
        {for (final s in shops) s.premiseCode: s.state},
        {10203: 'Selangor', 17764: 'W.P. Kuala Lumpur'},
      );

      // The favourite shop's prices are used, as any favourite's are.
      await (db.update(db.profiles)..where((p) => p.id.equals(1))).write(
        const ProfilesCompanion(favouritePremiseCode: Value(17764)),
      );
      final quote = (await db.loadPriceBook(today: now))
          .quoteFor(await food(eggs))!;
      expect(
        (quote.level, quote.rm, quote.area),
        (PriceLevel.premise, 16.90, 'JAYA GROCER ( PEARL SHOPPING GALERY )'),
      );
    });

    test('a failed download keeps the prices already on the phone', () async {
      await sync();
      server.failWith = 500;
      expect(await sync(force: true), PriceSyncResult.failed);
      expect(await db.select(db.priceSnapshots).get(), hasLength(4));
    });

    test('a file that does not match the manifest is rejected', () async {
      await sync();
      server = FakePriceServer(
        generatedAt: '2026-11-20T21:10:00+00:00',
        nationalItems: {'$eggItem': stats(99, '2026-11-20')},
      )..corrupt = true;
      expect(await sync(force: true), PriceSyncResult.failed);
      final national = await (db.select(
        db.priceSnapshots,
      )..where((s) => s.level.equalsValue(SnapshotLevel.national))).getSingle();
      expect(national.medianRm, 14.80);
    });
  });

  group('price order (FR-COST-3)', () {
    test('district median, with edible share and unit', () async {
      await sync();
      final q = (await db.loadPriceBook(today: now))
          .quoteFor(await food(eggs))!;
      expect(q.level, PriceLevel.district);
      expect(q.area, 'Petaling');
      expect(q.unitLabel, '30 eggs');
      expect(q.date, '2026-11-19');
      // 50 g eaten = 50 ÷ 0.88 g bought, of a 1,875 g tray at RM 14.19.
      expect(q.costFor(50), closeTo(50 / 0.88 / 1875 * 14.19, 1e-9));
    });

    test(
      'a favourite shop comes first while its price is 7 days old or less',
      () async {
        await saveProfile(premise: 10203);
        await sync();
        final egg = await food(eggs);
        final fresh = (await db.loadPriceBook(today: now)).quoteFor(egg)!;
        expect(fresh.level, PriceLevel.premise);
        expect(fresh.area, 'ECONSAVE KOTA KEMUNING');
        expect(fresh.rm, 13.90);

        final later = DateTime(2026, 11, 25); // shop price from 18 Nov
        expect(
          (await db.loadPriceBook(today: later)).quoteFor(egg)!.level,
          PriceLevel.district,
        );
      },
    );

    test('state, then national, when the area has no median', () async {
      server = FakePriceServer(
        selangorItems: {
          '$eggItem': {
            'state': stats(14.50, '2026-11-19'),
            'districts': <String, Object?>{},
            'premises': <String, Object?>{},
          },
        },
      );
      await sync();
      final egg = await food(eggs);
      expect(
        (await db.loadPriceBook(today: now)).quoteFor(egg)!.level,
        PriceLevel.state,
      );

      server = FakePriceServer(
        generatedAt: 'later',
        selangorItems: {
          '$eggItem': {
            'state': null, // fewer than 3 prices
            'districts': <String, Object?>{},
            'premises': <String, Object?>{},
          },
        },
      );
      await sync(force: true);
      final q = (await db.loadPriceBook(today: now)).quoteFor(egg)!;
      expect(q.level, PriceLevel.national);
      expect(q.rm, 14.80);
    });

    test('the user\'s own price beats PriceCatcher, per gram logged', () async {
      await sync();
      await db.setPersonalPrice(eggs, priceRm: 12, unitGrams: 1500);
      final q = (await db.loadPriceBook(today: now))
          .quoteFor(await food(eggs))!;
      expect(q.level, PriceLevel.personal);
      expect(q.costFor(150), closeTo(1.20, 1e-9)); // no edible share
    });

    test(
      'no PriceCatcher item and no own price: no price (FR-COST-7)',
      () async {
        await sync();
        expect(
          (await db.loadPriceBook(today: now)).quoteFor(await food(tuna)),
          isNull,
        );
      },
    );
  });

  group('logged costs', () {
    test('an entry saves its cost, level and price date', () async {
      await sync();
      await db.logFood(
        food: await food(eggs),
        day: day,
        slot: MealSlot.breakfast,
        grams: 50,
      );
      final e = (await db.watchEntriesForDay(day).first).single;
      expect(e.costRm, 0.43);
      expect(e.priceLevel, PriceLevel.district);
      expect(e.priceDate, '2026-11-19');
    });

    test('an unpriced food is logged without a cost', () async {
      await db.logFood(
        food: await food(tuna),
        day: day,
        slot: MealSlot.lunch,
        grams: 100,
      );
      final e = (await db.watchEntriesForDay(day).first).single;
      expect(e.costRm, isNull);
      expect(e.priceLevel, isNull);
    });

    test('a price set by hand scales when the amount changes', () async {
      await db.logFood(
        food: await food(tuna),
        day: day,
        slot: MealSlot.lunch,
        grams: 100,
      );
      var e = (await db.watchEntriesForDay(day).first).single;
      await db.setEntryPrice(e, priceRm: 3, remember: true);
      e = (await db.watchEntriesForDay(day).first).single;
      expect(e.costRm, 3);
      expect(e.priceLevel, PriceLevel.personal);

      await db.updateEntryAmount(e, grams: 150, cooked: false);
      e = (await db.watchEntriesForDay(day).first).single;
      expect(e.costRm, closeTo(4.5, 1e-9));

      // Remembered: RM 3 per 100 g from now on.
      final override = (await db.priceOverrideFor(tuna))!;
      expect(override.priceRm / override.unitGrams * 100, closeTo(3, 1e-9));
    });
  });

  group('ate out (FR-COST-13, 14)', () {
    Future<List<MealEntry>> lunch() async =>
        (await db.watchEntriesForDay(day).first)
            .where((e) => e.slot == MealSlot.lunch)
            .toList();

    test(
      'the price paid is split by calories, and kept as items change',
      () async {
        await sync();
        final rice = (await db.searchFoods('rice')).first;
        final chicken = await food('usda:171077');
        await db.logFood(
          food: rice,
          day: day,
          slot: MealSlot.lunch,
          grams: 250,
        );
        await db.logFood(
          food: chicken,
          day: day,
          slot: MealSlot.lunch,
          grams: 150,
        );
        await db.setMealPrice(day, MealSlot.lunch, 12);

        var items = await lunch();
        final kcals = items.map((e) => e.kcal).toList();
        final total = kcals.reduce((a, b) => a + b);
        expect(
          items.map((e) => e.costMethod),
          everyElement(CostMethod.mealPrice),
        );
        expect(
          items.map((e) => e.priceLevel),
          everyElement(PriceLevel.mealPrice),
        );
        expect(items.fold(0.0, (a, e) => a + e.costRm!), closeTo(12, 1e-9));
        expect(items[1].costRm, closeTo(12 * kcals[1] / total, 0.01));

        // A third item joins the split; the total stays what was paid.
        await db.logFood(
          food: await food(eggs),
          day: day,
          slot: MealSlot.lunch,
          grams: 50,
        );
        items = await lunch();
        expect(items, hasLength(3));
        expect(items.fold(0.0, (a, e) => a + e.costRm!), closeTo(12, 1e-9));

        await db.deleteEntries([items.first.id]);
        items = await lunch();
        expect(items.fold(0.0, (a, e) => a + e.costRm!), closeTo(12, 1e-9));

        // Back to item prices.
        await db.removeMealPrice(day, MealSlot.lunch);
        items = await lunch();
        expect(
          items.map((e) => e.costMethod),
          everyElement(CostMethod.ingredients),
        );
        expect(items.last.costRm, 0.43); // the egg, at the district median
      },
    );

    test('a price paid before logging counts in the day\'s spend', () async {
      await db.setMealPrice(day, MealSlot.dinner, 9);
      final payments = await db.watchPaymentsBetween(day, day).first;
      final spend = spendOf(await db.watchEntriesForDay(day).first, payments);
      expect(spend.rm, 9);
      expect(spend.per10gProtein, isNull);
    });
  });

  test(
    'spend counts priced items and their protein only (FR-COST-10)',
    () async {
      await sync();
      await db.logFood(
        food: await food(eggs),
        day: day,
        slot: MealSlot.breakfast,
        grams: 100,
      );
      await db.logFood(
        food: await food(tuna),
        day: day,
        slot: MealSlot.breakfast,
        grams: 100,
      );
      final entries = await db.watchEntriesForDay(day).first;
      final spend = spendOf(entries, const []);
      final egg = entries.firstWhere((e) => e.foodId == eggs);
      expect(spend.rm, egg.costRm);
      expect(spend.pricedProteinG, egg.proteinG);
      expect(spend.unpriced, 1);
      expect(
        spend.per10gProtein,
        closeTo(egg.costRm! / egg.proteinG * 10, 1e-9),
      );
      expect(isoDay(now), day);
    },
  );
}
