import '../data/enums.dart';

/// An exercise's targets on a split day (FR-SPLIT-4), as edited.
class ExerciseTarget {
  ExerciseTarget({
    this.id,
    required this.exerciseId,
    required this.sets,
    required this.repMin,
    required this.repMax,
    this.loadKg,
    this.rpe,
    required this.restS,
  });

  /// Default targets for a rep range: heavier sets rest longer, and
  /// high-rep isolation work goes closer to failure.
  factory ExerciseTarget.forRange(
    String exerciseId, {
    required int sets,
    required int repMin,
    required int repMax,
  }) => ExerciseTarget(
    exerciseId: exerciseId,
    sets: sets,
    repMin: repMin,
    repMax: repMax,
    rpe: repMax <= 12 ? 8 : 9,
    restS: defaultRestS(repMax),
  );

  /// The saved row's ID; null until saved.
  String? id;
  String exerciseId;
  int sets;
  int repMin;
  int repMax;
  double? loadKg;
  double? rpe;
  int restS;

  ExerciseTarget copy() => ExerciseTarget(
    id: id,
    exerciseId: exerciseId,
    sets: sets,
    repMin: repMin,
    repMax: repMax,
    loadKg: loadKg,
    rpe: rpe,
    restS: restS,
  );
}

/// Rest between sets for a rep range: 3:00 for 8 or fewer reps, down to
/// 1:30 for more than 12.
int defaultRestS(int repMax) => switch (repMax) {
  <= 8 => 180,
  <= 10 => 150,
  <= 12 => 120,
  _ => 90,
};

/// One day of a split being edited: a training day or a named rest day
/// (FR-SPLIT-2), on a weekday or unscheduled (FR-SPLIT-6).
class DayDraft {
  DayDraft({
    this.id,
    required this.name,
    this.weekday,
    this.isRest = false,
    List<ExerciseTarget>? exercises,
  }) : exercises = exercises ?? [];

  String? id;
  String name;

  /// 1 = Monday … 7 = Sunday; null = not on the calendar.
  int? weekday;
  bool isRest;
  final List<ExerciseTarget> exercises;

  int get totalSets => exercises.fold(0, (a, e) => a + e.sets);

  DayDraft copy() => DayDraft(
    id: id,
    name: name,
    weekday: weekday,
    isRest: isRest,
    exercises: [for (final e in exercises) e.copy()],
  );
}

/// A whole split being edited.
class SplitDraft {
  SplitDraft({
    this.id,
    required this.name,
    List<DayDraft>? days,
    this.weeks,
    this.deloadWeek,
    this.startDate,
    this.rollMissedDays = false,
    this.queueStart,
  }) : days = days ?? [];

  String? id;
  String name;
  final List<DayDraft> days;

  /// Length of a training block in weeks, 4–8, or null for no blocks
  /// (FR-SPLIT-7).
  int? weeks;

  /// The block's lighter week, 1-based, or null for none.
  int? deloadWeek;

  /// 'YYYY-MM-DD' the block (and the rolling calendar) counts from.
  String? startDate;

  /// A missed training day moves to the next training slot instead of
  /// being skipped (FR-SPLIT-6).
  bool rollMissedDays;

  /// 'YYYY-MM-DD' the rolling calendar counts from, when later than
  /// [startDate]: set when training days move to other weekdays, so the
  /// calendar follows the new weekdays from that day.
  String? queueStart;

  Iterable<DayDraft> get trainingDays => days.where((d) => !d.isRest);

  SplitDraft copy() => SplitDraft(
    id: id,
    name: name,
    days: [for (final d in days) d.copy()],
    weeks: weeks,
    deloadWeek: deloadWeek,
    startDate: startDate,
    rollMissedDays: rollMissedDays,
    queueStart: queueStart,
  );

  /// Why this split can't be saved yet, or null.
  String? get problem {
    final n = trainingDays.length;
    if (name.trim().isEmpty) return 'Give the split a name.';
    if (n == 0) return 'Add at least one training day.';
    if (n > 7) return 'A split has at most 7 training days.';
    if (weeks case final w? when w < 4 || w > 8) {
      return 'A block is 4 to 8 weeks.';
    }
    if (deloadWeek case final d? when weeks == null || d < 1 || d > weeks!) {
      return 'The deload week has to be inside the block.';
    }
    final used = <int>{};
    for (final d in days) {
      if (d.name.trim().isEmpty) return 'Every day needs a name.';
      if (d.weekday case final w? when !used.add(w)) {
        return 'Two days are on ${weekdayName(w)}.';
      }
    }
    for (final d in trainingDays) {
      if (d.exercises.isEmpty) return '${d.name} has no exercises yet.';
    }
    return null;
  }
}

const _weekdays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
const _weekdaysLong = [
  'Monday',
  'Tuesday',
  'Wednesday',
  'Thursday',
  'Friday',
  'Saturday',
  'Sunday',
];

/// 1 -> "Mon".
String weekdayShort(int weekday) => _weekdays[weekday - 1];

/// 1 -> "Monday".
String weekdayName(int weekday) => _weekdaysLong[weekday - 1];

/// Hard sets per muscle for one run through the split (FR-SPLIT-5). A set
/// counts fully for its exercise's primary muscle and half for each
/// secondary one, the usual way to count indirect work.
Map<Muscle, double> setsPerMuscle(
  Iterable<DayDraft> days,
  ({Muscle primary, List<Muscle> secondary})? Function(String exerciseId)
  musclesOf,
) {
  final sets = <Muscle, double>{};
  for (final d in days.where((d) => !d.isRest)) {
    for (final e in d.exercises) {
      final m = musclesOf(e.exerciseId);
      if (m == null) continue;
      sets.update(m.primary, (s) => s + e.sets, ifAbsent: () => e.sets * 1.0);
      for (final s in m.secondary) {
        sets.update(s, (x) => x + e.sets / 2, ifAbsent: () => e.sets / 2);
      }
    }
  }
  return sets;
}

/// The weekly range most lifters grow on (FR-SPLIT-5). The user can
/// change it in Settings: one range for every muscle.
const setsPerWeekLow = 10;
const setsPerWeekHigh = 20;

/// Hard sets a week a muscle should get, both ends included.
typedef SetsRange = ({int low, int high});

const defaultSetsRange = (low: setsPerWeekLow, high: setsPerWeekHigh);

/// The range Settings accepts: 1–40, low below high.
bool isValidSetsRange(SetsRange r) =>
    r.low >= 1 && r.high <= 40 && r.low < r.high;

/// The muscles held to the range. Forearms, abs, calves and glutes get
/// much of their work from other lifts, so they aren't flagged.
const flaggedMuscles = [
  Muscle.chest,
  Muscle.back,
  Muscle.shoulders,
  Muscle.biceps,
  Muscle.triceps,
  Muscle.quads,
  Muscle.hamstrings,
];

/// Main muscles that fall outside [range] (10–20 sets unless changed),
/// counting one with no sets as 0 once anything is trained.
List<(Muscle, double)> muscleFlags(
  Map<Muscle, double> sets, [
  SetsRange range = defaultSetsRange,
]) => [
  if (sets.isNotEmpty)
    for (final m in flaggedMuscles)
      if ((sets[m] ?? 0) case final s
          when s.round() < range.low || s.round() > range.high)
        (m, s),
];

/// About how long a day takes: each set ~45 s of work plus its rest, and 5
/// minutes to warm up, to the nearest 5 minutes.
int estimateMinutes(DayDraft day) {
  final s = day.exercises.fold(0, (a, e) => a + e.sets * (45 + e.restS));
  return ((s / 60 + 5) / 5).round() * 5;
}

/// The day planned for each weekday, Monday first: null where nothing is
/// scheduled.
List<DayDraft?> weekPlan(Iterable<DayDraft> days) => [
  for (var w = 1; w <= 7; w++) days.where((d) => d.weekday == w).firstOrNull,
];

// --- Blocks and the calendar (FR-SPLIT-6, 7) ---

DateTime _midnight(DateTime d) => DateTime(d.year, d.month, d.day);

/// [d] moved by [n] calendar days, at midnight (safe across clock changes).
DateTime _plus(DateTime d, int n) => DateTime(d.year, d.month, d.day + n);

/// Days since 1970 for [d]'s calendar date, ignoring the time of day.
int dayNumber(DateTime d) =>
    DateTime.utc(d.year, d.month, d.day).millisecondsSinceEpoch ~/ 86400000;

/// Monday of [d]'s week, at midnight.
DateTime mondayOf(DateTime d) => _plus(d, 1 - d.weekday);

String _iso(DateTime d) =>
    '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

/// Which week of the block [date] falls in, 1-based, or null without a
/// block. Past the last week it keeps counting, so callers can tell the
/// block is over.
int? blockWeek(SplitDraft split, DateTime date) {
  final start = split.startDate;
  if (split.weeks == null || start == null) return null;
  final days = dayNumber(date) - dayNumber(DateTime.parse(start));
  return days < 0 ? null : days ~/ 7 + 1;
}

/// Whether [date] is in the block's deload week.
bool isDeload(SplitDraft split, DateTime date) =>
    split.deloadWeek != null && blockWeek(split, date) == split.deloadWeek;

/// "week 3 of 6", "deload · week 6 of 6", "block done", or null.
String? blockLabel(SplitDraft split, DateTime date) {
  final w = blockWeek(split, date);
  if (w == null) return null;
  if (w > split.weeks!) return 'block done';
  return '${isDeload(split, date) ? 'deload · ' : ''}week $w of ${split.weeks}';
}

/// Sets a week for display: "17", "17½" (indirect work counts half), or
/// one decimal for anything else.
String setsLabel(double sets) {
  final whole = sets.truncate();
  final rest = sets - whole;
  if (rest.abs() < 1e-9) return '$whole';
  if ((rest - 0.5).abs() < 1e-9) return whole == 0 ? '½' : '$whole½';
  return sets.toStringAsFixed(1);
}

/// Sets to do in a deload week: half, rounded up.
int deloadSets(int sets) => (sets + 1) ~/ 2;

/// The date the rolling calendar counts from: the block's start, or the
/// last time training days moved to other weekdays, whichever is later.
String? queueAnchor(SplitDraft split) =>
    switch ((split.startDate, split.queueStart)) {
      (final s?, final q?) => s.compareTo(q) >= 0 ? s : q,
      (final s, final q) => s ?? q,
    };

/// Whether saving [after] over [before] changes which training day sits on
/// which weekday: one moved, added to the calendar or taken off it.
bool trainingWeekdaysChanged(SplitDraft before, SplitDraft after) {
  Set<(String?, int)> slots(SplitDraft s) => {
    for (final d in s.trainingDays)
      if (d.weekday case final w?) (d.id, w),
  };
  final a = slots(before);
  final b = slots(after);
  return a.length != b.length || !a.containsAll(b);
}

/// A day on the calendar: what's planned and how it went.
class DayPlan {
  const DayPlan(this.day, {this.done = false, this.missed = false});
  final DayDraft day;
  final bool done;

  /// A training day in the past with nothing logged.
  final bool missed;
}

/// A finished session, as the calendar needs it. Reminders count started
/// ones too.
typedef DoneSession = ({String date, String? dayId});

/// The plan for each day of [today]'s week, or of [weekOf]'s week, Monday
/// first (FR-SPLIT-6).
///
/// Without rolling, each day sits on its weekday. With rolling, the
/// training days form a queue in weekday order: each training slot takes
/// the next day not done yet, so a missed day moves to the next slot and
/// the rest move along. The queue counts from [queueAnchor], starting at
/// the day planned for that weekday; days of the week before it keep
/// their own weekdays. Days still to come assume they'll be done as
/// planned.
List<DayPlan?> weekSchedule(
  SplitDraft split, {
  required DateTime today,
  required List<DoneSession> finished,
  DateTime? weekOf,
}) {
  final now = _midnight(today);
  final monday = mondayOf(_midnight(weekOf ?? today));
  final byDate = <String, List<String?>>{};
  for (final s in finished) {
    (byDate[s.date] ??= []).add(s.dayId);
  }
  final rest = {
    for (final d in split.days)
      if (d.isRest && d.weekday != null) d.weekday!: d,
  };
  final week = List<DayPlan?>.filled(7, null);

  if (!split.rollMissedDays) {
    for (final d in split.days) {
      final w = d.weekday;
      if (w == null) continue;
      final date = _plus(monday, w - 1);
      final done = byDate[_iso(date)]?.isNotEmpty ?? false;
      week[w - 1] = DayPlan(
        d,
        done: !d.isRest && done,
        missed: !d.isRest && !done && date.isBefore(now),
      );
    }
    return week;
  }

  final queue = [
    for (final d in split.trainingDays)
      if (d.weekday != null) d,
  ]..sort((a, b) => a.weekday!.compareTo(b.weekday!));
  final slots = {for (final d in queue) d.weekday!};
  for (final MapEntry(key: w, value: d) in rest.entries) {
    week[w - 1] = DayPlan(d);
  }
  if (queue.isEmpty) return week;

  // No date to count from: the queue starts on today's week, also when
  // planning the week after it.
  final anchor = switch (queueAnchor(split)) {
    final a? => DateTime.parse(a),
    null => mondayOf(now),
  };
  final from = anchor.isAfter(monday) ? monday : anchor;
  final sunday = _plus(monday, 6);
  // The queue starts at the first training slot on or after the anchor's
  // weekday: a Monday anchor starts at the first day.
  final first = queue.indexWhere((d) => d.weekday! >= anchor.weekday);
  var p = first < 0 ? 0 : first;
  for (var d = from; !d.isAfter(sunday); d = _plus(d, 1)) {
    final doneIds = byDate[_iso(d)] ?? const [];
    final inWeek = !d.isBefore(monday);
    final counting = !d.isBefore(anchor);
    if (!counting) {
      // Before the queue starts, the day planned for this weekday.
      final own = queue.where((x) => x.weekday == d.weekday).firstOrNull;
      if (inWeek && own != null) {
        week[d.weekday - 1] = DayPlan(own, done: doneIds.isNotEmpty);
      }
      continue;
    }
    if (slots.contains(d.weekday)) {
      final planned = queue[p % queue.length];
      final done = doneIds.contains(planned.id);
      if (inWeek) {
        week[d.weekday - 1] = DayPlan(
          planned,
          done: done,
          missed: !done && d.isBefore(now),
        );
      }
      // Done, or still to come: the queue moves on. Missed: it waits.
      if (done || !d.isBefore(now)) {
        p++;
        continue;
      }
    }
    // A day trained off its slot ("Train anyway") still counts as done.
    if (!d.isAfter(now)) {
      for (final id in doneIds) {
        if (id == queue[p % queue.length].id) p++;
      }
    }
  }
  return week;
}

/// The first training day after [today], this week or next, and its date:
/// what a rest day points to. With rolling, next week's days follow the
/// queue on from this week's, not the plan for this week's Monday.
({DayDraft day, DateTime date})? nextTrainingDay(
  SplitDraft split, {
  required DateTime today,
  required List<DoneSession> finished,
}) {
  final now = _midnight(today);
  for (final weekOf in [now, _plus(now, 7)]) {
    final plan = weekSchedule(
      split,
      today: now,
      finished: finished,
      weekOf: weekOf,
    );
    final monday = mondayOf(weekOf);
    for (var i = 0; i < 7; i++) {
      final date = _plus(monday, i);
      final day = plan[i]?.day;
      if (date.isAfter(now) && day != null && !day.isRest) {
        return (day: day, date: date);
      }
    }
  }
  return null;
}

String muscleName(Muscle m) => switch (m) {
  Muscle.chest => 'Chest',
  Muscle.back => 'Back',
  Muscle.shoulders => 'Shoulders',
  Muscle.biceps => 'Biceps',
  Muscle.triceps => 'Triceps',
  Muscle.forearms => 'Forearms',
  Muscle.quads => 'Quads',
  Muscle.hamstrings => 'Hamstrings',
  Muscle.glutes => 'Glutes',
  Muscle.calves => 'Calves',
  Muscle.abs => 'Abs',
};

String equipmentName(Equipment e) => switch (e) {
  Equipment.barbell => 'Barbell',
  Equipment.dumbbell => 'Dumbbell',
  Equipment.cable => 'Cable',
  Equipment.machine => 'Machine',
  Equipment.bodyweight => 'Bodyweight',
  Equipment.kettlebell => 'Kettlebell',
  Equipment.band => 'Band',
  Equipment.other => 'Other',
};

/// "3:00", "1:30".
String restLabel(int seconds) =>
    '${seconds ~/ 60}:${(seconds % 60).toString().padLeft(2, '0')}';

/// "4 × 6–8 · RPE 8 · rest 3:00".
String targetLabel(ExerciseTarget t) => [
  '${t.sets} × ${t.repMin == t.repMax ? '${t.repMin}' : '${t.repMin}–${t.repMax}'}',
  if (t.loadKg case final kg?) '${_kg(kg)} kg',
  if (t.rpe case final r?) 'RPE ${_kg(r)}',
  'rest ${restLabel(t.restS)}',
].join(' · ');

String _kg(double v) =>
    v == v.roundToDouble() ? '${v.round()}' : v.toStringAsFixed(1);

// --- Templates (FR-SPLIT-1) ---

/// A split template: what it's called and how many days it trains.
class SplitTemplate {
  const SplitTemplate({
    required this.key,
    required this.name,
    required this.blurb,
    required this.build,
  });

  final String key;
  final String name;
  final String blurb;
  final SplitDraft Function() build;

  int get trainingDays => build().trainingDays.length;
}

ExerciseTarget _t(String id, int sets, int repMin, int repMax) =>
    ExerciseTarget.forRange(
      'ex:$id',
      sets: sets,
      repMin: repMin,
      repMax: repMax,
    );

DayDraft _day(String name, int weekday, List<ExerciseTarget> exercises) =>
    DayDraft(name: name, weekday: weekday, exercises: exercises);

DayDraft _rest(int weekday) =>
    DayDraft(name: 'Rest', weekday: weekday, isRest: true);

// Volumes are tuned so each template keeps chest, back, shoulders, arms,
// quads and hamstrings within 10–20 sets a week (a test checks it).

List<ExerciseTarget> _pushA() => [
  _t('bench_press', 4, 6, 8),
  _t('overhead_press', 3, 8, 10),
  _t('incline_db_press', 3, 10, 12),
  _t('lateral_raise', 4, 12, 15),
  _t('triceps_pushdown', 3, 12, 15),
  _t('cable_fly', 3, 12, 15),
];

List<ExerciseTarget> _pullA() => [
  _t('deadlift', 3, 4, 6),
  _t('pull_up', 3, 6, 10),
  _t('barbell_row', 3, 8, 10),
  _t('barbell_curl', 3, 8, 12),
  _t('hammer_curl', 2, 10, 12),
];

List<ExerciseTarget> _legsA() => [
  _t('back_squat', 4, 6, 8),
  _t('romanian_deadlift', 3, 8, 10),
  _t('leg_press', 3, 10, 12),
  _t('lying_leg_curl', 3, 10, 15),
  _t('standing_calf_raise', 4, 10, 15),
];

List<ExerciseTarget> _pushB() => [
  _t('overhead_press', 3, 6, 8),
  _t('incline_bench_press', 3, 8, 10),
  _t('dip', 2, 8, 12),
  _t('cable_lateral_raise', 2, 12, 15),
  _t('overhead_triceps_extension', 3, 10, 15),
];

List<ExerciseTarget> _pullB() => [
  _t('lat_pulldown', 3, 8, 12),
  _t('chest_supported_row', 3, 8, 12),
  _t('seated_cable_row', 2, 10, 12),
  _t('face_pull', 2, 12, 15),
  _t('incline_db_curl', 3, 10, 12),
];

List<ExerciseTarget> _legsB() => [
  _t('hack_squat', 4, 8, 10),
  _t('hip_thrust', 3, 8, 12),
  _t('bulgarian_split_squat', 3, 8, 12),
  _t('seated_leg_curl', 3, 10, 15),
  _t('seated_calf_raise', 4, 12, 15),
  _t('cable_crunch', 3, 10, 15),
];

final splitTemplates = <SplitTemplate>[
  SplitTemplate(
    key: 'full_body',
    name: 'Full Body',
    blurb: '3 days · every muscle each session',
    build: () => SplitDraft(
      name: 'Full Body',
      days: [
        _day('Full Body A', 1, [
          _t('back_squat', 4, 5, 8),
          _t('bench_press', 4, 6, 10),
          _t('barbell_row', 4, 8, 10),
          _t('lying_leg_curl', 3, 10, 15),
          _t('lateral_raise', 3, 12, 15),
          _t('db_curl', 2, 10, 12),
        ]),
        _day('Full Body B', 3, [
          _t('romanian_deadlift', 4, 8, 10),
          _t('overhead_press', 3, 6, 10),
          _t('lat_pulldown', 3, 8, 12),
          _t('leg_press', 3, 10, 12),
          _t('dip', 3, 8, 12),
          _t('triceps_pushdown', 3, 10, 15),
        ]),
        _day('Full Body C', 5, [
          _t('bulgarian_split_squat', 3, 8, 12),
          _t('incline_db_press', 4, 8, 12),
          _t('seated_cable_row', 3, 10, 12),
          _t('lying_leg_curl', 3, 10, 15),
          _t('hammer_curl', 3, 10, 12),
        ]),
      ],
    ),
  ),
  SplitTemplate(
    key: 'upper_lower',
    name: 'Upper/Lower',
    blurb: '4 days · upper and lower body twice a week',
    build: () => SplitDraft(
      name: 'Upper/Lower',
      days: [
        _day('Upper A', 1, [
          _t('bench_press', 4, 6, 8),
          _t('barbell_row', 4, 6, 10),
          _t('overhead_press', 3, 8, 10),
          _t('lat_pulldown', 3, 10, 12),
          _t('db_curl', 2, 10, 12),
          _t('triceps_pushdown', 3, 10, 15),
        ]),
        _day('Lower A', 2, [
          _t('back_squat', 4, 5, 8),
          _t('romanian_deadlift', 3, 8, 10),
          _t('leg_extension', 3, 10, 15),
          _t('lying_leg_curl', 3, 10, 15),
          _t('standing_calf_raise', 3, 10, 15),
        ]),
        _day('Upper B', 4, [
          _t('incline_db_press', 3, 8, 12),
          _t('pull_up', 3, 6, 10),
          _t('db_shoulder_press', 3, 8, 12),
          _t('seated_cable_row', 3, 10, 12),
          _t('cable_fly', 3, 12, 15),
          _t('lateral_raise', 3, 12, 15),
          _t('hammer_curl', 2, 10, 12),
        ]),
        _day('Lower B', 5, [
          _t('deadlift', 3, 3, 5),
          _t('leg_press', 3, 10, 12),
          _t('bulgarian_split_squat', 3, 8, 12),
          _t('seated_leg_curl', 3, 10, 15),
          _t('seated_calf_raise', 3, 12, 15),
          _t('hanging_leg_raise', 3, 10, 15),
        ]),
      ],
    ),
  ),
  SplitTemplate(
    key: 'ppl_3',
    name: 'Push/Pull/Legs',
    blurb: '3 days · each muscle once a week, longer sessions',
    build: () => SplitDraft(
      name: 'Push/Pull/Legs',
      days: [
        _day('Push', 1, [
          _t('bench_press', 4, 6, 8),
          _t('incline_db_press', 3, 8, 12),
          _t('cable_fly', 3, 12, 15),
          _t('overhead_press', 3, 8, 10),
          _t('lateral_raise', 3, 12, 15),
          _t('triceps_pushdown', 3, 12, 15),
          _t('overhead_triceps_extension', 2, 10, 15),
        ]),
        _day('Pull', 3, [
          _t('deadlift', 3, 4, 6),
          _t('pull_up', 3, 6, 10),
          _t('barbell_row', 3, 8, 10),
          _t('lat_pulldown', 3, 10, 12),
          _t('face_pull', 3, 12, 15),
          _t('barbell_curl', 3, 8, 12),
          _t('hammer_curl', 2, 10, 12),
        ]),
        _day('Legs', 5, [
          _t('back_squat', 4, 6, 8),
          _t('romanian_deadlift', 4, 8, 10),
          _t('leg_press', 3, 10, 12),
          _t('leg_extension', 3, 12, 15),
          _t('lying_leg_curl', 4, 10, 15),
          _t('standing_calf_raise', 3, 10, 15),
        ]),
      ],
    ),
  ),
  SplitTemplate(
    key: 'ppl_6',
    name: 'Push/Pull/Legs ×2',
    blurb: '6 days · each muscle twice a week',
    build: () => SplitDraft(
      name: 'Push/Pull/Legs',
      days: [
        _day('Push A', 1, _pushA()),
        _day('Pull A', 2, _pullA()),
        _day('Legs A', 3, _legsA()),
        _day('Push B', 4, _pushB()),
        _day('Pull B', 5, _pullB()),
        _day('Legs B', 6, _legsB()),
        _rest(7),
      ],
    ),
  ),
  SplitTemplate(
    key: 'bro',
    name: 'Bro Split',
    blurb: '5 days · one muscle group a day',
    build: () => SplitDraft(
      name: 'Bro Split',
      days: [
        _day('Chest', 1, [
          _t('bench_press', 4, 6, 8),
          _t('incline_db_press', 3, 8, 12),
          _t('machine_chest_press', 3, 10, 12),
          _t('cable_fly', 3, 12, 15),
          _t('dip', 2, 8, 12),
        ]),
        _day('Back', 2, [
          _t('deadlift', 3, 4, 6),
          _t('pull_up', 3, 6, 10),
          _t('barbell_row', 3, 8, 10),
          _t('lat_pulldown', 3, 10, 12),
          _t('seated_cable_row', 3, 10, 12),
        ]),
        _day('Shoulders', 3, [
          _t('overhead_press', 4, 6, 8),
          _t('arnold_press', 3, 8, 12),
          _t('lateral_raise', 4, 12, 15),
          _t('rear_delt_fly', 3, 12, 15),
        ]),
        _day('Arms', 4, [
          _t('barbell_curl', 3, 8, 12),
          _t('close_grip_bench', 3, 6, 10),
          _t('incline_db_curl', 3, 10, 12),
          _t('skull_crusher', 3, 8, 12),
          _t('hammer_curl', 3, 10, 12),
          _t('triceps_pushdown', 3, 12, 15),
        ]),
        _day('Legs', 5, [
          _t('back_squat', 4, 6, 8),
          _t('leg_press', 3, 10, 12),
          _t('romanian_deadlift', 4, 8, 10),
          _t('leg_extension', 3, 12, 15),
          _t('lying_leg_curl', 4, 10, 15),
          _t('standing_calf_raise', 4, 10, 15),
        ]),
      ],
    ),
  ),
  SplitTemplate(
    key: 'arnold',
    name: 'Arnold Split',
    blurb: '6 days · chest & back, shoulders & arms, legs, twice',
    build: () {
      List<ExerciseTarget> chestBack() => [
        _t('bench_press', 3, 6, 8),
        _t('pull_up', 3, 6, 10),
        _t('incline_db_press', 3, 8, 12),
        _t('barbell_row', 3, 8, 10),
        _t('cable_fly', 2, 12, 15),
      ];
      List<ExerciseTarget> shouldersArms() => [
        _t('overhead_press', 3, 6, 8),
        _t('lateral_raise', 2, 12, 15),
        _t('barbell_curl', 3, 8, 12),
        _t('close_grip_bench', 3, 6, 10),
        _t('incline_db_curl', 2, 10, 12),
        _t('overhead_triceps_extension', 2, 10, 15),
      ];
      List<ExerciseTarget> legs() => [
        _t('back_squat', 4, 6, 8),
        _t('romanian_deadlift', 3, 8, 10),
        _t('leg_press', 3, 10, 12),
        _t('lying_leg_curl', 3, 10, 15),
        _t('standing_calf_raise', 4, 10, 15),
        _t('hanging_leg_raise', 3, 10, 15),
      ];
      return SplitDraft(
        name: 'Arnold Split',
        days: [
          _day('Chest & Back A', 1, chestBack()),
          _day('Shoulders & Arms A', 2, shouldersArms()),
          _day('Legs A', 3, legs()),
          _day('Chest & Back B', 4, chestBack()),
          _day('Shoulders & Arms B', 5, shouldersArms()),
          _day('Legs B', 6, legs()),
          _rest(7),
        ],
      );
    },
  ),
];

/// The template that fits [trainingDaysPerWeek] (FR-SPLIT-8), or null.
SplitTemplate? recommendedTemplate(int trainingDaysPerWeek) {
  final key = switch (trainingDaysPerWeek) {
    <= 3 => 'full_body',
    4 => 'upper_lower',
    5 => 'bro',
    _ => 'ppl_6',
  };
  return trainingDaysPerWeek <= 0
      ? null
      : splitTemplates.firstWhere((t) => t.key == key);
}

/// Every exercise ID the templates use, so a test can check the library
/// has them all.
Set<String> templateExerciseIds() => {
  for (final t in splitTemplates)
    for (final d in t.build().days)
      for (final e in d.exercises) e.exerciseId,
};
