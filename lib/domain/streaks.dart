import '../data/queries.dart';
import 'splits.dart';

/// Weigh-in and workout streaks (R9). Pure functions over what's logged;
/// nothing about a streak is stored, so fixing or deleting a log fixes the
/// streak too.

/// A break from adaptive targets, 'YYYY-MM-DD', both days included. [to] is
/// null while it's still on. Its days neither break a streak nor add to it.
typedef Break = ({String from, String? to});

bool onBreak(Iterable<Break> breaks, String date) => breaks.any(
  (b) =>
      b.from.compareTo(date) <= 0 &&
      (b.to == null || b.to!.compareTo(date) >= 0),
);

DateTime _plus(DateTime d, int n) => DateTime(d.year, d.month, d.day + n);

/// Reminder days in a row with a weigh-in, up to the last one before [before].
/// 0 when that one was missed. [offDays] (1 = Monday) aren't reminder days.
int weighInStreak(
  Set<String> weighIns, {
  required DateTime before,
  Set<int> offDays = const {},
  Iterable<Break> breaks = const [],
}) {
  if (weighIns.isEmpty) return 0;
  final first = weighIns.reduce((a, b) => a.compareTo(b) <= 0 ? a : b);
  var streak = 0;
  for (var d = _plus(before, -1); ; d = _plus(d, -1)) {
    final date = isoDay(d);
    if (date.compareTo(first) < 0) return streak;
    if (offDays.contains(d.weekday) || onBreak(breaks, date)) continue;
    if (!weighIns.contains(date)) return streak;
    streak++;
  }
}

/// Training days on the calendar each week: what a full week needs.
int trainingDaysAWeek(SplitDraft split) =>
    split.trainingDays.where((d) => d.weekday != null).length;

/// Workouts started from [monday] to the day before [before], breaks left
/// out.
int _startedIn(
  DateTime monday,
  DateTime before,
  List<DoneSession> sessions,
  Iterable<Break> breaks,
) {
  final (from, to) = (isoDay(monday), isoDay(before));
  return sessions
      .where(
        (s) =>
            s.date.compareTo(from) >= 0 &&
            s.date.compareTo(to) < 0 &&
            !onBreak(breaks, s.date),
      )
      .length;
}

/// Full Monday–Sunday weeks in a row with as many workouts started as
/// [split] plans, up to the last one before [day]'s week. Older weeks are
/// judged by today's split: past ones aren't kept. A week cut short by a
/// break neither breaks the streak nor adds to it.
int workoutWeekStreak(
  SplitDraft split,
  List<DoneSession> sessions, {
  required DateTime day,
  Iterable<Break> breaks = const [],
}) {
  final target = trainingDaysAWeek(split);
  if (target == 0 || sessions.isEmpty) return 0;
  final first = sessions
      .map((s) => s.date)
      .reduce((a, b) => a.compareTo(b) <= 0 ? a : b);
  var streak = 0;
  for (var monday = _plus(mondayOf(day), -7); ; monday = _plus(monday, -7)) {
    final next = _plus(monday, 7);
    if (isoDay(next).compareTo(first) <= 0) return streak;
    if (_startedIn(monday, next, sessions, breaks) >= target) {
      streak++;
      continue;
    }
    final cutShort = [for (var i = 0; i < 7; i++) isoDay(_plus(monday, i))]
        .any((d) => onBreak(breaks, d));
    if (!cutShort) return streak;
  }
}

/// Whether every training day of [day]'s week before [day] had its workout.
bool onScheduleBefore(
  DateTime day,
  SplitDraft split,
  List<DoneSession> sessions, {
  Iterable<Break> breaks = const [],
}) {
  final monday = mondayOf(day);
  final due = split.trainingDays.where((d) {
    final w = d.weekday;
    return w != null &&
        w < day.weekday &&
        !onBreak(breaks, isoDay(_plus(monday, w - 1)));
  });
  return _startedIn(monday, day, sessions, breaks) >= due.length;
}

const weighInMilestones = [7, 30, 100];
const workoutMilestones = [4, 12, 26];

/// The weigh-in milestone reached by today's first weigh-in, or null.
/// [weighIns] already has [today]'s.
int? weighInMilestone(
  Set<String> weighIns, {
  required DateTime today,
  Set<int> offDays = const {},
  Iterable<Break> breaks = const [],
}) {
  // A weigh-in on a day off doesn't add to the streak, so it can't be the
  // one that reached it.
  if (offDays.contains(today.weekday) || onBreak(breaks, isoDay(today))) {
    return null;
  }
  final streak = weighInStreak(
    weighIns,
    before: _plus(today, 1),
    offDays: offDays,
    breaks: breaks,
  );
  return weighInMilestones.contains(streak) ? streak : null;
}

/// The milestone in weeks reached by the workout done on [date], when it's
/// the one that completed its week; null otherwise. [sessions] already has
/// it.
int? workoutMilestone(
  SplitDraft split,
  List<DoneSession> sessions, {
  required DateTime date,
  Iterable<Break> breaks = const [],
}) {
  if (onBreak(breaks, isoDay(date))) return null;
  final next = _plus(mondayOf(date), 7);
  final started = _startedIn(mondayOf(date), next, sessions, breaks);
  // More than planned: an earlier workout completed the week.
  if (started != trainingDaysAWeek(split)) return null;
  final weeks = workoutWeekStreak(split, sessions, day: next, breaks: breaks);
  return workoutMilestones.contains(weeks) ? weeks : null;
}
