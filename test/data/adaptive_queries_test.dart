import 'package:clock/clock.dart';
import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pinggan_app/data/adaptive_queries.dart';
import 'package:pinggan_app/data/backup.dart';
import 'package:pinggan_app/data/database.dart';
import 'package:pinggan_app/data/fake_data.dart';
import 'package:pinggan_app/data/food_queries.dart';
import 'package:pinggan_app/data/progress_queries.dart';
import 'package:pinggan_app/data/queries.dart';
import 'package:pinggan_app/domain/adaptive.dart';
import 'package:pinggan_app/domain/nutrition.dart';
import 'package:pinggan_app/domain/targets.dart';

import '../support/seed_profile.dart';

void main() {
  const today = '2026-12-14';
  late AppDatabase db;
  setUp(() async {
    db = AppDatabase(NativeDatabase.memory());
    await seedProfile(db, day: '2026-12-01');
  });
  tearDown(() => db.close());

  const current = DayTargets(kcal: 2000, proteinG: 120, carbG: 230, fatG: 65);
  const checkIn = CheckIn(
    windowStart: '2026-11-16',
    windowEnd: '2026-12-13',
    weighIns: 14,
    completeDays: 22,
    current: current,
    next: DayTargets(kcal: 1900, proteinG: 120, carbG: 205, fatG: 65),
    estimate: CheckInEstimate(
      avgIntakeKcal: 1950,
      trendKgPerWeek: 0.1,
      trendWeightKg: 60.2,
      measuredBurnKcal: 1840,
      previousBurnKcal: 2000,
      burnKcal: 1920,
      formulaBurnKcal: 2000,
    ),
    reason: CheckInReason.stepLimit,
  );

  Future<String> goalId() async => (await db.watchActiveGoal().first)!.id;
  Future<void> record(CheckInOutcome o, {String day = today}) async =>
      db.recordCheckIn(checkIn, goalId: await goalId(), today: day, outcome: o);
  Future<int> target() async => targetsOn(
    null,
    await db.watchGoals().first,
    await db.watchCheckIns().first,
  )!.targets.kcal;

  test('accepting changes the target, undo puts it back', () async {
    await record(CheckInOutcome.accepted);
    expect(await target(), 1900);
    final row = (await db.watchCheckIns().first).single;
    expect((row.oldKcal, row.kcalTarget, row.burnKcal), (2000, 1900, 1920));
    await db.undoCheckIn(row.id);
    expect(await target(), 2000);
    // The goal itself is never touched.
    expect((await db.watchActiveGoal().first)!.kcalTarget, 2000);
  });

  test('keeping or skipping changes nothing', () async {
    await record(CheckInOutcome.kept);
    await record(CheckInOutcome.skipped, day: '2026-12-21');
    expect(await target(), 2000);
    expect((await db.watchCheckIns().first).first.kcalTarget, 2000);
  });

  test('a second answer the same day does nothing', () async {
    await record(CheckInOutcome.auto);
    await record(CheckInOutcome.kept);
    final rows = await db.watchCheckIns().first;
    expect(rows.single.outcome, CheckInOutcome.auto);
  });

  test('pause and resume', () async {
    await db.pauseAdaptive('2026-12-05', PauseReason.travel);
    await db.pauseAdaptive('2026-12-06', PauseReason.sick); // already paused
    final on = await db.watchPauses().first;
    expect(currentPause(on)!.reason, PauseReason.travel);
    await db.resumeAdaptive(today);
    final off = await db.watchPauses().first;
    expect(currentPause(off), isNull);
    expect(off.single.endDate, '2026-12-13');
    expect(resumedOn(off), today);
  });

  test('a pause ended the day it began never happened', () async {
    await db.pauseAdaptive(today, PauseReason.other);
    await db.resumeAdaptive(today);
    expect(await db.watchPauses().first, isEmpty);
  });

  test('a day\'s marks are kept side by side', () async {
    Future<DayMark> mark() async =>
        (await db.watchDayMarks(today, today).first).single;
    await db.setMealSkipped(today, MealSlot.breakfast, true);
    await db.setPartlyLogged(today, true);
    expect((await mark()).skippedBreakfast, isTrue);
    expect((await mark()).partlyLogged, isTrue);
    await db.setMealSkipped(today, MealSlot.breakfast, false);
    expect((await mark()).skippedBreakfast, isFalse);
    expect((await mark()).partlyLogged, isTrue);
  });

  test('settings: Ask Me on Monday until changed', () async {
    expect(await db.watchAdaptiveMode().first, AdaptiveMode.ask);
    expect(await db.watchCheckInDay().first, DateTime.monday);
    await db.saveAdaptiveMode(AdaptiveMode.automatic);
    await db.saveCheckInDay(DateTime.friday);
    expect(await db.watchAdaptiveMode().first, AdaptiveMode.automatic);
    expect(await db.watchCheckInDay().first, DateTime.friday);
    expect(parseCheckInDay('9'), DateTime.monday);
  });

  test('a backup brings check-ins, pauses, marks and settings back', () async {
    await record(CheckInOutcome.accepted);
    await db.pauseAdaptive(today, PauseReason.injury);
    await db.setMealSkipped(today, MealSlot.lunch, true);
    await db.saveAdaptiveMode(AdaptiveMode.off);
    final json = await db.exportBackup();

    final other = AppDatabase(NativeDatabase.memory());
    addTearDown(other.close);
    await other.restoreBackup(json);
    expect((await other.watchCheckIns().first).single.kcalTarget, 1900);
    expect((await other.watchPauses().first).single.reason, PauseReason.injury);
    final marks = await other.watchDayMarks(today, today).first;
    expect(marks.single.skippedLunch, isTrue);
    expect(await other.watchAdaptiveMode().first, AdaptiveMode.off);

    await other.deleteAllData();
    expect(await other.watchCheckIns().first, isEmpty);
    expect(await other.watchDayMarks(today, today).first, isEmpty);
  });

  test('the fake month fills only empty days and comes out whole', () async {
    await withClock(Clock.fixed(DateTime(2026, 12, 14, 10)), () async {
      final food = await db.addLabelFood(
        name: 'Granola',
        values: const Per100g(kcal: 450, proteinG: 10, carbG: 60, fatG: 18),
      );
      await db.logFood(
        food: food,
        day: '2026-12-10',
        slot: MealSlot.lunch,
        grams: 50,
      );
      await db.saveWeight(date: '2026-12-08', kg: 59.5);

      await db.addFakeMonth();
      expect(await db.watchFakeMonthOn().first, isTrue);
      const month = ('2026-11-16', today);
      final entries = await db.watchEntriesBetween(month.$1, month.$2).first;
      expect(entries.where((e) => e.date == '2026-12-10').length, 1);
      expect((await db.weightOn('2026-12-08'))!.weightKg, 59.5);
      final weights = await db.watchWeightsBetween(month.$1, month.$2).first;
      final c = workOutCheckIn(
        CheckInInput(
          today: today,
          from: month.$1,
          weighIns: [for (final w in weights) (date: w.date, kg: w.weightKg)],
          days: intakeDays(entries, const [], from: month.$1, to: today),
          body: const BodyInput(
            sex: Sex.female,
            age: 27,
            heightCm: 160,
            weightKg: 60,
            activity: ActivityLevel.onFeetSome,
            trainingDays: 3,
          ),
          goal: const GoalInput(type: GoalType.maintain, rateKgPerWeek: 0),
          current: current,
        ),
      );
      expect(c.estimate, isNotNull);
      expect((await db.watchActiveGoal().first)!.startDate, '2026-11-16');

      await record(CheckInOutcome.accepted);
      await db.removeFakeMonth();
      expect(await db.watchFakeMonthOn().first, isFalse);
      expect(
        (await db.watchEntriesBetween(month.$1, month.$2).first).single.name,
        'Granola',
      );
      expect(
        (await db.watchWeightsBetween(month.$1, month.$2).first).length,
        2,
      );
      expect(await db.watchCheckIns().first, isEmpty);
      expect((await db.watchActiveGoal().first)!.startDate, '2026-12-01');
    });
  });

  test('a goal keeps its own row when the check-in is for it', () async {
    await record(CheckInOutcome.accepted);
    await db
        .into(db.goals)
        .insert(
          GoalsCompanion.insert(
            type: GoalType.bulk,
            rateKgPerWeek: 0.25,
            kcalTarget: 2300,
            proteinG: 110,
            carbG: 300,
            fatG: 60,
            startDate: '2026-12-20',
            limitOverrideAck: const Value(false),
          ),
        );
    expect(await target(), 2300);
  });
}
