import 'package:flutter_test/flutter_test.dart';
import 'package:pinggan_app/domain/simplex.dart';

void main() {
  test('a textbook maximisation, as minimising the negative', () {
    // Max 3x + 5y, x ≤ 4, 2y ≤ 12, 3x + 2y ≤ 18 → x = 2, y = 6, value 36.
    final r = minimize(
      [-3, -5],
      const [
        LpConstraint.atMost({0: 1}, 4),
        LpConstraint.atMost({1: 2}, 12),
        LpConstraint.atMost({0: 3, 1: 2}, 18),
      ],
    );
    expect(r.status, LpStatus.optimal);
    expect(r.x[0], closeTo(2, 1e-9));
    expect(r.x[1], closeTo(6, 1e-9));
    expect(r.objective, closeTo(-36, 1e-9));
  });

  test('the diet problem: cheapest mix meeting minimums (phase 1)', () {
    // Food A: 2 protein, 1 kcal, RM 1. Food B: 1 protein, 3 kcal, RM 1.5.
    // Need ≥ 8 protein and ≥ 9 kcal → A = 3, B = 2, RM 6.
    final r = minimize(
      [1, 1.5],
      const [
        LpConstraint.atLeast({0: 2, 1: 1}, 8),
        LpConstraint.atLeast({0: 1, 1: 3}, 9),
      ],
    );
    expect(r.status, LpStatus.optimal);
    expect(r.x[0], closeTo(3, 1e-9));
    expect(r.x[1], closeTo(2, 1e-9));
    expect(r.objective, closeTo(6, 1e-9));
  });

  test('equalities and upper bounds', () {
    // x + y = 10, x ≥ 1, x ≤ 3, y ≤ 8, minimise 2x + y: y is cheaper but
    // capped at 8, so x makes up the rest.
    final r = minimize(
      [2, 1],
      const [
        LpConstraint.equal({0: 1, 1: 1}, 10),
        LpConstraint.atLeast({0: 1}, 1),
      ],
      upper: [3, 8],
    );
    expect(r.status, LpStatus.optimal);
    // y can be at most 8, so x = 2.
    expect(r.x[0], closeTo(2, 1e-9));
    expect(r.x[1], closeTo(8, 1e-9));
  });

  test('a negative right side is flipped correctly', () {
    // -x ≤ -4 means x ≥ 4.
    final r = minimize(
      [1],
      const [
        LpConstraint.atMost({0: -1}, -4),
      ],
    );
    expect(r.x.single, closeTo(4, 1e-9));
  });

  test('infeasible: x ≥ 5 and x ≤ 3', () {
    final r = minimize(
      [1],
      const [
        LpConstraint.atLeast({0: 1}, 5),
        LpConstraint.atMost({0: 1}, 3),
      ],
    );
    expect(r.status, LpStatus.infeasible);
    expect(r.isOptimal, isFalse);
  });

  test('unbounded: minimise -x with only x ≥ 1', () {
    final r = minimize(
      [-1],
      const [
        LpConstraint.atLeast({0: 1}, 1),
      ],
    );
    expect(r.status, LpStatus.unbounded);
  });

  test('degenerate ties still finish', () {
    // Many identical rows and a zero right side: a classic cycling trap.
    final r = minimize(
      [-10, 57, 9, 24],
      const [
        LpConstraint.atMost({0: 0.5, 1: -5.5, 2: -2.5, 3: 9}, 0),
        LpConstraint.atMost({0: 0.5, 1: -1.5, 2: -0.5, 3: 1}, 0),
        LpConstraint.atMost({0: 1}, 1),
      ],
    );
    expect(r.status, LpStatus.optimal);
    expect(r.objective, closeTo(-1, 1e-9));
  });

  test('a redundant equality leaves no artificial behind', () {
    final r = minimize(
      [1, 1],
      const [
        LpConstraint.equal({0: 1, 1: 1}, 4),
        LpConstraint.equal({0: 2, 1: 2}, 8),
      ],
    );
    expect(r.status, LpStatus.optimal);
    expect(r.x[0] + r.x[1], closeTo(4, 1e-9));
  });

  test('a variable index out of range is an error', () {
    expect(
      () => minimize(
        [1],
        const [
          LpConstraint.atMost({3: 1}, 1),
        ],
      ),
      throwsRangeError,
    );
  });
}
