import 'package:drift/drift.dart' show Value, driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pinggan_app/data/database.dart';
import 'package:pinggan_app/data/price_queries.dart';
import 'package:pinggan_app/data/progress_queries.dart';
import 'package:pinggan_app/data/queries.dart';
import 'package:pinggan_app/data/settings_queries.dart';
import 'package:pinggan_app/domain/splits.dart';

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  late AppDatabase db;
  final today = isoDay(DateTime.now());

  GoalsCompanion goal(int kcal, String start) => GoalsCompanion.insert(
    type: GoalType.cut,
    rateKgPerWeek: 0.5,
    kcalTarget: kcal,
    proteinG: 150,
    carbG: 250,
    fatG: 70,
    startDate: start,
  );

  setUp(() async {
    db = AppDatabase(NativeDatabase.memory());
    await db.saveOnboarding(
      profile: ProfilesCompanion.insert(
        sex: Sex.female,
        birthYear: 1998,
        heightCm: 160,
        activityLevel: ActivityLevel.onFeetSome,
        trainingDaysPerWeek: 3,
        state: 'Selangor',
        district: 'Petaling',
        favouritePremiseCode: const Value(42),
      ),
      goal: goal(1800, '2026-10-01'),
      weight: BodyMetricsCompanion.insert(date: '2026-10-01', weightKg: 60),
    );
  });
  tearDown(() => db.close());

  Future<Profile> profile() => db.watchProfile().first.then((p) => p!);

  test('theme: System until changed, saved as light or dark', () async {
    expect(await db.readThemeChoice(), ThemeChoice.system);
    expect(await db.readMeta(themeKey), isNull);
    for (final c in [ThemeChoice.dark, ThemeChoice.light]) {
      await db.saveThemeChoice(c);
      expect(await db.watchThemeChoice().first, c);
    }
    expect(await db.readMeta(themeKey), 'light');
    await db.saveThemeChoice(ThemeChoice.system);
    expect(await db.readMeta(themeKey), isNull);
  });

  test('an unknown theme value follows the phone', () {
    for (final v in [null, '', 'sepia', 'Dark']) {
      expect(parseThemeChoice(v), ThemeChoice.system, reason: '$v');
    }
    for (final c in ThemeChoice.values) {
      expect(parseThemeChoice(themeChoiceValue(c)), c);
    }
  });

  test('Reduce Motion: off (follow the phone) until turned on', () async {
    expect(await db.readReduceMotion(), isFalse);
    await db.saveReduceMotion(on: true);
    expect(await db.watchReduceMotion().first, isTrue);
    expect(await db.readMeta(reduceMotionKey), 'on');
    await db.saveReduceMotion(on: false);
    expect(await db.readMeta(reduceMotionKey), isNull);
    for (final v in [null, '', 'off', 'On']) {
      expect(parseReduceMotion(v), isFalse, reason: '$v');
    }
  });

  test('sets range: 10–20 until saved', () async {
    expect(await db.watchSetsRange().first, defaultSetsRange);
    await db.saveSetsRange((low: 12, high: 18));
    expect(await db.watchSetsRange().first, (low: 12, high: 18));
    await db.saveSetsRange(defaultSetsRange);
    expect(await db.readMeta(setsRangeKey), isNull);
    expect(parseSetsRange('20-10'), defaultSetsRange);
    expect(parseSetsRange('junk'), defaultSetsRange);
  });

  test('budget and area', () async {
    await db.saveBudget(150);
    expect((await profile()).weeklyBudgetRm, 150);
    await db.saveBudget(null);
    expect((await profile()).weeklyBudgetRm, isNull);

    // The favourite shop stays when the area changes: its prices come
    // from its own state.
    await db.saveArea('W.P. Kuala Lumpur', 'Cheras');
    final p = await profile();
    expect((p.state, p.favouritePremiseCode), ('W.P. Kuala Lumpur', 42));
  });

  test('an own shop stands in for a PriceCatcher shop', () async {
    await db.saveFavouriteShop(17764, ownName: '  Jaya Grocer BMC Mall ');
    expect((await profile()).favouritePremiseCode, 17764);
    expect(await db.watchOwnShopName().first, 'Jaya Grocer BMC Mall');
    // Picking a listed shop, or none, drops the name.
    await db.saveFavouriteShop(10203);
    expect(await db.watchOwnShopName().first, isNull);
    await db.saveFavouriteShop(17764, ownName: 'Jaya Grocer BMC Mall');
    await db.saveFavouriteShop(null, ownName: 'Jaya Grocer BMC Mall');
    expect(await db.watchOwnShopName().first, isNull);
  });

  test('a removed personal price can be set again', () async {
    final food = await db
        .into(db.foods)
        .insertReturning(
          FoodsCompanion.insert(
            name: 'Eggs',
            source: FoodSource.custom,
            kind: FoodKind.ingredient,
            kcal100g: 143,
            protein100g: 12.6,
            carb100g: 0.7,
            fat100g: 9.5,
          ),
        );
    expect(await db.watchMyFoodsCount().first, 1);
    await db.setPersonalPrice(food.id, priceRm: 14, unitGrams: 1800);
    expect(await db.watchPersonalPrices().first, hasLength(1));
    await db.removePersonalPrice(food.id);
    expect(await db.watchPersonalPrices().first, isEmpty);
    expect((await db.loadPriceBook()).overrides, isEmpty);
    await db.setPersonalPrice(food.id, priceRm: 15, unitGrams: 1800);
    expect((await db.loadPriceBook()).overrides[food.id]!.priceRm, 15);
  });

  test(
    'editing the goal: a new goal from today, then replaced today',
    () async {
      await db.saveProfileAndGoal(
        profile: const ProfilesCompanion(
          heightCm: Value(161),
          state: Value('Selangor'),
          district: Value('Petaling'),
        ),
        goal: goal(1700, today),
        weightKg: 59,
      );
      await db.saveProfileAndGoal(
        profile: const ProfilesCompanion(
          state: Value('Selangor'),
          district: Value('Petaling'),
        ),
        goal: goal(1650, today),
        weightKg: 58.8,
      );
      final goals = await db.select(db.goals).get();
      expect(goals.map((g) => (g.startDate, g.kcalTarget)), [
        ('2026-10-01', 1800),
        (today, 1650),
      ]);
      expect((await db.watchActiveGoal().first)!.kcalTarget, 1650);
      final p = await profile();
      expect((p.heightCm, p.favouritePremiseCode), (161.0, 42));
      final w = await db.watchWeightsBetween(today, today).first;
      expect(w.single.weightKg, 58.8);
    },
  );

  test('a reminder with no slot is saved once', () async {
    for (final on in [true, false, true]) {
      await db.saveReminder(
        ReminderKind.workout,
        null,
        minuteOfDay: 1080,
        enabled: on,
      );
    }
    await db.saveReminder(
      ReminderKind.meal,
      MealSlot.lunch,
      minuteOfDay: 750,
      enabled: true,
    );
    final rows = await db.watchReminders().first;
    expect(rows.map((r) => (r.kind, r.slot, r.enabled)), [
      (ReminderKind.workout, null, true),
      (ReminderKind.meal, MealSlot.lunch, true),
    ]);
  });

  test('a reminder keeps one row for each weekday that differs', () async {
    Future<void> save(int? weekday, int minute, {bool on = true}) =>
        db.saveReminder(
          ReminderKind.workout,
          null,
          weekday: weekday,
          minuteOfDay: minute,
          enabled: on,
        );
    Future<Set<(int?, int?, bool)>> rows() async => {
      for (final r in await db.watchReminders().first)
        (r.weekday, r.minuteOfDay, r.enabled),
    };
    await save(null, 1080);
    await save(1, 600);
    await save(3, 660);
    await save(1, 540);
    await save(null, 1020, on: false);
    expect(await rows(), {(null, 1020, false), (1, 540, true), (3, 660, true)});
    await db.clearReminderDay(ReminderKind.workout, 1);
    expect(await rows(), {(null, 1020, false), (3, 660, true)});
    await expectLater(save(8, 600), throwsA(isA<Exception>()));
  });

  test('the last weigh-in day can\'t be turned off (BUG-077)', () async {
    Future<Set<int?>> off() async => {
      for (final r in await db.watchReminders().first)
        if (!r.enabled) r.weekday,
    };
    // All at once, as fast taps are.
    await Future.wait([
      for (var w = 1; w <= 7; w++) db.turnOffWeighInDay(w, minuteOfDay: 450),
    ]);
    expect(await off(), {1, 2, 3, 4, 5, 6});
    // One that's off already doesn't count against itself.
    await db.turnOffWeighInDay(6, minuteOfDay: 450);
    await db.clearReminderDay(ReminderKind.weighIn, 1);
    await db.turnOffWeighInDay(7, minuteOfDay: 450);
    expect(await off(), {2, 3, 4, 5, 6, 7});
  });
}
