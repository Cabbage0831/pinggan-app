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
  SplitDraft({this.id, required this.name, List<DayDraft>? days})
    : days = days ?? [];

  String? id;
  String name;
  final List<DayDraft> days;

  Iterable<DayDraft> get trainingDays => days.where((d) => !d.isRest);

  SplitDraft copy() =>
      SplitDraft(id: id, name: name, days: [for (final d in days) d.copy()]);

  /// Why this split can't be saved yet, or null.
  String? get problem {
    final n = trainingDays.length;
    if (name.trim().isEmpty) return 'Give the split a name.';
    if (n == 0) return 'Add at least one training day.';
    if (n > 7) return 'A split has at most 7 training days.';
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

/// The weekly range most lifters grow on (FR-SPLIT-5).
const setsPerWeekLow = 10;
const setsPerWeekHigh = 20;

/// The muscles held to 10–20 sets. Forearms, abs, calves and glutes get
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

/// Main muscles that fall outside 10–20 sets, counting one with no sets
/// as 0 once anything is trained.
List<(Muscle, double)> muscleFlags(Map<Muscle, double> sets) => [
  if (sets.isNotEmpty)
    for (final m in flaggedMuscles)
      if ((sets[m] ?? 0) case final s
          when s.round() < setsPerWeekLow || s.round() > setsPerWeekHigh)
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
