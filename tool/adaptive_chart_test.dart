// Draws the simulation chart in docs/adaptive-targets.md, and prints the
// page's results table. Run it after changing the check-in's maths:
//
//   flutter test tool/adaptive_chart_test.dart
//
// The people come from test/support/adaptive_sim.dart, the same ones
// test/domain/adaptive_sim_test.dart checks.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:pinggan_app/data/enums.dart';
import 'package:pinggan_app/domain/targets.dart';

import '../test/support/adaptive_sim.dart';

const _people = 200;
const _weeks = 12;
const _cut = GoalInput(type: GoalType.cut, rateKgPerWeek: 0.5);

List<List<SimDay>> _runs(SimPerson p) => [
  for (var seed = 1; seed <= _people; seed++)
    simulate(p, weeks: _weeks, seed: seed),
];

/// The value [share] of the way up [values].
double _at(double share, Iterable<double> values) {
  final v = values.toList()..sort();
  return v[(share * (v.length - 1)).round()];
}

void main() {
  test('results table', () {
    final rows = <String>[
      '| Goal | Real burn vs formula | Logs | Estimate off by (typical) '
          '| 9 in 10 people within | Real rate, kg a week (typical) |',
      '| --- | --- | --- | --- | --- | --- |',
    ];
    for (final (name, goal) in [
      ('Cut 0.5 kg', _cut),
      (
        'Bulk 0.25 kg',
        const GoalInput(type: GoalType.bulk, rateKgPerWeek: .25),
      ),
      ('Maintain', const GoalInput(type: GoalType.maintain, rateKgPerWeek: 0)),
    ]) {
      for (final burn in [0.88, 1.12]) {
        for (final logged in [1.0, 0.85]) {
          final runs = _runs(
            SimPerson(goal: goal, burnVsFormula: burn, loggedShare: logged),
          );
          final off = runs.map((r) {
            final month = r.skip(r.length - 28).map((d) => d.loggedBurn);
            final real = month.reduce((a, b) => a + b) / month.length;
            return (r.last.estimate! - real).abs() / real * 100;
          });
          rows.add(
            '| $name | ${burn < 1 ? '−' : '+'}12% '
            '| ${logged == 1 ? 'everything' : '85%'} '
            '| ${_at(.5, off).toStringAsFixed(1)}% '
            '| ${_at(.9, off).toStringAsFixed(1)}% '
            '| ${_at(.5, runs.map(realKgPerWeek)).toStringAsFixed(2)} |',
          );
        }
      }
    }
    stdout.writeln(rows.join('\n'));
  });

  test('chart', () {
    final runs = _runs(const SimPerson(goal: _cut, burnVsFormula: 1.12));
    Iterable<double> estimates(int day) =>
        runs.map((r) => r[day].estimate).nonNulls;
    final real = [
      for (var d = 0; d < _weeks * 7; d++) _at(.5, runs.map((r) => r[d].burn)),
    ];
    final formula = real.first / 1.12;

    const width = 760.0, height = 400.0;
    const left = 64.0, right = 600.0, top = 76.0, bottom = 340.0;
    const low = 2400.0, high = 3200.0;
    String n(double v) => v.toStringAsFixed(1);
    double x(num day) => left + (right - left) * day / (_weeks * 7);
    double y(double kcal) =>
        bottom - (bottom - top) * (kcal - low) / (high - low);
    String line(Iterable<(num, double)> points) =>
        points.map((p) => '${n(x(p.$1))},${n(y(p.$2))}').join(' ');

    // From the first check-in most people had enough data for.
    final days = [
      for (var d = 0; d < _weeks * 7; d += 7)
        if (estimates(d).length > _people * 0.9) d,
    ];
    Iterable<(num, double)> share(double s) =>
        days.map((d) => (d, _at(s, estimates(d))));
    final last = days.last;

    const ink = '#17191C', muted = '#5B6068', teal = '#0E7466';
    final svg = StringBuffer('''
<!-- Made by tool/adaptive_chart_test.dart: run it rather than editing. -->
<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 ${width.round()} ${height.round()}" font-family="Inter, Segoe UI, Helvetica, Arial, sans-serif" font-size="13" fill="$muted" role="img" aria-label="Simulated burn estimates closing in on the real burn over 12 weeks">
<rect width="100%" height="100%" rx="12" fill="#FFFFFF"/>
<text x="24" y="32" font-size="16" font-weight="600" fill="$ink">The estimate finds the real burn from the first check-ins</text>
<text x="24" y="52">$_people simulated people on a 0.5 kg a week cut who burn 12% more than the formula says. kcal a day.</text>
''');
    for (var k = low; k <= high; k += 200) {
      svg.writeln(
        '<line x1="$left" x2="$right" y1="${n(y(k))}" y2="${n(y(k))}" '
        'stroke="#E7E6E1"/><text x="${left - 10}" y="${n(y(k) + 4)}" '
        'text-anchor="end">${k ~/ 1000},${'${k.round() % 1000}'.padLeft(3, '0')}</text>',
      );
    }
    for (var w = 0; w <= _weeks; w += 2) {
      svg.writeln(
        '<text x="${n(x(w * 7))}" y="${bottom + 22}" '
        'text-anchor="middle">${w == 0 ? 'Start' : 'Week $w'}</text>',
      );
    }
    svg
      ..writeln(
        '<polygon fill="$teal" fill-opacity="0.16" points="'
        '${line(share(.95))} ${line(share(.05).toList().reversed)}"/>',
      )
      ..writeln(
        '<line x1="$left" x2="$right" y1="${n(y(formula))}" '
        'y2="${n(y(formula))}" stroke="$muted" stroke-width="2" '
        'stroke-dasharray="2 5"/>',
      )
      ..writeln(
        '<polyline fill="none" stroke="$ink" stroke-width="2" '
        'stroke-dasharray="7 4" points="'
        '${line([for (var d = 0; d < real.length; d++) (d, real[d])])}"/>',
      )
      ..writeln(
        '<polyline fill="none" stroke="$teal" stroke-width="2.5" '
        'stroke-linejoin="round" points="${line(share(.5))}"/>',
      );
    for (final p in share(.5)) {
      svg.writeln(
        '<circle cx="${n(x(p.$1))}" cy="${n(y(p.$2))}" r="4" '
        'fill="$teal" stroke="#FFFFFF" stroke-width="2"/>',
      );
    }
    final realY = y(real.last), estimateY = y(_at(.5, estimates(last)));
    svg
      ..writeln(
        '<text x="${right + 12}" y="${n(realY + 12)}" fill="$ink">'
        'Real burn</text>',
      )
      ..writeln(
        '<text x="${right + 12}" y="${n(estimateY - 21)}" fill="$ink">'
        'Typical estimate</text>',
      )
      ..writeln(
        '<text x="${right + 12}" y="${n(estimateY - 4)}">'
        'Band: 9 in 10 people</text>',
      )
      ..writeln(
        '<text x="${right + 12}" y="${n(y(formula) + 4)}" fill="$ink">'
        'Formula\'s guess</text>',
      )
      ..writeln('</svg>');
    File('docs/adaptive-targets.svg').writeAsStringSync(svg.toString());
  });
}
