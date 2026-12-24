import 'dart:math' as math;

import '../data/enums.dart';

/// Energy in one kilogram of body weight change, the usual rule of thumb.
const kcalPerKg = 7700.0;

/// Body details from onboarding (FR-ACC-3).
class BodyInput {
  const BodyInput({
    required this.sex,
    required this.age,
    required this.heightCm,
    required this.weightKg,
    required this.activity,
    required this.trainingDays,
  });

  final Sex sex;
  final int age;
  final double heightCm;
  final double weightKg;
  final ActivityLevel activity;
  final int trainingDays;

  BodyInput withWeight(double kg) => BodyInput(
    sex: sex,
    age: age,
    heightCm: heightCm,
    weightKg: kg,
    activity: activity,
    trainingDays: trainingDays,
  );
}

/// A goal as the user asked for it (FR-ACC-4).
class GoalInput {
  const GoalInput({
    required this.type,
    required this.rateKgPerWeek,
    this.overrideAck = false,
  });

  final GoalType type;

  /// Size of the weekly change; ignored for [GoalType.maintain].
  final double rateKgPerWeek;

  /// The user confirmed the warning to go past a safety limit (FR-ACC-11).
  final bool overrideAck;
}

enum TargetWarning {
  /// Losing faster than 1% of body weight a week (FR-ACC-11).
  lossRateTooFast,

  /// Calorie target under 1,500 kcal (men) or 1,200 kcal (women) (FR-ACC-11).
  belowCalorieFloor,

  /// Gaining faster than 0.5% of body weight a week (FR-ACC-12).
  gainRateTooFast,
}

class Targets {
  const Targets({
    required this.bmr,
    required this.tdee,
    required this.kcal,
    required this.proteinG,
    required this.carbG,
    required this.fatG,
    required this.rateKgPerWeek,
    required this.warnings,
  });

  final double bmr;
  final double tdee;

  /// Daily calorie target, rounded to the nearest 10.
  final int kcal;
  final int proteinG;
  final int carbG;
  final int fatG;

  /// The weekly rate actually used: the asked rate, or the safe cap when the
  /// user hasn't confirmed going past it.
  final double rateKgPerWeek;

  /// Limits the asked goal goes past. Without [GoalInput.overrideAck] the
  /// targets are held at the limit; with it, the warnings still show.
  final Set<TargetWarning> warnings;
}

/// Basal metabolic rate, Mifflin-St Jeor equation (FR-ACC-5).
double bmrMifflinStJeor(BodyInput b) =>
    10 * b.weightKg +
    6.25 * b.heightCm -
    5 * b.age +
    (b.sex == Sex.male ? 5 : -161);

/// Multiplier from BMR to daily burn (TDEE).
///
/// Starts from the common exercise-day factors (1.2 none, 1.375 for 1–2
/// days, 1.55 for 3–5, 1.725 for 6–7) and adds 0.1 per step of activity
/// outside the gym. An estimate: the weekly check-in corrects it from the
/// weight trend (FR-ACC-9, adaptive.dart).
double activityFactor(ActivityLevel activity, int trainingDays) {
  final exercise = switch (trainingDays) {
    <= 0 => 1.2,
    <= 2 => 1.375,
    <= 5 => 1.55,
    _ => 1.725,
  };
  final daily = switch (activity) {
    ActivityLevel.mostlySitting => 0.0,
    ActivityLevel.onFeetSome => 0.1,
    ActivityLevel.onFeetMost => 0.2,
  };
  return exercise + daily;
}

/// Max safe loss a week: 1% of body weight (FR-ACC-11).
double maxLossRate(double weightKg) => weightKg * 0.01;

/// Gain a week above which bulking warns: 0.5% of body weight (FR-ACC-12).
double maxGainRate(double weightKg) => weightKg * 0.005;

int calorieFloor(Sex sex) => sex == Sex.male ? 1500 : 1200;

/// Protein per kg body weight: higher when eating below maintenance, to
/// keep muscle. Both within FR-ACC-6's 1.6–2.2 g/kg.
double proteinPerKg(GoalType type) =>
    type == GoalType.cut || type == GoalType.recomp ? 2.0 : 1.8;

/// Fat per kg body weight, above FR-ACC-6's 0.6 g/kg minimum.
const fatPerKg = 0.9;
const minFatPerKg = 0.6;

/// The formula's guess at the daily burn: BMR × activity.
double formulaBurn(BodyInput body) =>
    bmrMifflinStJeor(body) * activityFactor(body.activity, body.trainingDays);

/// Daily calorie and macro targets for a body and goal (FR-ACC-5, 6, 11,
/// 12). [tdeeOverride] is the burn learned from the user's own logs
/// (FR-ACC-9), used in place of [formulaBurn].
Targets computeTargets(BodyInput body, GoalInput goal, {double? tdeeOverride}) {
  final tdee = tdeeOverride ?? formulaBurn(body);
  final warnings = <TargetWarning>{};

  var rate = goal.type == GoalType.maintain ? 0.0 : goal.rateKgPerWeek;
  final losing = goal.type == GoalType.cut || goal.type == GoalType.recomp;

  if (losing && rate > maxLossRate(body.weightKg) + 1e-9) {
    warnings.add(TargetWarning.lossRateTooFast);
    if (!goal.overrideAck) rate = maxLossRate(body.weightKg);
  }
  if (goal.type == GoalType.bulk && rate > maxGainRate(body.weightKg) + 1e-9) {
    warnings.add(TargetWarning.gainRateTooFast);
  }

  final dailyChange = rate * kcalPerKg / 7;
  var kcal = switch (goal.type) {
    GoalType.maintain => tdee,
    GoalType.bulk => tdee + dailyChange,
    GoalType.cut || GoalType.recomp => tdee - dailyChange,
  };

  final floor = calorieFloor(body.sex);
  if (kcal < floor) {
    warnings.add(TargetWarning.belowCalorieFloor);
    if (!goal.overrideAck) kcal = floor.toDouble();
  }

  final kcalTarget = (kcal / 10).round() * 10;
  final macros = splitMacros(
    kcal: kcalTarget,
    weightKg: body.weightKg,
    proteinG: proteinTarget(goal.type, body.weightKg),
  );

  return Targets(
    bmr: bmrMifflinStJeor(body),
    tdee: tdee,
    kcal: kcalTarget,
    proteinG: macros.proteinG,
    carbG: macros.carbG,
    fatG: macros.fatG,
    rateKgPerWeek: rate,
    warnings: warnings,
  );
}

/// Grams of protein a day for a goal at [weightKg].
int proteinTarget(GoalType type, double weightKg) =>
    (weightKg * proteinPerKg(type)).round();

/// Shares [kcal] out: [proteinG] as given, fat by body weight, and carbs
/// with what's left.
DayTargets splitMacros({
  required int kcal,
  required double weightKg,
  required int proteinG,
}) {
  var fat = (weightKg * fatPerKg).round();
  var carbKcal = kcal - proteinG * 4 - fat * 9;
  if (carbKcal < 0) {
    // Very low targets: trim fat towards its minimum before carbs go negative.
    fat = math.max(
      (weightKg * minFatPerKg).round(),
      ((kcal - proteinG * 4) / 9).floor(),
    );
    carbKcal = kcal - proteinG * 4 - fat * 9;
  }
  return DayTargets(
    kcal: kcal,
    proteinG: proteinG,
    carbG: math.max(0, carbKcal / 4).round(),
    fatG: fat,
  );
}

/// One day's calorie and macro targets.
class DayTargets {
  const DayTargets({
    required this.kcal,
    required this.proteinG,
    required this.carbG,
    required this.fatG,
    this.kind = DayKind.flat,
  });

  final int kcal;
  final int proteinG;
  final int carbG;
  final int fatG;
  final DayKind kind;
}

/// Whether a day's targets were raised, lowered or left as the goal's.
enum DayKind { flat, training, rest }

/// Extra calories on a training day with "More on Training Days" (item 14).
const trainingDayBoost = 0.10;

/// The targets for [weekday] (1 = Monday). With [moreOnTrainingDays],
/// training days get [trainingDayBoost] more calories and the other days
/// fewer, so the week adds up to the goal's (7 × its daily target). The
/// difference is all carbs; protein and fat stay the same every day.
/// [trainingWeekdays] come from the workout split; with none, or with
/// every day a training day, every day is the goal's.
DayTargets targetsForDay({
  required int kcal,
  required int proteinG,
  required int carbG,
  required int fatG,
  required int weekday,
  required Set<int> trainingWeekdays,
  required bool moreOnTrainingDays,
}) {
  final n = trainingWeekdays.length;
  if (!moreOnTrainingDays || n == 0 || n >= 7) {
    return DayTargets(kcal: kcal, proteinG: proteinG, carbG: carbG, fatG: fatG);
  }
  final training = trainingWeekdays.contains(weekday);
  final up = kcal * trainingDayBoost;
  final delta = training ? up : -up * n / (7 - n);
  // Carbs can't go below zero; what's left comes off the calories only.
  final carbs = math.max(0.0, carbG + delta / 4);
  return DayTargets(
    kcal: ((kcal + delta) / 10).round() * 10,
    proteinG: proteinG,
    carbG: carbs.round(),
    fatG: fatG,
    kind: training ? DayKind.training : DayKind.rest,
  );
}
