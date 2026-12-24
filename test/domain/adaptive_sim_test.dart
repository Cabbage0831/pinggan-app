import 'package:flutter_test/flutter_test.dart';
import 'package:pinggan_app/data/enums.dart';
import 'package:pinggan_app/domain/progress.dart';
import 'package:pinggan_app/domain/targets.dart';

import '../support/adaptive_sim.dart';

/// Twelve weeks of people whose real burn is known (docs/adaptive-targets.md):
/// does the estimate find it, and do they end up on their planned rate?
void main() {
  const people = 40;
  double middle(List<double> v) => (v..sort())[v.length ~/ 2];

  const goals = [
    GoalInput(type: GoalType.cut, rateKgPerWeek: 0.5),
    GoalInput(type: GoalType.bulk, rateKgPerWeek: 0.25),
    GoalInput(type: GoalType.maintain, rateKgPerWeek: 0),
  ];
  for (final goal in goals) {
    for (final burn in [0.88, 1.12]) {
      for (final logged in [1.0, 0.85]) {
        test('${goal.type.name}, burns ${(burn * 100).round()}% of the '
            'formula, logs ${(logged * 100).round()}% of what they eat', () {
          final planned = plannedKgPerWeek(goal.type, goal.rateKgPerWeek);
          final off = <double>[];
          final rates = <double>[];
          for (var seed = 1; seed <= people; seed++) {
            final run = simulate(
              SimPerson(goal: goal, burnVsFormula: burn, loggedShare: logged),
              seed: seed,
            );
            final month = run.skip(run.length - 28).map((d) => d.loggedBurn);
            final real = month.reduce((a, b) => a + b) / month.length;
            off.add((run.last.estimate! - real).abs() / real);
            rates.add(realKgPerWeek(run));
          }
          // The estimate is typically within 5% of the real burn...
          expect(middle(off), lessThan(0.05));
          // ...and the typical person is on their planned rate, with nine
          // in ten close to it.
          expect(middle(rates), closeTo(planned, 0.08));
          final close = rates.where((r) => (r - planned).abs() <= 0.18);
          expect(close.length, greaterThanOrEqualTo(people * 0.9));
        });
      }
    }
  }

  test('without check-ins, the same person misses their rate', () {
    // Burning 12% more than the formula on a fixed 0.5 kg cut.
    const goal = GoalInput(type: GoalType.cut, rateKgPerWeek: 0.5);
    final run = simulate(
      const SimPerson(goal: goal, burnVsFormula: 1.12, logChance: 0),
    );
    expect(run.last.estimate, isNull);
    expect(realKgPerWeek(run), lessThan(-0.65));
  });
}
