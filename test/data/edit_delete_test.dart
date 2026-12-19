import 'package:drift/drift.dart' show Value, driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pinggan_app/data/database.dart';
import 'package:pinggan_app/data/food_queries.dart';
import 'package:pinggan_app/data/price_queries.dart';
import 'package:pinggan_app/data/progress_queries.dart';
import 'package:pinggan_app/data/session_queries.dart';
import 'package:pinggan_app/data/settings_queries.dart';
import 'package:pinggan_app/domain/nutrition.dart';

/// Editing and deleting single items: moving food between meals and days,
/// weigh-ins, finished workouts and the user's own foods.
void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  late AppDatabase db;
  late Food rice;

  setUp(() async {
    db = AppDatabase(NativeDatabase.memory());
    rice = await db
        .into(db.foods)
        .insertReturning(
          FoodsCompanion.insert(
            id: const Value('rice'),
            name: 'Rice, white, cooked',
            source: FoodSource.usda,
            kind: FoodKind.ingredient,
            kcal100g: 130,
            protein100g: 2.7,
            carb100g: 28,
            fat100g: 0.3,
          ),
        );
  });
  tearDown(() => db.close());

  Future<List<MealEntry>> entries(String day) =>
      db.watchEntriesForDay(day).first;

  group('moving food', () {
    test('to another meal and day', () async {
      await db.logFood(
        food: rice,
        day: '2026-11-27',
        slot: MealSlot.dinner,
        grams: 200,
      );
      final e = (await entries('2026-11-27')).single;

      await db.moveEntries([e.id], day: '2026-11-28', slot: MealSlot.lunch);

      expect(await entries('2026-11-27'), isEmpty);
      final moved = (await entries('2026-11-28')).single;
      expect(moved.slot, MealSlot.lunch);
      expect(moved.kcal, e.kcal);
    });

    test('out of a meal with a price paid takes its own cost again', () async {
      for (final g in [200.0, 100.0]) {
        await db.logFood(
          food: rice,
          day: '2026-11-27',
          slot: MealSlot.dinner,
          grams: g,
        );
      }
      await db.setMealPrice('2026-11-27', MealSlot.dinner, 9);
      final [big, small] = (await entries('2026-11-27'))
        ..sort((a, b) => b.grams.compareTo(a.grams));
      expect(big.costRm! + small.costRm!, closeTo(9, 0.01));

      await db.moveEntries([small.id], day: '2026-11-27', slot: MealSlot.lunch);

      final after = await entries('2026-11-27');
      final stayed = after.firstWhere((e) => e.id == big.id);
      final moved = after.firstWhere((e) => e.id == small.id);
      // The price paid now belongs to what's left in dinner.
      expect(stayed.costRm, closeTo(9, 0.01));
      // The moved food has no price paid; no prices are downloaded here.
      expect(moved.mealPaymentId, isNull);
      expect(moved.costRm, isNull);
    });

    test('moving every item out of a meal drops its price paid', () async {
      for (final g in [200.0, 100.0]) {
        await db.logFood(
          food: rice,
          day: '2026-11-27',
          slot: MealSlot.dinner,
          grams: g,
        );
      }
      await db.setMealPrice('2026-11-27', MealSlot.dinner, 9);
      final [big, small] = (await entries('2026-11-27'))
        ..sort((a, b) => b.grams.compareTo(a.grams));

      await db.moveEntries(
        [big.id, small.id],
        day: '2026-11-27',
        slot: MealSlot.lunch,
      );

      expect(await db.paymentFor('2026-11-27', MealSlot.dinner), isNull);
      expect(await db.paymentFor('2026-11-27', MealSlot.lunch), isNull);
    });
  });

  group('weigh-ins', () {
    Future<BodyMetric> weighIn(String date, double kg) async {
      await db.saveWeight(date: date, kg: kg);
      return (await db.weightOn(date))!;
    }

    test('change the kg, then the date', () async {
      final w = await weighIn('2026-11-20', 80);
      await db.updateWeight(w.id, date: '2026-11-20', kg: 79.5);
      expect((await db.weightOn('2026-11-20'))!.weightKg, 79.5);

      await db.updateWeight(w.id, date: '2026-11-21', kg: 79.5);
      expect(await db.weightOn('2026-11-20'), isNull);
      expect((await db.weightOn('2026-11-21'))!.weightKg, 79.5);
    });

    test('moved onto a day that has one, it replaces it', () async {
      final a = await weighIn('2026-11-20', 80);
      await weighIn('2026-11-21', 81);

      await db.updateWeight(a.id, date: '2026-11-21', kg: 80);

      final all = await db.watchAllWeights().first;
      expect(all.map((w) => (w.date, w.weightKg)), [('2026-11-21', 80.0)]);
    });

    test('moved onto a day whose weigh-in was deleted', () async {
      final a = await weighIn('2026-11-20', 80);
      final b = await weighIn('2026-11-21', 81);
      await db.deleteWeight(b.id);

      await db.updateWeight(a.id, date: '2026-11-21', kg: 80);

      final all = await db.watchAllWeights().first;
      expect(all.map((w) => (w.date, w.weightKg)), [('2026-11-21', 80.0)]);
    });

    test('delete one; the list is newest first', () async {
      await weighIn('2026-11-19', 80.4);
      final b = await weighIn('2026-11-20', 80.2);
      await weighIn('2026-11-21', 80);
      await db.deleteWeight(b.id);
      final all = await db.watchAllWeights().first;
      expect(all.map((w) => w.date), ['2026-11-21', '2026-11-19']);
    });
  });

  test('a deleted finished workout leaves the history and 1RM', () async {
    final s = await db
        .into(db.workoutSessions)
        .insertReturning(
          WorkoutSessionsCompanion.insert(
            date: '2026-11-27',
            startedAt: DateTime(2026, 11, 27, 7),
            finishedAt: Value(DateTime(2026, 11, 27, 8)),
          ),
        );
    await db.customStatement(
      "INSERT INTO exercises (id, name, primary_muscle, equipment, "
      "updated_at) VALUES ('ex:bench', 'Bench press', 'chest', 'barbell', 0)",
    );
    await db
        .into(db.setLogs)
        .insert(
          SetLogsCompanion.insert(
            sessionId: s.id,
            exerciseId: 'ex:bench',
            setNo: 1,
            reps: 8,
            loadKg: 80,
          ),
        );
    expect(await db.watchWorkoutHistory().first, hasLength(1));

    await db.discardSession(s.id);

    expect(await db.watchWorkoutHistory().first, isEmpty);
    expect(await db.watchSetsSince('2026-11-01').first, isEmpty);
  });

  test('deleting my food keeps meals logged with it', () async {
    final bar = await db.addLabelFood(
      name: 'Test bar',
      values: const Per100g(kcal: 400, proteinG: 20, carbG: 50, fatG: 13),
      packGrams: 100,
      priceRm: 5,
    );
    await db.logFood(
      food: bar,
      day: '2026-11-27',
      slot: MealSlot.snack,
      grams: 30,
    );
    expect(await db.watchMyFoodsCount().first, 1);
    expect(await db.priceOverrideFor(bar.id), isNotNull);

    await db.deleteMyFood(bar.id);

    expect(await db.watchMyFoodsCount().first, 0);
    expect(await db.searchFoods('test bar'), isEmpty);
    expect(await db.priceOverrideFor(bar.id), isNull);
    final logged = (await entries('2026-11-27')).single;
    expect(logged.kcal, closeTo(120, 1e-9));
  });

  test('only the user\'s own foods can be deleted that way', () async {
    await db.deleteMyFood(rice.id);
    expect(await db.searchFoods('rice'), isNotEmpty);
  });
}
