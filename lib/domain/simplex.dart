/// A small linear-programming solver: the two-phase simplex method on a
/// dense tableau, for the meal planner (roadmap item 14).
///
/// Minimises `cost · x` subject to linear constraints and `x ≥ 0`. The
/// planner's problems are tiny (a few hundred columns, a few hundred
/// rows), so a dense tableau solves them in milliseconds on a phone.
library;

import 'dart:math' as math;

/// How a constraint's left side compares with its right side.
enum Relation { atMost, atLeast, equal }

/// `Σ coeffs[j] · x[j]  (≤ | ≥ | =)  rhs`. Variables not in [coeffs] have
/// coefficient 0.
class LpConstraint {
  const LpConstraint(this.coeffs, this.relation, this.rhs);

  const LpConstraint.atMost(this.coeffs, this.rhs) : relation = Relation.atMost;
  const LpConstraint.atLeast(this.coeffs, this.rhs)
    : relation = Relation.atLeast;
  const LpConstraint.equal(this.coeffs, this.rhs) : relation = Relation.equal;

  final Map<int, double> coeffs;
  final Relation relation;
  final double rhs;
}

enum LpStatus { optimal, infeasible, unbounded }

class LpResult {
  const LpResult._(this.status, this.x, this.objective);

  final LpStatus status;

  /// The values of the variables; empty unless [status] is optimal.
  final List<double> x;

  /// `cost · x` at the optimum; NaN unless optimal.
  final double objective;

  bool get isOptimal => status == LpStatus.optimal;
}

const _eps = 1e-9;

/// Minimises `Σ cost[j] · x[j]` subject to [constraints], `x ≥ 0` and, where
/// given, `x[j] ≤ upper[j]` (a null bound is none).
LpResult minimize(
  List<double> cost,
  List<LpConstraint> constraints, {
  List<double?>? upper,
  int maxIterations = 20000,
}) {
  final n = cost.length;
  final rows = <LpConstraint>[
    ...constraints,
    if (upper != null)
      for (var j = 0; j < n; j++)
        if (upper[j] != null) LpConstraint.atMost({j: 1}, upper[j]!),
  ];
  for (final r in rows) {
    for (final j in r.coeffs.keys) {
      if (j < 0 || j >= n) throw RangeError.range(j, 0, n - 1, 'variable');
    }
  }
  final m = rows.length;

  // Normalise to a non-negative right side.
  final rel = <Relation>[];
  final a = <List<double>>[];
  final b = <double>[];
  for (final r in rows) {
    final flip = r.rhs < 0;
    final row = List<double>.filled(n, 0);
    r.coeffs.forEach((j, v) => row[j] += flip ? -v : v);
    a.add(row);
    b.add(flip ? -r.rhs : r.rhs);
    rel.add(
      !flip || r.relation == Relation.equal
          ? r.relation
          : r.relation == Relation.atMost
          ? Relation.atLeast
          : Relation.atMost,
    );
  }

  // Columns: the n variables, one slack or surplus per inequality, one
  // artificial per ≥ or = row. The last column of the tableau is the rhs.
  final slackCount = rel.where((r) => r != Relation.equal).length;
  final artCount = rel.where((r) => r != Relation.atMost).length;
  final cols = n + slackCount + artCount;
  final firstArt = n + slackCount;
  final t = List.generate(m, (_) => List<double>.filled(cols + 1, 0));
  final basis = List<int>.filled(m, -1);
  var s = n;
  var art = firstArt;
  for (var i = 0; i < m; i++) {
    for (var j = 0; j < n; j++) {
      t[i][j] = a[i][j];
    }
    t[i][cols] = b[i];
    switch (rel[i]) {
      case Relation.atMost:
        t[i][s] = 1;
        basis[i] = s++;
      case Relation.atLeast:
        t[i][s++] = -1;
        t[i][art] = 1;
        basis[i] = art++;
      case Relation.equal:
        t[i][art] = 1;
        basis[i] = art++;
    }
  }

  // Reduced costs for the objective [c], kept in step with the tableau.
  List<double> reduced(List<double> c) {
    final r = List<double>.filled(cols + 1, 0);
    for (var j = 0; j <= cols; j++) {
      r[j] = j < cols ? c[j] : 0;
    }
    for (var i = 0; i < m; i++) {
      final cb = c[basis[i]];
      if (cb == 0) continue;
      for (var j = 0; j <= cols; j++) {
        r[j] -= cb * t[i][j];
      }
    }
    return r;
  }

  void pivot(List<double> obj, int row, int col) {
    final pr = t[row];
    final p = pr[col];
    for (var j = 0; j <= cols; j++) {
      pr[j] /= p;
    }
    for (var i = 0; i < m; i++) {
      if (i == row) continue;
      final f = t[i][col];
      if (f.abs() < _eps) continue;
      final ri = t[i];
      for (var j = 0; j <= cols; j++) {
        ri[j] -= f * pr[j];
      }
    }
    final f = obj[col];
    if (f.abs() >= _eps) {
      for (var j = 0; j <= cols; j++) {
        obj[j] -= f * pr[j];
      }
    }
    basis[row] = col;
  }

  var iterations = 0;

  /// Runs simplex on [obj] over columns below [limit]. False if unbounded.
  bool run(List<double> obj, int limit) {
    var stalls = 0;
    while (true) {
      if (++iterations > maxIterations) {
        throw StateError('simplex did not finish in $maxIterations steps');
      }
      // Entering column: most negative reduced cost (Dantzig), or the
      // first negative one (Bland) after a run of degenerate steps, which
      // can't cycle.
      final bland = stalls > 50;
      var col = -1;
      var best = -_eps;
      for (var j = 0; j < limit; j++) {
        if (obj[j] < best) {
          col = j;
          if (bland) break;
          best = obj[j];
        }
      }
      if (col < 0) return true;
      var row = -1;
      var ratio = double.infinity;
      for (var i = 0; i < m; i++) {
        final v = t[i][col];
        if (v <= _eps) continue;
        final q = t[i][cols] / v;
        if (q < ratio - _eps ||
            (q < ratio + _eps && row >= 0 && basis[i] < basis[row])) {
          ratio = q;
          row = i;
        }
      }
      if (row < 0) return false;
      stalls = ratio < _eps ? stalls + 1 : 0;
      pivot(obj, row, col);
    }
  }

  // Phase 1: minimise the artificials' sum to find a feasible point.
  if (artCount > 0) {
    final phase1 = List<double>.filled(cols, 0);
    for (var j = firstArt; j < cols; j++) {
      phase1[j] = 1;
    }
    final obj = reduced(phase1);
    run(obj, cols);
    final scale = b.fold(1.0, (x, v) => math.max(x, v.abs()));
    if (-obj[cols] > 1e-7 * scale) {
      return const LpResult._(LpStatus.infeasible, [], double.nan);
    }
    // Move artificials still in the basis (at zero) out where possible.
    for (var i = 0; i < m; i++) {
      if (basis[i] < firstArt) continue;
      for (var j = 0; j < firstArt; j++) {
        if (t[i][j].abs() > 1e-7) {
          pivot(obj, i, j);
          break;
        }
      }
    }
  }

  // Phase 2: the real objective, artificials never entering again.
  final full = List<double>.filled(cols, 0);
  for (var j = 0; j < n; j++) {
    full[j] = cost[j];
  }
  final obj = reduced(full);
  if (!run(obj, firstArt)) {
    return const LpResult._(LpStatus.unbounded, [], double.nan);
  }
  final x = List<double>.filled(n, 0);
  for (var i = 0; i < m; i++) {
    if (basis[i] < n) x[basis[i]] = math.max(0, t[i][cols]);
  }
  var value = 0.0;
  for (var j = 0; j < n; j++) {
    value += cost[j] * x[j];
  }
  return LpResult._(LpStatus.optimal, x, value);
}
