import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pinggan_app/data/database.dart';

void main() {
  late AppDatabase db;

  setUp(() => db = AppDatabase(NativeDatabase.memory()));
  tearDown(() => db.close());

  Future<String> insertChickenBreast() async {
    const id = 'usda:test-chicken-breast';
    await db
        .into(db.foods)
        .insert(
          FoodsCompanion.insert(
            id: const Value(id),
            name: 'Chicken breast',
            source: FoodSource.usda,
            kind: FoodKind.ingredient,
            kcal100g: 120,
            protein100g: 22.5,
            carb100g: 0,
            fat100g: 2.6,
          ),
        );
    return id;
  }

  MealEntriesCompanion entry({
    Value<String?> foodId = const Value.absent(),
    Value<String?> recipeId = const Value.absent(),
  }) => MealEntriesCompanion.insert(
    date: '2026-11-19',
    slot: MealSlot.dinner,
    name: 'Chicken breast',
    grams: 200,
    kcal: 240,
    proteinG: 45,
    carbG: 0,
    fatG: 5.2,
    foodId: foodId,
    recipeId: recipeId,
    costRm: const Value(2.80),
    priceLevel: const Value(PriceLevel.district),
  );

  test('a food added from a label keeps its brand and extras', () async {
    await db
        .into(db.foods)
        .insert(
          FoodsCompanion.insert(
            name: 'Wholemeal bread',
            brand: const Value('Gardenia'),
            source: FoodSource.custom,
            kind: FoodKind.packaged,
            kcal100g: 253,
            protein100g: 10.9,
            carb100g: 42.2,
            fat100g: 4.1,
            sugar100g: const Value(3.4),
            fibre100g: const Value(6.8),
            sodiumMg100g: const Value(390),
          ),
        );

    final food = await db.select(db.foods).getSingle();
    expect(food.id, hasLength(36));
    expect(food.brand, 'Gardenia');
    expect(food.source, FoodSource.custom);
    expect(food.sodiumMg100g, 390);
  });

  test('foreign keys are switched on', () async {
    final row = await db.customSelect('PRAGMA foreign_keys').getSingle();
    expect(row.read<int>('foreign_keys'), 1);
  });

  test(
    'a meal entry round-trips with enums, snapshot values and a new ID',
    () async {
      final foodId = await insertChickenBreast();
      await db.into(db.mealEntries).insert(entry(foodId: Value(foodId)));

      final saved = await db.select(db.mealEntries).getSingle();
      expect(saved.id, hasLength(36)); // UUID
      expect(saved.slot, MealSlot.dinner);
      expect(saved.priceLevel, PriceLevel.district);
      expect(saved.costMethod, CostMethod.ingredients);
      expect(saved.costRm, 2.80);
      expect(saved.deleted, isFalse);
    },
  );

  test('a meal entry needs exactly one of food or recipe', () async {
    final foodId = await insertChickenBreast();
    final recipeId = await db
        .into(db.recipes)
        .insert(
          RecipesCompanion.insert(
            name: 'Chicken stew',
            cookedWeightG: 900,
            servings: 3,
          ),
        )
        .then((_) async => (await db.select(db.recipes).getSingle()).id);

    await expectLater(
      db.into(db.mealEntries).insert(entry()),
      throwsA(isA<SqliteException>()),
    );
    await expectLater(
      db
          .into(db.mealEntries)
          .insert(entry(foodId: Value(foodId), recipeId: Value(recipeId))),
      throwsA(isA<SqliteException>()),
    );
  });

  test('a meal entry cannot point at a food that does not exist', () async {
    await expectLater(
      db
          .into(db.mealEntries)
          .insert(entry(foodId: const Value('no-such-food'))),
      throwsA(isA<SqliteException>()),
    );
  });

  test('the profile is a single row with id 1', () async {
    ProfilesCompanion profile(int id) => ProfilesCompanion.insert(
      id: Value(id),
      sex: Sex.male,
      birthYear: 2002,
      heightCm: 178,
      activityLevel: ActivityLevel.onFeetSome,
      trainingDaysPerWeek: 6,
      state: 'Selangor',
      district: 'Petaling',
    );

    await db.into(db.profiles).insert(profile(1));
    await expectLater(
      db.into(db.profiles).insert(profile(2)),
      throwsA(isA<SqliteException>()),
    );
  });

  test('one body weight per day', () async {
    await db
        .into(db.bodyMetrics)
        .insert(
          BodyMetricsCompanion.insert(date: '2026-11-19', weightKg: 80.5),
        );
    await expectLater(
      db
          .into(db.bodyMetrics)
          .insert(
            BodyMetricsCompanion.insert(date: '2026-11-19', weightKg: 80.4),
          ),
      throwsA(isA<SqliteException>()),
    );
  });

  test('dates must be real days written YYYY-MM-DD', () async {
    for (final bad in ['19/11/2026', '2026-02-30', '2026-1-05', '']) {
      await expectLater(
        db
            .into(db.bodyMetrics)
            .insert(BodyMetricsCompanion.insert(date: bad, weightKg: 80)),
        throwsA(isA<SqliteException>()),
        reason: bad,
      );
    }
    await db
        .into(db.bodyMetrics)
        .insert(BodyMetricsCompanion.insert(date: '2028-02-29', weightKg: 80));
  });

  group('training', () {
    late String dayId;

    setUp(() async {
      await db
          .into(db.exercises)
          .insert(
            ExercisesCompanion.insert(
              id: const Value('ex:bench_press'),
              name: 'Bench press',
              primaryMuscle: Muscle.chest,
              secondaryMuscles: const Value([Muscle.triceps, Muscle.shoulders]),
              equipment: Equipment.barbell,
            ),
          );
      await db
          .into(db.splits)
          .insert(
            SplitsCompanion.insert(
              id: const Value('ppl'),
              name: 'Push/Pull/Legs',
              weeks: const Value(6),
              deloadWeek: const Value(6),
            ),
          );
      dayId = 'push-a';
      await db
          .into(db.splitDays)
          .insert(
            SplitDaysCompanion.insert(
              id: Value(dayId),
              splitId: 'ppl',
              position: 0,
              name: 'Push A',
              weekday: const Value(DateTime.thursday),
            ),
          );
    });

    SplitExercisesCompanion bench({int repMin = 6, int repMax = 8}) =>
        SplitExercisesCompanion.insert(
          splitDayId: dayId,
          exerciseId: 'ex:bench_press',
          position: 0,
          sets: 4,
          repMin: repMin,
          repMax: repMax,
          rpe: const Value(8),
          restS: const Value(180),
        );

    test('secondary muscles round-trip as a list', () async {
      final ex = await db.select(db.exercises).getSingle();
      expect(ex.secondaryMuscles, [Muscle.triceps, Muscle.shoulders]);
    });

    test('rep range must not be upside down', () async {
      await db.into(db.splitExercises).insert(bench());
      await expectLater(
        db.into(db.splitExercises).insert(bench(repMin: 10, repMax: 8)),
        throwsA(isA<SqliteException>()),
      );
    });

    test('deleting a split deletes its days and exercises', () async {
      await db.into(db.splitExercises).insert(bench());
      await (db.delete(db.splits)..where((s) => s.id.equals('ppl'))).go();

      expect(await db.select(db.splitDays).get(), isEmpty);
      expect(await db.select(db.splitExercises).get(), isEmpty);
    });

    test('a set number is logged once per exercise per session', () async {
      await db
          .into(db.workoutSessions)
          .insert(
            WorkoutSessionsCompanion.insert(
              id: const Value('s1'),
              date: '2026-11-19',
              splitDayId: Value(dayId),
              startedAt: DateTime(2026, 11, 19, 18),
            ),
          );
      SetLogsCompanion set1(int reps) => SetLogsCompanion.insert(
        sessionId: 's1',
        exerciseId: 'ex:bench_press',
        setNo: 1,
        reps: reps,
        loadKg: 82.5,
      );

      await db.into(db.setLogs).insert(set1(8));
      await expectLater(
        db.into(db.setLogs).insert(set1(7)),
        throwsA(isA<SqliteException>()),
      );
    });
  });
}
