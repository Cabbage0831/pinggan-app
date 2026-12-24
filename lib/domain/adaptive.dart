import 'dart:math' as math;

import '../data/database.dart';
import '../data/queries.dart';
import 'pricing.dart';
import 'progress.dart';
import 'targets.dart';

/// Adaptive targets (item 16, FR-ACC-9): once a week, what was eaten and
/// what the scale did say how much the user really burns, and the target
/// moves to keep them on their planned rate. Pure functions; the screens
/// and the database are elsewhere. Why it works this way:
/// docs/adaptive-targets.md.

/// How far back a check-in looks. Four weeks covers a menstrual cycle.
const adaptiveWindowDays = 28;

/// A new goal's first check-in waits this long: the first days of a cut
/// lose mostly water.
const minGoalDays = 14;

/// The least data that can change a target.
const minWeighIns = 6;
const minWeighInSpanDays = 10;
const minCompleteDays = 10;

/// Data from which an estimate gets its full [maxBlend].
const _goodWeighIns = 12;
const _goodCompleteDays = 20;

/// The most a check-in moves the burn from the last estimate towards this
/// month's measurement.
const maxBlend = 0.5;

/// The most a check-in changes the calorie target (Law, 13 Dec, A3).
const maxStepKcal = 200;

/// Protein stays put until it would move by this much.
const proteinStepG = 5;

/// A measured burn this far from the formula is probably a logging
/// problem, so it's never applied without asking.
const oddBurnShare = 0.30;

/// Answering late mustn't bring two changes close together.
const minDaysBetweenCheckIns = 4;

/// An estimate older than this no longer says much about today.
const burnFreshDays = 90;

/// Days with nothing logged before Today suggests a pause.
const pauseNudgeDays = 4;

/// 'YYYY-MM-DD', [days] after [date].
String addDays(String date, int days) {
  final d = DateTime.parse(date);
  return isoDay(DateTime(d.year, d.month, d.day + days));
}

// --- What applied on a day -------------------------------------------------

/// The goal and targets that applied on a day, and the check-in they came
/// from (null: the goal's own).
typedef TargetsInForce = ({
  Goal goal,
  TargetAdjustment? adjustment,
  DayTargets targets,
});

/// Whether this check-in changed the targets.
bool applies(TargetAdjustment a) =>
    a.outcome == CheckInOutcome.accepted || a.outcome == CheckInOutcome.auto;

/// The targets on [date], or the newest when null. Days before the first
/// goal use the first goal. Null without a goal.
TargetsInForce? targetsOn(
  String? date,
  Iterable<Goal> goals,
  Iterable<TargetAdjustment> adjustments,
) {
  if (goals.isEmpty) return null;
  bool started(String from) => date == null || from.compareTo(date) <= 0;
  final byStart = goals.toList()
    ..sort((a, b) {
      final day = a.startDate.compareTo(b.startDate);
      return day != 0 ? day : a.updatedAt.compareTo(b.updatedAt);
    });
  final goal =
      byStart.where((g) => started(g.startDate)).lastOrNull ?? byStart.first;
  final a = _latest(
    adjustments.where(
      (a) => a.goalId == goal.id && applies(a) && started(a.date),
    ),
  );
  return (
    goal: goal,
    adjustment: a,
    targets: a == null
        ? DayTargets(
            kcal: goal.kcalTarget,
            proteinG: goal.proteinG,
            carbG: goal.carbG,
            fatG: goal.fatG,
          )
        : newTargetsOf(a),
  );
}

TargetAdjustment? _latest(Iterable<TargetAdjustment> rows) => rows.fold(
  null,
  (best, a) => best == null || a.date.compareTo(best.date) > 0 ? a : best,
);

DayTargets newTargetsOf(TargetAdjustment a) => DayTargets(
  kcal: a.kcalTarget,
  proteinG: a.proteinG,
  carbG: a.carbG,
  fatG: a.fatG,
);

DayTargets oldTargetsOf(TargetAdjustment a) => DayTargets(
  kcal: a.oldKcal,
  proteinG: a.oldProteinG,
  carbG: a.oldCarbG,
  fatG: a.oldFatG,
);

/// The check-ins that gave an estimate worth keeping, oldest first.
/// Skipped weeks are left out: the user said they weren't normal. So are
/// estimates that looked wrong, unless the user went with them anyway.
List<TargetAdjustment> burnHistory(Iterable<TargetAdjustment> adjustments) =>
    adjustments
        .where(
          (a) =>
              a.burnKcal != null &&
              a.outcome != CheckInOutcome.skipped &&
              (a.reason != CheckInReason.oddEstimate || applies(a)),
        )
        .toList()
      ..sort((a, b) => a.date.compareTo(b.date));

/// The last burn learned, whichever goal it was for: a new goal doesn't
/// change what the body burns. Null when there's none from the last
/// [burnFreshDays].
double? learnedBurn(Iterable<TargetAdjustment> adjustments, String today) {
  final last = burnHistory(adjustments).lastOrNull;
  return last == null || daysBetween(last.date, today) > burnFreshDays
      ? null
      : last.burnKcal;
}

// --- Complete days ---------------------------------------------------------

/// The meals a complete day needs; snacks are optional.
const mainMeals = [MealSlot.breakfast, MealSlot.lunch, MealSlot.dinner];

bool isSkipped(DayMark? mark, MealSlot slot) => switch (slot) {
  MealSlot.breakfast => mark?.skippedBreakfast ?? false,
  MealSlot.lunch => mark?.skippedLunch ?? false,
  MealSlot.dinner => mark?.skippedDinner ?? false,
  _ => false,
};

/// Whether every main meal was logged or marked skipped (D1). A day with
/// nothing logged never counts.
bool mealsAllDone(Iterable<MealEntry> day, DayMark? mark) =>
    day.isNotEmpty &&
    mainMeals.every((s) => isSkipped(mark, s) || day.any((e) => e.slot == s));

typedef IntakeDay = ({String date, double kcal, bool complete});

/// What was eaten each day from [from] to [to], both included. Days with
/// nothing logged are left out, never counted as zero.
List<IntakeDay> intakeDays(
  Iterable<MealEntry> entries,
  Iterable<DayMark> marks, {
  required String from,
  required String to,
}) {
  final byDay = <String, List<MealEntry>>{};
  for (final e in entries) {
    if (e.date.compareTo(from) < 0 || e.date.compareTo(to) > 0) continue;
    byDay.putIfAbsent(e.date, () => []).add(e);
  }
  final markOf = {for (final m in marks) m.date: m};
  return [
    for (final d in byDay.keys.toList()..sort())
      (
        date: d,
        kcal: byDay[d]!.fold(0.0, (a, e) => a + e.kcal),
        complete:
            mealsAllDone(byDay[d]!, markOf[d]) &&
            !(markOf[d]?.partlyLogged ?? false),
      ),
  ];
}

// --- When ------------------------------------------------------------------

/// The pause that's on now, or null.
AdaptivePause? currentPause(Iterable<AdaptivePause> pauses) =>
    pauses.where((p) => p.endDate == null).firstOrNull;

/// The first day after the last finished pause, or null.
String? resumedOn(Iterable<AdaptivePause> pauses) {
  final ends = [for (final p in pauses) ?p.endDate]..sort();
  return ends.isEmpty ? null : addDays(ends.last, 1);
}

/// The first day a check-in looks at: [adaptiveWindowDays] back, but not
/// before the goal started or the last pause ended. A trend can't run
/// across a break whose meals are left out.
String windowStart({
  required String today,
  required String goalStart,
  String? resumed,
}) => [
  addDays(today, -adaptiveWindowDays),
  goalStart,
  ?resumed,
].reduce((a, b) => a.compareTo(b) >= 0 ? a : b);

/// Whether this week's check-in is still to be answered. It's due from
/// the last [weekday] (1 = Monday) until it is, so opening the app on
/// Wednesday still finds Monday's.
bool checkInDue({
  required String today,
  required int weekday,
  required String goalStart,
  String? lastCheckIn,
  String? resumed,
  bool paused = false,
}) {
  if (paused) return false;
  final back = (DateTime.parse(today).weekday - weekday) % 7;
  final due = addDays(today, -back);
  if (daysBetween(goalStart, due) < minGoalDays) return false;
  if (resumed != null && daysBetween(resumed, due) < minCompleteDays) {
    return false;
  }
  return lastCheckIn == null ||
      daysBetween(lastCheckIn, due) >= minDaysBetweenCheckIns;
}

/// The first of the days with nothing logged, when there have been at
/// least [pauseNudgeDays] of them since [lastLogged]; null otherwise.
/// Today doesn't count: it isn't over. Nor do days up to [resumed], the
/// day after the last pause: that break is already dealt with.
String? emptySince(String? lastLogged, String today, {String? resumed}) {
  if (lastLogged == null) return null;
  final next = addDays(lastLogged, 1);
  final since = resumed != null && resumed.compareTo(next) > 0 ? resumed : next;
  return daysBetween(since, today) >= pauseNudgeDays ? since : null;
}

// --- The check-in ----------------------------------------------------------

/// What a check-in works from.
class CheckInInput {
  const CheckInInput({
    required this.today,
    required this.from,
    required this.weighIns,
    required this.days,
    required this.body,
    required this.goal,
    required this.current,
    this.previousBurn,
  });

  final String today;

  /// From [windowStart].
  final String from;

  /// Oldest first. Ones before [from] are ignored.
  final List<WeightPoint> weighIns;
  final List<IntakeDay> days;

  /// The user; the weight in it is replaced by the trend's.
  final BodyInput body;
  final GoalInput goal;

  /// The targets now, before any training-day change.
  final DayTargets current;

  /// From [learnedBurn]; null starts from the formula.
  final double? previousBurn;
}

/// What the month's data says, and the targets that follow from it.
class CheckInEstimate {
  const CheckInEstimate({
    required this.avgIntakeKcal,
    required this.trendKgPerWeek,
    required this.trendWeightKg,
    required this.measuredBurnKcal,
    required this.previousBurnKcal,
    required this.burnKcal,
    required this.formulaBurnKcal,
  });

  final double avgIntakeKcal;
  final double trendKgPerWeek;
  final double trendWeightKg;

  /// From this window alone.
  final double measuredBurnKcal;
  final double previousBurnKcal;

  /// Part of the way from [previousBurnKcal] to [measuredBurnKcal].
  final double burnKcal;
  final double formulaBurnKcal;
}

class CheckIn {
  const CheckIn({
    required this.windowStart,
    required this.windowEnd,
    required this.weighIns,
    required this.completeDays,
    required this.current,
    required this.next,
    required this.estimate,
    required this.reason,
    this.weighInsShort = 0,
    this.spanShort = false,
    this.daysShort = 0,
  });

  final String windowStart;
  final String windowEnd;
  final int weighIns;
  final int completeDays;
  final DayTargets current;

  /// The same as [current] without an [estimate].
  final DayTargets next;

  /// Null with too little data.
  final CheckInEstimate? estimate;
  final CheckInReason? reason;

  /// What's missing: weigh-ins, days between the first and last, and
  /// complete days.
  final int weighInsShort;
  final bool spanShort;
  final int daysShort;

  /// Enough data to say "good" rather than "rough".
  bool get goodData =>
      weighIns >= _goodWeighIns && completeDays >= _goodCompleteDays;

  bool get changes =>
      next.kcal != current.kcal || next.proteinG != current.proteinG;
}

/// Works out a check-in (plan sections 2.1 and 2.2).
CheckIn workOutCheckIn(CheckInInput input) {
  final yesterday = addDays(input.today, -1);
  final weighIns = [
    for (final w in input.weighIns)
      if (w.date.compareTo(input.from) >= 0 &&
          w.date.compareTo(input.today) <= 0)
        w,
  ];
  // Today isn't over, so its meals don't count yet.
  final eaten = [
    for (final d in input.days)
      if (d.complete &&
          d.date.compareTo(input.from) >= 0 &&
          d.date.compareTo(yesterday) <= 0)
        d.kcal,
  ];
  final spanShort =
      weighIns.isEmpty ||
      daysBetween(weighIns.first.date, weighIns.last.date) < minWeighInSpanDays;
  final weighInsShort = math.max(0, minWeighIns - weighIns.length);
  final daysShort = math.max(0, minCompleteDays - eaten.length);
  final trend = weightTrend(weighIns);

  CheckIn result({
    required DayTargets next,
    CheckInEstimate? estimate,
    CheckInReason? reason,
  }) => CheckIn(
    windowStart: input.from,
    windowEnd: yesterday,
    weighIns: weighIns.length,
    completeDays: eaten.length,
    current: input.current,
    next: next,
    estimate: estimate,
    reason: reason,
    weighInsShort: weighInsShort,
    spanShort: spanShort,
    daysShort: daysShort,
  );

  if (trend == null || spanShort || weighInsShort > 0 || daysShort > 0) {
    return result(next: input.current, reason: CheckInReason.notEnoughData);
  }

  final avg = eaten.reduce((a, b) => a + b) / eaten.length;
  final weight = trendKgOn(trend, weighIns.last.date);
  final body = input.body.withWeight(weight);
  final formula = formulaBurn(body);
  final measured = avg - trend.kgPerDay * kcalPerKg;
  final previous = input.previousBurn ?? formula;
  final burn =
      previous + _blend(weighIns.length, eaten.length) * (measured - previous);
  final (next, limit) = _nextTargets(input, body, burn);
  return result(
    next: next,
    estimate: CheckInEstimate(
      avgIntakeKcal: avg,
      trendKgPerWeek: trend.kgPerDay * 7,
      trendWeightKg: weight,
      measuredBurnKcal: measured,
      previousBurnKcal: previous,
      burnKcal: burn,
      formulaBurnKcal: formula,
    ),
    reason: (measured - formula).abs() > formula * oddBurnShare
        ? CheckInReason.oddEstimate
        : limit,
  );
}

double _blend(int weighIns, int completeDays) =>
    maxBlend *
    (math.min(1, weighIns / _goodWeighIns) +
        math.min(1, completeDays / _goodCompleteDays)) /
    2;

(DayTargets, CheckInReason?) _nextTargets(
  CheckInInput input,
  BodyInput body,
  double burn,
) {
  final now = input.current;
  // What the plan needs, before this week's limits.
  final wanted = computeTargets(body, input.goal, tdeeOverride: burn);
  // A target the user themselves set below the floor may stay, but never
  // goes lower on its own (A9).
  final lowest = math.min(calorieFloor(body.sex), now.kcal);
  final floored = math.max(wanted.kcal, lowest);
  final kcal = floored.clamp(now.kcal - maxStepKcal, now.kcal + maxStepKcal);
  final atFloor =
      kcal == lowest &&
      (wanted.kcal < lowest ||
          wanted.warnings.contains(TargetWarning.belowCalorieFloor));

  final protein = proteinTarget(input.goal.type, body.weightKg);
  final proteinMoves = (protein - now.proteinG).abs() >= proteinStepG;
  if (kcal == now.kcal && !proteinMoves) {
    return (now, atFloor ? CheckInReason.calorieFloor : null);
  }
  return (
    splitMacros(
      kcal: kcal,
      weightKg: body.weightKg,
      proteinG: proteinMoves ? protein : now.proteinG,
    ),
    atFloor
        ? CheckInReason.calorieFloor
        : kcal != floored
        ? CheckInReason.stepLimit
        : null,
  );
}

// --- What a change costs ---------------------------------------------------

/// What 1,000 kcal has cost over [entries], counting only food with a
/// price. Null when nothing has one.
double? rmPer1000Kcal(
  Iterable<MealEntry> entries,
  Iterable<MealPayment> payments,
) {
  final paid = {for (final p in payments) p.id};
  final priced = [
    for (final e in entries)
      if (e.costRm != null || paid.contains(e.mealPaymentId)) e,
  ];
  final kcal = priced.fold(0.0, (a, e) => a + e.kcal);
  if (kcal <= 0) return null;
  // Payments with no logged meal have no calories to share.
  final used = {for (final e in priced) ?e.mealPaymentId};
  final spent = spendOf(priced, payments.where((p) => used.contains(p.id))).rm;
  return spent > 0 ? spent / kcal * 1000 : null;
}
