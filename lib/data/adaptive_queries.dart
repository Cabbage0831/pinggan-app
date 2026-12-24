import 'package:clock/clock.dart';
import 'package:drift/drift.dart';

import '../domain/adaptive.dart';
import 'database.dart';
import 'settings_queries.dart';

/// AppMeta key for adaptive targets: "off" or "automatic", absent for Ask
/// Me Weekly. A setting: it goes in backups.
const adaptiveModeKey = 'adaptive_targets';

/// AppMeta key for the check-in's weekday, "2" (Tuesday) to "7"; absent
/// for Monday. A setting too.
const checkInDayKey = 'check_in_day';

/// AppMeta keys for Today's notes the user closed: the automatic check-in's
/// ID, and the first empty day of the suggested pause.
const seenUpdateKey = 'check_in_note_seen';
const seenPauseNudgeKey = 'pause_nudge_seen';

/// The Adaptive Targets setting (A1).
enum AdaptiveMode { off, ask, automatic }

AdaptiveMode parseAdaptiveMode(String? v) => switch (v) {
  'off' => AdaptiveMode.off,
  'automatic' => AdaptiveMode.automatic,
  _ => AdaptiveMode.ask,
};

int parseCheckInDay(String? v) {
  final day = int.tryParse(v ?? '');
  return day != null && day >= 1 && day <= 7 ? day : DateTime.monday;
}

/// Adaptive targets (item 16): check-ins, pauses and day marks.
extension AdaptiveQueries on AppDatabase {
  Stream<AdaptiveMode> watchAdaptiveMode() =>
      watchMeta(adaptiveModeKey).map(parseAdaptiveMode);

  Future<void> saveAdaptiveMode(AdaptiveMode m) =>
      writeMeta(adaptiveModeKey, m == AdaptiveMode.ask ? null : m.name);

  Stream<int> watchCheckInDay() =>
      watchMeta(checkInDayKey).map(parseCheckInDay);

  Future<void> saveCheckInDay(int weekday) =>
      writeMeta(checkInDayKey, weekday == DateTime.monday ? null : '$weekday');

  /// Every goal, current and past.
  Stream<List<Goal>> watchGoals() =>
      (select(goals)..where((g) => g.deleted.equals(false))).watch();

  /// Every check-in, newest first.
  Stream<List<TargetAdjustment>> watchCheckIns() =>
      (select(targetAdjustments)
            ..where((a) => a.deleted.equals(false))
            ..orderBy([(a) => OrderingTerm.desc(a.date)]))
          .watch();

  Stream<List<AdaptivePause>> watchPauses() =>
      (select(adaptivePauses)..where((p) => p.deleted.equals(false))).watch();

  Stream<List<DayMark>> watchDayMarks(String from, String to) => (select(
    dayMarks,
  )..where((m) => m.date.isBetweenValues(from, to))).watch();

  /// The last day with something logged, up to [today]; null for none.
  Stream<String?> watchLastLoggedDay(String today) {
    final last = mealEntries.date.max();
    return (selectOnly(mealEntries)
          ..addColumns([last])
          ..where(
            mealEntries.deleted.equals(false) &
                mealEntries.date.isSmallerOrEqualValue(today),
          ))
        .map((r) => r.read(last))
        .watchSingle();
  }

  /// Saves what was done with a check-in. One a day for a goal: a second
  /// (a double tap, or the automatic one running twice) does nothing.
  Future<void> recordCheckIn(
    CheckIn c, {
    required String goalId,
    required String today,
    required CheckInOutcome outcome,
  }) => transaction(() async {
    final there =
        await (select(targetAdjustments)..where(
              (a) =>
                  a.goalId.equals(goalId) &
                  a.date.equals(today) &
                  a.deleted.equals(false),
            ))
            .get();
    if (there.isNotEmpty) return;
    final e = c.estimate;
    final applied =
        outcome == CheckInOutcome.accepted || outcome == CheckInOutcome.auto;
    // The row says what the targets were from then on: the same as before
    // when the check-in wasn't used.
    final next = applied ? c.next : c.current;
    await into(targetAdjustments).insert(
      TargetAdjustmentsCompanion.insert(
        goalId: goalId,
        date: today,
        outcome: outcome,
        reason: Value(c.reason),
        windowStart: c.windowStart,
        windowEnd: c.windowEnd,
        weighIns: c.weighIns,
        completeDays: c.completeDays,
        avgIntakeKcal: Value(e?.avgIntakeKcal),
        trendKgPerWeek: Value(e?.trendKgPerWeek),
        trendWeightKg: Value(e?.trendWeightKg),
        measuredBurnKcal: Value(e?.measuredBurnKcal),
        previousBurnKcal: Value(e?.previousBurnKcal),
        burnKcal: Value(e?.burnKcal),
        formulaBurnKcal: Value(e?.formulaBurnKcal),
        oldKcal: c.current.kcal,
        oldProteinG: c.current.proteinG,
        oldCarbG: c.current.carbG,
        oldFatG: c.current.fatG,
        kcalTarget: next.kcal,
        proteinG: next.proteinG,
        carbG: next.carbG,
        fatG: next.fatG,
      ),
    );
  });

  /// Goes back to the targets before check-in [id]. Its burn estimate
  /// stays, unless it looked wrong: see [burnHistory].
  Future<void> undoCheckIn(String id) =>
      (update(targetAdjustments)..where((a) => a.id.equals(id))).write(
        TargetAdjustmentsCompanion(
          outcome: const Value(CheckInOutcome.undone),
          updatedAt: Value(clock.now()),
        ),
      );

  /// Pauses adaptive targets from [from]. Does nothing while paused.
  Future<void> pauseAdaptive(String from, PauseReason reason) =>
      transaction(() async {
        if (currentPause(await _pauses()) != null) return;
        await into(adaptivePauses).insert(
          AdaptivePausesCompanion.insert(startDate: from, reason: reason),
        );
      });

  /// Ends the pause: [today] counts again. A pause that never covered a
  /// whole day is dropped.
  Future<void> resumeAdaptive(String today) => transaction(() async {
    final pause = currentPause(await _pauses());
    if (pause == null) return;
    final empty = pause.startDate.compareTo(today) >= 0;
    await (update(adaptivePauses)..where((p) => p.id.equals(pause.id))).write(
      AdaptivePausesCompanion(
        endDate: Value(empty ? pause.startDate : addDays(today, -1)),
        deleted: Value(empty),
        updatedAt: Value(clock.now()),
      ),
    );
  });

  Future<List<AdaptivePause>> _pauses() =>
      (select(adaptivePauses)..where((p) => p.deleted.equals(false))).get();

  /// Marks a main meal skipped on purpose, or not (D1).
  Future<void> setMealSkipped(String day, MealSlot slot, bool skipped) {
    final v = Value(skipped);
    return _mark(day, switch (slot) {
      MealSlot.breakfast => DayMarksCompanion(skippedBreakfast: v),
      MealSlot.lunch => DayMarksCompanion(skippedLunch: v),
      MealSlot.dinner => DayMarksCompanion(skippedDinner: v),
      _ => throw ArgumentError.value(slot, 'slot', 'not a main meal'),
    });
  }

  /// "Didn't Log Everything": leaves a day that looks complete out.
  Future<void> setPartlyLogged(String day, bool partly) =>
      _mark(day, DayMarksCompanion(partlyLogged: Value(partly)));

  Future<void> _mark(String day, DayMarksCompanion values) => into(dayMarks)
      .insertOnConflictUpdate(
        values.copyWith(date: Value(day), updatedAt: Value(clock.now())),
      );
}
