import '../data/enums.dart';

/// One logged set, as the session logic needs it.
typedef LoggedSet = ({int setNo, int reps, double loadKg, double? rpe});

/// Estimated one-rep max by Epley (FR-WLOG-4): load × (1 + reps / 30); a
/// single is the load itself. Null when there's no load or no reps
/// (bodyweight sets with no added weight).
double? epley1Rm(double loadKg, int reps) {
  if (loadKg <= 0 || reps <= 0) return null;
  return reps == 1 ? loadKg : loadKg * (1 + reps / 30);
}

/// The best estimated 1RM among [sets], or null.
double? best1Rm(Iterable<LoggedSet> sets) {
  double? best;
  for (final s in sets) {
    final e = epley1Rm(s.loadKg, s.reps);
    if (e != null && (best == null || e > best)) best = e;
  }
  return best;
}

/// A personal record (FR-WLOG-4): beats the best estimated 1RM before it.
/// The first time an exercise is logged sets the record without a PR.
bool isPr(LoggedSet set, double? bestBefore) {
  final e = epley1Rm(set.loadKg, set.reps);
  return e != null && bestBefore != null && e > bestBefore + 1e-9;
}

/// Whether a set can be logged at [loadKg]: more than 0, or 0 for
/// bodyweight and band work with no added weight. An exercise not in the
/// library ([equipment] null) can't be checked, so 0 is let through.
bool loadAllowed(double loadKg, Equipment? equipment) =>
    loadKg > 0 ||
    (loadKg == 0 &&
        switch (equipment) {
          Equipment.bodyweight || Equipment.band || null => true,
          _ => false,
        });

/// The smallest usual jump in load: 2 kg dumbbells (most racks go up in
/// 2s or 2.5s), 4 kg kettlebells, 2.5 kg for bars, cables and machines.
/// Null where load isn't the thing to add (bodyweight, bands).
double? loadStep(Equipment e) => switch (e) {
  Equipment.dumbbell => 2,
  Equipment.kettlebell => 4,
  Equipment.bodyweight || Equipment.band => null,
  _ => 2.5,
};

/// A load increase for this session (FR-WLOG-5), when last session
/// reached the top of the rep range on every planned set.
({double loadKg, String reason})? suggestIncrease({
  required List<LoggedSet> previous,
  required int targetSets,
  required int repMax,
  required Equipment equipment,
}) {
  final step = loadStep(equipment);
  if (step == null || previous.length < targetSets || previous.isEmpty) {
    return null;
  }
  if (previous.any((s) => s.reps < repMax)) return null;
  // The lightest set sets the pace, so every set can take the new load.
  final base = previous.map((s) => s.loadKg).reduce((a, b) => a < b ? a : b);
  if (base <= 0) return null;
  return (
    loadKg: base + step,
    reason:
        'Up ${kgLabel(step)} kg: you hit $repMax reps on every set last '
        'session.',
  );
}

/// The load to suggest for set [setNo]: the increase if there is one, else
/// what was lifted on that set last time (or the last set), else the
/// split's target.
double? suggestedLoad({
  required int setNo,
  required List<LoggedSet> previous,
  ({double loadKg, String reason})? increase,
  double? targetKg,
}) {
  if (increase != null) return increase.loadKg;
  final same = previous.where((s) => s.setNo == setNo).firstOrNull;
  return same?.loadKg ?? previous.lastOrNull?.loadKg ?? targetKg;
}

/// The reps to suggest for set [setNo]: last time's on that set, else the
/// top of the range.
int suggestedReps({
  required int setNo,
  required List<LoggedSet> previous,
  required int repMax,
}) => previous.where((s) => s.setNo == setNo).firstOrNull?.reps ?? repMax;

/// Total load moved: Σ load × reps.
double volumeKg(Iterable<LoggedSet> sets) =>
    sets.fold(0, (a, s) => a + s.loadKg * s.reps);

/// 82.5 -> "82.5", 80 -> "80".
String kgLabel(double kg) =>
    kg == kg.roundToDouble() ? '${kg.round()}' : '${(kg * 100).round() / 100}';

/// "1:24", "12:05", "1:02:10".
String clockLabel(Duration d) {
  final s = d.inSeconds.abs();
  final h = s ~/ 3600;
  final m = (s % 3600) ~/ 60;
  final sec = (s % 60).toString().padLeft(2, '0');
  return h > 0 ? '$h:${m.toString().padLeft(2, '0')}:$sec' : '$m:$sec';
}
