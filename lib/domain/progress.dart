import '../data/database.dart';
import '../data/queries.dart';
import 'food_name.dart';
import 'food_value.dart' show minProteinKcalShare;
import 'targets.dart';
import 'training.dart';

/// The Progress tab's sums (FR-DASH-2, 3). Pure functions over rows the
/// screen already watches, so they're easy to test.

/// How far back the weight chart and the protein list look.
const progressWindowDays = 28;

/// How far back the strength card looks.
const strengthWindowDays = 84;

/// A weigh-in. [date] is 'YYYY-MM-DD'.
typedef WeightPoint = ({String date, double kg});

/// A lift's best estimated 1RM on one day.
typedef OneRmPoint = ({String date, double kg});

int _dayNo(String isoDate) {
  final d = DateTime.parse(isoDate);
  return DateTime.utc(d.year, d.month, d.day).millisecondsSinceEpoch ~/
      86400000;
}

/// Whole days from [from] to [to], both 'YYYY-MM-DD'.
int daysBetween(String from, String to) => _dayNo(to) - _dayNo(from);

/// The straight line that fits the weigh-ins best (least squares, with
/// odd weigh-ins counting for less): the weight it gives on [from], the
/// first weigh-in's day, and its change per day. One heavy morning moves
/// it a little, not a lot.
typedef WeightTrend = ({String from, double startKg, double kgPerDay});

/// A weigh-in further than this from the trend counts for less: more than
/// a day's normal swing in water and food.
const oddWeighInKg = 1.5;

/// The fitted line through [points], oldest first. Null with fewer than
/// two weigh-ins or under a week between the first and last: too little
/// to call a trend.
///
/// Weigh-ins are first compared with the median line (Theil-Sen), which a
/// few odd ones can't pull. Those within [oddWeighInKg] of it count in
/// full, so ordinary data gives the plain least-squares line; the rest
/// count for less the further off they are.
WeightTrend? weightTrend(List<WeightPoint> points) {
  if (points.length < 2) return null;
  final first = points.first.date;
  final xs = [for (final p in points) daysBetween(first, p.date).toDouble()];
  final ys = [for (final p in points) p.kg];
  if (xs.last - xs.first < 7) return null;

  final slope = _median([
    for (var i = 0; i < xs.length; i++)
      for (var j = i + 1; j < xs.length; j++)
        if (xs[j] != xs[i]) (ys[j] - ys[i]) / (xs[j] - xs[i]),
  ]);
  final start = _median([
    for (var i = 0; i < xs.length; i++) ys[i] - slope * xs[i],
  ]);
  final weights = [
    for (var i = 0; i < xs.length; i++)
      () {
        final off = (ys[i] - start - slope * xs[i]).abs();
        final share = off <= oddWeighInKg ? 1.0 : oddWeighInKg / off;
        return share * share;
      }(),
  ];
  final fit = _fitLine(xs, ys, weights);
  return (from: first, startKg: fit.start, kgPerDay: fit.slope);
}

/// Whether [w] is over 2 kg from [before], the weigh-in of the day before:
/// more than a body gains or loses in a day, so mostly water.
bool unusualWeighIn(WeightPoint w, WeightPoint? before) =>
    before != null &&
    daysBetween(before.date, w.date) == 1 &&
    (w.kg - before.kg).abs() > 2;

double _median(List<double> values) {
  final v = values..sort();
  final mid = v.length ~/ 2;
  return v.length.isOdd ? v[mid] : (v[mid - 1] + v[mid]) / 2;
}

/// Weighted least squares. The caller makes sure the [xs] aren't all equal.
({double start, double slope}) _fitLine(
  List<double> xs,
  List<double> ys,
  List<double> weights,
) {
  var w = 0.0, mx = 0.0, my = 0.0;
  for (var i = 0; i < xs.length; i++) {
    w += weights[i];
    mx += weights[i] * xs[i];
    my += weights[i] * ys[i];
  }
  mx /= w;
  my /= w;
  var num = 0.0, den = 0.0;
  for (var i = 0; i < xs.length; i++) {
    num += weights[i] * (xs[i] - mx) * (ys[i] - my);
    den += weights[i] * (xs[i] - mx) * (xs[i] - mx);
  }
  final slope = num / den;
  return (start: my - slope * mx, slope: slope);
}

/// The trend's weight on [date] ('YYYY-MM-DD').
double trendKgOn(WeightTrend t, String date) =>
    t.startKg + t.kgPerDay * daysBetween(t.from, date);

/// The weight change per week: the slope of [weightTrend]. The pace pill,
/// the sentence under the chart and the drawn line all come from it, so
/// they can't disagree.
double? kgPerWeek(List<WeightPoint> points) {
  final t = weightTrend(points);
  return t == null ? null : t.kgPerDay * 7;
}

/// The change a week the goal plans for: down on a cut or recomp, up on a
/// bulk, none on maintain (as [paceFor] reads it).
double plannedKgPerWeek(GoalType type, double rateKgPerWeek) {
  if (type == GoalType.maintain || rateKgPerWeek <= 0) return 0;
  return type == GoalType.bulk ? rateKgPerWeek : -rateKgPerWeek;
}

/// The goal's planned line, starting where the trend starts, to set
/// against it. Null until there is a trend: next to bare weigh-ins, a
/// short dashed stub from the first one reads as a broken line.
WeightTrend? planLine(
  List<WeightPoint> points,
  GoalType type,
  double rateKgPerWeek,
) {
  final t = weightTrend(points);
  if (t == null) return null;
  return (
    from: t.from,
    startKg: t.startKg,
    kgPerDay: plannedKgPerWeek(type, rateKgPerWeek) / 7,
  );
}

/// A chart's y-axis: [lo] to [hi] in [step]s, all on round numbers.
typedef ChartAxis = ({double lo, double hi, double step});

/// The tightest axis on 0.5, 1, 2, 5, 10, 20, 30... kg steps that fits
/// [values] in at most four steps, so a 2 kg cut isn't drawn on a 6 kg
/// scale. Every value is always inside the axis.
ChartAxis weightAxis(Iterable<double> values) {
  final lo = values.reduce((a, b) => a < b ? a : b);
  final hi = values.reduce((a, b) => a > b ? a : b);
  ChartAxis? fit(double step) {
    final from = (lo / step).floorToDouble() * step;
    var to = (hi / step).ceilToDouble() * step;
    if (to == from) to = from + step;
    return (to - from) / step <= 4 ? (lo: from, hi: to, step: step) : null;
  }

  for (final step in const [0.5, 1.0, 2.0, 5.0]) {
    if (fit(step) case final axis?) return axis;
  }
  // Past 40 kg of spread (in practice a mistyped weigh-in), whole tens. A
  // step of at least the spread always fits, so this ends.
  for (var step = 10.0; ; step += 10) {
    if (fit(step) case final axis?) return axis;
  }
}

enum Pace { onTrack, tooSlow, tooFast }

/// Within half to one and a half times the planned rate counts as on track;
/// on maintain, within 0.2 kg a week either way.
Pace paceFor(GoalType type, double rateKgPerWeek, double kgPerWeek) {
  if (type == GoalType.maintain || rateKgPerWeek <= 0) {
    return kgPerWeek.abs() <= 0.2 ? Pace.onTrack : Pace.tooFast;
  }
  // Positive = moving the way the goal wants.
  final toward = type == GoalType.bulk ? kgPerWeek : -kgPerWeek;
  if (toward < rateKgPerWeek * 0.5) return Pace.tooSlow;
  if (toward > rateKgPerWeek * 1.5) return Pace.tooFast;
  return Pace.onTrack;
}

/// The words under the weight chart.
String paceSentence(GoalType type, double rateKgPerWeek, double kgPerWeek) {
  final change = kgPerWeek.abs() < 0.005
      ? 'Steady'
      : '${kgPerWeek < 0 ? 'Down' : 'Up'} ${kgPerWeek.abs().toStringAsFixed(2)} kg a week';
  final goal = type == GoalType.maintain || rateKgPerWeek <= 0
      ? 'Your goal is to hold steady.'
      : 'Your goal is ${kgLabel(rateKgPerWeek)} kg.';
  return '$change. $goal';
}

/// What the weekly intake chart can show, with each day's total.
enum Nutrient {
  kcal,
  protein,
  carbs,
  fat;

  double of(DayIntake d) => switch (this) {
    kcal => d.kcal,
    protein => d.proteinG,
    carbs => d.carbG,
    fat => d.fatG,
  };

  /// The day's target.
  int targetOf(DayTargets t) => switch (this) {
    kcal => t.kcal,
    protein => t.proteinG,
    carbs => t.carbG,
    fat => t.fatG,
  };
}

/// One day of the intake chart.
typedef DayIntake = ({
  String date,
  double kcal,
  double proteinG,
  double carbG,
  double fatG,
  bool logged,
});

/// Monday to Sunday of [monday]'s week, with what was logged each day.
List<DayIntake> weekIntake(DateTime monday, Iterable<MealEntry> entries) {
  final days = [
    for (var i = 0; i < 7; i++)
      isoDay(DateTime(monday.year, monday.month, monday.day + i)),
  ];
  return [
    for (final d in days)
      () {
        final mine = entries.where((e) => e.date == d);
        return (
          date: d,
          kcal: mine.fold(0.0, (a, e) => a + e.kcal),
          proteinG: mine.fold(0.0, (a, e) => a + e.proteinG),
          carbG: mine.fold(0.0, (a, e) => a + e.carbG),
          fatG: mine.fold(0.0, (a, e) => a + e.fatG),
          logged: mine.isNotEmpty,
        );
      }(),
  ];
}

/// The average of [n] over finished days that have something logged;
/// today counts only when no earlier day does. Null when nothing is logged.
double? weekAverage(List<DayIntake> week, String today, Nutrient n) {
  var days = week.where((d) => d.logged && d.date.compareTo(today) < 0);
  if (days.isEmpty) days = week.where((d) => d.logged && d.date == today);
  if (days.isEmpty) return null;
  return days.fold(0.0, (a, d) => a + n.of(d)) / days.length;
}

/// What the week will cost at this rate: spend so far ÷ days gone
/// (today included) × 7.
double spendPace(double spentRm, DateTime monday, DateTime today) {
  final gone = daysBetween(isoDay(monday), isoDay(today)) + 1;
  return spentRm / gone.clamp(1, 7) * 7;
}

/// One line of "Protein per Ringgit": grams of protein bought with RM 1,
/// higher is better (the same measure as Today and Log Food).
typedef ProteinValue = ({String name, double gPerRm, bool eatenOut});

/// Ignore foods with less protein than this over the window: a few grams
/// from rice or vegetables would rank on noise.
const minProteinForRanking = 10.0;

/// Grams of protein per ringgit for each food logged with a price, and for
/// each meal eaten out (its protein over the price paid), best first.
/// Only protein sources count: at least [minProteinKcalShare] of the
/// calories from protein, as for Log Food's Good Value, so cheap rice
/// with a little chicken can't top a protein list.
List<ProteinValue> proteinPerRinggit(
  Iterable<MealEntry> entries,
  Iterable<MealPayment> payments, {
  int limit = 3,
}) {
  final paid = {for (final p in payments) p.id: p};
  final rm = <String, double>{};
  final protein = <String, double>{};
  final kcal = <String, double>{};
  final eatenOut = <String>{};

  void add(String key, double cost, Iterable<MealEntry> items) {
    rm[key] = (rm[key] ?? 0) + cost;
    protein[key] =
        (protein[key] ?? 0) + items.fold(0.0, (a, e) => a + e.proteinG);
    kcal[key] = (kcal[key] ?? 0) + items.fold(0.0, (a, e) => a + e.kcal);
  }

  for (final e in entries) {
    if (e.mealPaymentId != null && paid.containsKey(e.mealPaymentId)) {
      continue;
    }
    final cost = e.costRm;
    if (cost == null) continue;
    // A food's variants ("Chicken breast, bone-in") count as one.
    add(shortFoodName(e.name), cost, [e]);
  }
  for (final p in payments) {
    final items = entries.where((e) => e.mealPaymentId == p.id).toList();
    if (items.isEmpty) continue;
    final key = {for (final e in items) shortFoodName(e.name)}.join(' + ');
    eatenOut.add(key);
    add(key, p.priceRm, items);
  }
  bool counts(String k) {
    final g = protein[k] ?? 0;
    final kc = kcal[k] ?? 0;
    return g >= minProteinForRanking &&
        rm[k]! > 0 &&
        kc > 0 &&
        g * 4 / kc >= minProteinKcalShare;
  }

  final out = [
    for (final k in rm.keys)
      if (counts(k))
        (name: k, gPerRm: protein[k]! / rm[k]!, eatenOut: eatenOut.contains(k)),
  ]..sort((a, b) => b.gPerRm.compareTo(a.gPerRm));
  return out.take(limit).toList();
}

/// A logged set with the day of its session.
typedef DatedSet = ({String exerciseId, String date, double loadKg, int reps});

/// Each lift's best estimated 1RM per training day, oldest first.
Map<String, List<OneRmPoint>> oneRmHistory(Iterable<DatedSet> sets) {
  final best = <String, Map<String, double>>{};
  for (final s in sets) {
    final e = epley1Rm(s.loadKg, s.reps);
    if (e == null) continue;
    final days = best.putIfAbsent(s.exerciseId, () => {});
    if (e > (days[s.date] ?? 0)) days[s.date] = e;
  }
  return {
    for (final MapEntry(:key, :value) in best.entries)
      key: [
        for (final d in value.keys.toList()..sort()) (date: d, kg: value[d]!),
      ],
  };
}

/// The lift to show first: the one trained on the most days, then the one
/// trained most recently.
String? mainLift(Map<String, List<OneRmPoint>> history) {
  if (history.isEmpty) return null;
  final ids = history.keys.toList()
    ..sort((a, b) {
      final byCount = history[b]!.length.compareTo(history[a]!.length);
      if (byCount != 0) return byCount;
      return history[b]!.last.date.compareTo(history[a]!.last.date);
    });
  return ids.first;
}

/// "Up 6.5 kg in 3 weeks", from the first point to the last. Null with
/// one point.
String? oneRmChange(List<OneRmPoint> points) {
  if (points.length < 2) return null;
  final diff = points.last.kg - points.first.kg;
  final weeks = (daysBetween(points.first.date, points.last.date) / 7)
      .round()
      .clamp(1, 1000);
  final span = '$weeks week${weeks == 1 ? '' : 's'}';
  if (diff.abs() < 0.05) return 'Same as $span ago';
  return '${diff > 0 ? 'Up' : 'Down'} ${kgLabel(_round1(diff.abs()))} kg in $span';
}

double _round1(double v) => (v * 10).round() / 10;

/// Week of the goal, counting the start date's week as week 1.
int goalWeek(String startDate, String today) =>
    (daysBetween(startDate, today) ~/ 7) + 1;

/// One exercise in a finished session, its sets in order.
typedef LoggedExercise = ({String exerciseId, List<SetLog> sets});

/// A finished workout with what was lifted, for the history views.
typedef SessionLog = ({
  WorkoutSession session,
  String? dayName,
  List<LoggedExercise> exercises,
});

extension SessionLogTotals on SessionLog {
  int get setCount => exercises.fold(0, (a, e) => a + e.sets.length);

  /// Weight × reps over every set, in kg.
  double get volumeKg => exercises.fold(
    0.0,
    (a, e) => a + e.sets.fold(0.0, (b, s) => b + s.loadKg * s.reps),
  );

  /// How long it ran, or null if the times don't make sense.
  Duration? get duration {
    final end = session.finishedAt;
    if (end == null) return null;
    final d = end.difference(session.startedAt);
    return d.isNegative ? null : d;
  }
}

/// The heaviest set (most reps on a tie); bodyweight sets count by reps.
SetLog topSet(List<SetLog> sets) => sets.reduce(
  (a, b) =>
      b.loadKg > a.loadKg || (b.loadKg == a.loadKg && b.reps > a.reps) ? b : a,
);

/// "80 kg × 8", or "12 reps" with no added weight.
String setLabel(SetLog s) =>
    s.loadKg > 0 ? '${kgLabel(s.loadKg)} kg × ${s.reps}' : '${s.reps} reps';
