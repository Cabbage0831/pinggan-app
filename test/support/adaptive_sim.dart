import 'dart:math' as math;

import 'package:pinggan_app/data/enums.dart';
import 'package:pinggan_app/domain/adaptive.dart';
import 'package:pinggan_app/domain/progress.dart';
import 'package:pinggan_app/domain/targets.dart';

/// A made-up person whose real burn is known, to check that adaptive
/// targets find it. They eat to their target give or take, log only some
/// days, weigh in only some mornings on a scale that swings with water,
/// and accept every check-in.
class SimPerson {
  const SimPerson({
    required this.goal,
    this.startKg = 75,
    this.burnVsFormula = 1,
    this.loggedShare = 1,
    this.logChance = 0.75,
    this.weighChance = 0.7,
  });

  final GoalInput goal;
  final double startKg;

  /// Their real burn, as a share of the formula's guess.
  final double burnVsFormula;

  /// How much of what they eat ends up in the log; under 1 under-logs.
  final double loggedShare;
  final double logChance;
  final double weighChance;
}

typedef SimDay = ({
  int day,
  double trueKg,
  double? scaleKg,
  double burn,
  int targetKcal,

  /// The latest estimate; null before the first check-in.
  double? estimate,

  /// What the estimate should be: the calories they'd log eating at
  /// maintenance, so a habit of under-logging is part of it.
  double loggedBurn,
});

const simStart = '2026-01-05'; // a Monday

/// Runs [weeks] of [p], the same way every time for a [seed].
List<SimDay> simulate(SimPerson p, {int weeks = 12, int seed = 1}) {
  final rnd = math.Random(seed);
  double normal() =>
      math.sqrt(-2 * math.log(1 - rnd.nextDouble())) *
      math.cos(2 * math.pi * rnd.nextDouble());

  final body = BodyInput(
    sex: Sex.male,
    age: 24,
    heightCm: 173,
    weightKg: p.startKg,
    activity: ActivityLevel.mostlySitting,
    trainingDays: 4,
  );
  final first = computeTargets(body, p.goal);
  var targets = splitMacros(
    kcal: first.kcal,
    weightKg: p.startKg,
    proteinG: first.proteinG,
  );
  final weighIns = <WeightPoint>[(date: simStart, kg: p.startKg)];
  final days = <IntakeDay>[];
  final out = <SimDay>[];
  var kg = p.startKg;
  var water = 0.0;
  double? estimate;
  String? last;

  for (var i = 0; i < weeks * 7; i++) {
    final today = addDays(simStart, i);
    // Water carries over from day to day, within about 1 kg.
    water = (water * 0.5 + normal() * 0.45).clamp(-1.0, 1.0);
    final weighs = rnd.nextDouble() < p.weighChance;
    if (weighs && i > 0) weighIns.add((date: today, kg: kg + water));

    if (checkInDue(
      today: today,
      weekday: 1,
      goalStart: simStart,
      lastCheckIn: last,
    )) {
      final c = workOutCheckIn(
        CheckInInput(
          today: today,
          from: windowStart(today: today, goalStart: simStart),
          weighIns: weighIns,
          days: days,
          body: body,
          goal: p.goal,
          current: targets,
          previousBurn: estimate,
        ),
      );
      last = today;
      targets = c.next;
      estimate = c.estimate?.burnKcal ?? estimate;
    }

    final burn =
        formulaBurn(body.withWeight(p.startKg)) * p.burnVsFormula +
        22 * (kg - p.startKg);
    final logged = targets.kcal * (1 + 0.08 * normal());
    final eaten = logged / p.loggedShare;
    if (rnd.nextDouble() < p.logChance) {
      days.add((date: today, kcal: logged, complete: true));
    }
    out.add((
      day: i,
      trueKg: kg,
      scaleKg: weighs ? kg + water : null,
      burn: burn,
      targetKcal: targets.kcal,
      estimate: estimate,
      // Eating e and logging s·e: average logged − weight change.
      loggedBurn: burn - eaten * (1 - p.loggedShare),
    ));
    kg += (eaten - burn) / kcalPerKg;
  }
  return out;
}

/// The real change a week over the last [days] days.
double realKgPerWeek(List<SimDay> run, {int days = 28}) =>
    (run.last.trueKg - run[run.length - 1 - days].trueKg) / days * 7;
