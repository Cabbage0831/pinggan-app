import '../data/enums.dart';
import '../data/queries.dart';
import 'adaptive.dart';
import 'progress.dart';
import 'splits.dart';
import 'streaks.dart';
import 'training.dart';

/// What reminders say (R9, wording A–E). A reminder is booked up to two
/// weeks early and only seen if nothing was logged since, so each text is
/// worked out for its own day, as if nothing more is logged before it.
typedef ReminderText = ({String title, String body});

/// The weekly check-in's settings, for the day it's due (N2).
typedef CheckInPlan = ({
  int weekday,
  String goalStart,
  String? lastCheckIn,
  String? resumed,
});

/// An exercise as a workout reminder describes it: [last] is the sets of
/// its last finished workout.
typedef LiftFacts = ({String name, Equipment equipment, List<LoggedSet> last});

/// Everything the texts are made from, besides the split and the settings.
class ReminderFacts {
  const ReminderFacts({
    this.weighIns = const [],
    this.breaks = const [],
    this.goal,
    this.checkIn,
    this.lifts = const {},
  });

  /// Every weigh-in, oldest first.
  final List<WeightPoint> weighIns;
  final List<Break> breaks;
  final ({GoalType type, double rateKgPerWeek})? goal;

  /// Null with adaptive targets off.
  final CheckInPlan? checkIn;

  /// By exercise ID. Only the first exercise of each day is needed.
  final Map<String, LiftFacts> lifts;

  Set<String> get weighInDates => {for (final w in weighIns) w.date};
}

String _plural(int n, String one) => '$n $one${n == 1 ? '' : 's'}';

/// The weigh-in reminder for [day]. The first that fits: check-in day, a
/// streak, the weight trend, or plain.
ReminderText weighInText(
  DateTime day,
  ReminderFacts facts, {
  Set<int> offDays = const {},
}) {
  const title = 'Time to weigh in';
  final date = isoDay(day);

  if (facts.checkIn case final c?
      when c.weekday == day.weekday &&
          checkInDue(
            today: date,
            weekday: c.weekday,
            goalStart: c.goalStart,
            lastCheckIn: c.lastCheckIn,
            resumed: c.resumed,
          )) {
    // Says nothing about being ready: a check-in needs full days of food
    // logged too, and reminders don't follow meals.
    final from = windowStart(
      today: date,
      goalStart: c.goalStart,
      resumed: c.resumed,
    );
    final short =
        minWeighIns -
        facts.weighIns.where((w) => w.date.compareTo(from) >= 0).length;
    return short > 0
        ? (
            title: title,
            body:
                'Your check-in needs $short more weigh-in${short == 1 ? '' : 's'}.',
          )
        : (title: 'It\'s check-in day', body: 'Weigh in, then open Today.');
  }

  final streak = weighInStreak(
    facts.weighInDates,
    before: day,
    offDays: offDays,
    breaks: facts.breaks,
  );
  final daily = offDays.isEmpty;
  if (streak >= 3) {
    return (
      title: title,
      body:
          '${daily ? 'Your $streak-day streak is' : 'Your $streak weigh-ins in a row are'} '
          'on the line. 10 seconds on the scale saves '
          '${daily ? 'it' : 'them'}.',
    );
  }
  if (streak > 0) {
    return (
      title: title,
      body: daily
          ? 'Day ${streak + 1} of weighing in. Keep it going.'
          : 'This makes ${streak + 1} weigh-ins in a row. Keep it going.',
    );
  }
  return (title: title, body: _trend(day, facts) ?? 'Best before breakfast.');
}

/// "Down about 0.6 kg a week. On track for your goal.", from the same days
/// and the same line as Progress; null without a trend.
String? _trend(DateTime day, ReminderFacts facts) {
  final goal = facts.goal;
  if (goal == null) return null;
  final from = addDays(isoDay(day), 1 - progressWindowDays);
  final rate = kgPerWeek([
    for (final w in facts.weighIns)
      if (w.date.compareTo(from) >= 0) w,
  ]);
  if (rate == null) return null;
  final change = rate.abs() < 0.05
      ? 'Your weight is steady'
      : '${rate < 0 ? 'Down' : 'Up'} about ${rate.abs().toStringAsFixed(1)} kg '
            'a week';
  final holding = goal.type == GoalType.maintain || goal.rateKgPerWeek <= 0;
  final onTrack = paceFor(goal.type, goal.rateKgPerWeek, rate) == Pace.onTrack;
  return '$change. ${onTrack
      ? 'On track for your goal.'
      : holding
      ? 'Your goal is to hold steady.'
      : 'Your goal is ${kgLabel(goal.rateKgPerWeek)} kg.'}';
}

/// The workout reminder for [planned] on [day]: its first exercise with
/// what to aim for, or the length of the session when it's new. A streak
/// of full weeks is added while this week has no missed day either.
ReminderText workoutText(
  DateTime day,
  DayDraft planned,
  SplitDraft split,
  List<DoneSession> sessions,
  ReminderFacts facts,
) {
  final deload = isDeload(split, day);
  final weeks = workoutWeekStreak(
    split,
    sessions,
    day: day,
    breaks: facts.breaks,
  );
  return (
    title: 'Workout today: ${planned.name}',
    body: [
      _preview(planned, facts, deload: deload) ??
          _length(planned, deload: deload),
      if (weeks >= 2 &&
          onScheduleBefore(day, split, sessions, breaks: facts.breaks))
        '$weeks weeks without missing a session.',
    ].join(' '),
  );
}

/// "Bench Press 3 × 6–8. Last time you hit every rep, so try 62.5 kg."
/// Loads come from the same rules as the workout screen. Null when the
/// first exercise has never been done.
String? _preview(DayDraft day, ReminderFacts facts, {required bool deload}) {
  final t = day.exercises.firstOrNull;
  final lift = facts.lifts[t?.exerciseId];
  if (t == null || lift == null || lift.last.isEmpty) return null;
  final increase = deload
      ? null
      : suggestIncrease(
          previous: lift.last,
          targetSets: t.sets,
          repMax: t.repMax,
          equipment: lift.equipment,
        );
  final kg = suggestedLoad(
    setNo: 1,
    previous: lift.last,
    increase: increase,
    targetKg: t.loadKg,
  );
  final reps = t.repMin == t.repMax ? '${t.repMin}' : '${t.repMin}–${t.repMax}';
  final sets = '${lift.name} ${deload ? deloadSets(t.sets) : t.sets} × $reps';
  // 0 kg is bodyweight with nothing added.
  final load = kg == null || kg <= 0 ? null : '${kgLabel(kg)} kg';
  if (increase != null) {
    return '$sets. Last time you hit every rep, so try $load.';
  }
  return '${deload ? 'Lighter week: ' : ''}$sets'
      '${load == null ? '' : ' at $load'}.';
}

String _length(DayDraft day, {required bool deload}) {
  if (day.exercises.isEmpty) return 'Tap to start it.';
  final plan = day.copy();
  if (deload) {
    for (final e in plan.exercises) {
      e.sets = deloadSets(e.sets);
    }
  }
  return '${_plural(plan.exercises.length, 'exercise')}, about '
      '${estimateMinutes(plan)} minutes.';
}

/// Said once, right after the weigh-in that reached [streak] (wording C).
String weighInMilestoneText(int streak, {required bool daily}) =>
    '${daily ? '$streak days of weigh-ins' : '$streak weigh-ins'} in a row. '
    '${switch (streak) {
      >= 100 => 'That\'s rare.',
      >= 30 => 'That\'s a habit now.',
      _ => 'Good start.',
    }}';

/// Said once, after the workout that completed the last of [weeks].
String workoutMilestoneText(int weeks) =>
    '$weeks weeks without missing a session. ${switch (weeks) {
      >= 26 => 'That\'s half a year.',
      >= 12 => 'That\'s a habit now.',
      _ => 'Good start.',
    }}';
