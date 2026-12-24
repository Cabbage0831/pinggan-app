import '../data/database.dart';
import '../data/queries.dart';
import 'reminder_text.dart';
import 'splits.dart';

/// One reminder as Settings shows it (FR-NOTIF-1, 2, 3, 4).
class ReminderSetting {
  const ReminderSetting({
    required this.kind,
    this.slot,
    required this.minuteOfDay,
    required this.enabled,
    this.dayMinutes = const {},
    this.offDays = const {},
  });

  final ReminderKind kind;
  final MealSlot? slot;

  /// When it comes, in minutes after midnight, on days without their own
  /// time in [dayMinutes].
  final int minuteOfDay;
  final bool enabled;

  /// Weekdays (1 = Monday) with a time of their own.
  final Map<int, int> dayMinutes;

  /// Weekdays without it.
  final Set<int> offDays;

  int minuteOn(int weekday) => dayMinutes[weekday] ?? minuteOfDay;
}

/// Meals with a reminder, in the order Settings lists them.
const reminderMeals = [MealSlot.breakfast, MealSlot.lunch, MealSlot.dinner];

/// The workout reminder comes this long before the workout.
const workoutLeadMinutes = 60;

/// The follow-up comes this long after the workout's time, if none was
/// started, and never later than [latestFollowUpMinute] (23:00).
const followUpDelayMinutes = 120;
const latestFollowUpMinute = 23 * 60;

/// The time each reminder starts at, in minutes after midnight.
int defaultReminderMinute(ReminderKind kind, MealSlot? slot) =>
    switch ((kind, slot)) {
      (ReminderKind.meal, MealSlot.breakfast) => 8 * 60,
      (ReminderKind.meal, MealSlot.lunch) => 13 * 60,
      (ReminderKind.meal, _) => 19 * 60 + 30,
      (ReminderKind.weighIn, _) => 7 * 60 + 30,
      // An hour before a 19:00 workout.
      (ReminderKind.workout, _) => 18 * 60,
      // Not a time of their own: one follows the workout's, one a spend.
      (ReminderKind.workoutFollowUp || ReminderKind.budget, _) => 0,
    };

/// The workout's time for a reminder that comes at [minuteOfDay]. Before
/// schema 8 a reminder could be set after 23:00; its workout shows as 23:59.
int workoutMinute(int minuteOfDay) =>
    (minuteOfDay + workoutLeadMinutes).clamp(0, 24 * 60 - 1);

/// When to remind for a workout at [workout], or null before 1:00, when an
/// hour earlier is the day before.
int? workoutReminderMinute(int workout) =>
    workout < workoutLeadMinutes ? null : workout - workoutLeadMinutes;

/// Every reminder Settings shows, from the stored rows. Ones never set
/// are off: reminders are opt-in. The follow-up is part of the workout
/// reminder, so it's on with it until turned off.
List<ReminderSetting> reminderSettings(List<Reminder> rows) {
  ReminderSetting of(ReminderKind kind, [MealSlot? slot]) {
    final mine = rows.where((r) => r.kind == kind && r.slot == slot);
    final r = mine.where((r) => r.weekday == null).firstOrNull;
    return ReminderSetting(
      kind: kind,
      slot: slot,
      minuteOfDay: r?.minuteOfDay ?? defaultReminderMinute(kind, slot),
      enabled: r?.enabled ?? false,
      dayMinutes: {
        for (final d in mine)
          if ((d.weekday, d.minuteOfDay) case (final w?, final m?)) w: m,
      },
      offDays: {
        for (final d in mine)
          if (d.weekday case final w? when !d.enabled) w,
      },
    );
  }

  final workout = of(ReminderKind.workout);
  final followUp = rows
      .where((r) => r.kind == ReminderKind.workoutFollowUp)
      .firstOrNull;
  return [
    for (final m in reminderMeals) of(ReminderKind.meal, m),
    of(ReminderKind.weighIn),
    workout,
    ReminderSetting(
      kind: ReminderKind.workoutFollowUp,
      minuteOfDay: 0,
      enabled: workout.enabled && (followUp?.enabled ?? true),
    ),
    of(ReminderKind.budget),
  ];
}

/// What a tapped notification opens. Stored in it by name.
enum ReminderTap { weighIn, workout }

/// A notification to book: once at [at], or every day at that time when
/// [daily].
class ReminderPlan {
  const ReminderPlan({
    required this.id,
    required this.title,
    required this.body,
    required this.at,
    this.daily = false,
    this.tap,
  });

  /// Notification IDs [reminderIdFirst]–[reminderIdLast] belong to
  /// reminders, so they can be replaced without touching the rest timer.
  final int id;
  final String title;
  final String body;
  final DateTime at;
  final bool daily;

  /// Null just opens the app.
  final ReminderTap? tap;

  @override
  String toString() => 'ReminderPlan($id, $title, $at${daily ? ' daily' : ''})';
}

const reminderIdFirst = 2000;
const reminderIdLast = 2199;

/// First IDs of the reminders booked a day at a time; [bookedDays] each,
/// one per date (see [reminderIdOn]).
const workoutReminderIds = 2100;
const followUpReminderIds = 2120;
const weighInReminderIds = 2140;

/// The last notice, when the app hasn't been opened for [bookedDays].
const pausedNoticeId = 2160;

/// The budget alert's notification ID; it shows at once, never repeats.
const budgetAlertId = 2190;

/// Days booked ahead, today included.
const bookedDays = 14;

/// The ID for [date] in the block starting at [first]. A date keeps its ID
/// whatever day it's booked on, so logging can take back today's.
int reminderIdOn(int first, DateTime date) =>
    first + dayNumber(date) % bookedDays;

/// Whether [id] is a notification that goes stale: booked for one date, or
/// the paused notice.
bool isDatedReminder(int id) =>
    id >= workoutReminderIds && id <= pausedNoticeId;

/// What should be booked, and which dated notifications may stay on screen
/// if they're showing already.
typedef ReminderBookings = ({List<ReminderPlan> plans, Set<int> keepShowing});

/// Works out every booking as of [now].
///
/// Meals repeat daily. Weigh-ins and workouts are booked one by one for
/// [bookedDays], leaving out what's logged, because a repeating alarm can't
/// skip a day. Everything is worked out again whenever something is logged
/// or the app is opened, so a notification is only ever seen if nothing has
/// changed since: its text must be true in that case.
///
/// [sessions] are the ones started (a started workout isn't chased), and
/// [facts] what else the texts are made from. [quiet] holds back weigh-in and
/// workout reminders during a break (N3).
ReminderBookings reminderBookings({
  required List<ReminderSetting> settings,
  required SplitDraft? split,
  required List<DoneSession> sessions,
  required ReminderFacts facts,
  required bool quiet,
  required DateTime now,
}) {
  final plans = <ReminderPlan>[];
  final keep = <int>{};
  ReminderSetting of(ReminderKind kind) =>
      settings.firstWhere((s) => s.kind == kind);

  for (final s in settings) {
    if (s.kind == ReminderKind.meal && s.enabled) {
      plans.add(
        ReminderPlan(
          id: reminderIdFirst + s.slot!.index,
          title: 'Log your ${_meal(s.slot!)}',
          body: 'Add what you ate so today\'s totals stay right.',
          at: nextOccurrence(now, s.minuteOfDay),
          daily: true,
        ),
      );
    }
  }
  if (quiet) return (plans: plans, keepShowing: keep);

  /// Books [day]'s notification if its time is still to come. Today's may
  /// stay on screen if it has come already.
  void book(
    int first,
    DateTime day,
    int minute, {
    required String title,
    required String body,
    required ReminderTap tap,
  }) {
    final id = reminderIdOn(first, day);
    final at = _at(day, minute);
    if (at.isAfter(now)) {
      plans.add(
        ReminderPlan(id: id, title: title, body: body, at: at, tap: tap),
      );
    }
    if (dayNumber(day) == dayNumber(now)) keep.add(id);
  }

  final weighIn = of(ReminderKind.weighIn);
  final workout = of(ReminderKind.workout);
  final followUp = of(ReminderKind.workoutFollowUp);
  final weighIns = facts.weighInDates;
  final started = {for (final s in sessions) s.date};
  final days = [
    for (var i = 0; i < bookedDays; i++)
      DateTime(now.year, now.month, now.day + i),
  ];

  if (weighIn.enabled) {
    for (final day in days) {
      if (weighIn.offDays.contains(day.weekday)) continue;
      if (weighIns.contains(isoDay(day))) continue;
      final text = weighInText(day, facts, offDays: weighIn.offDays);
      book(
        weighInReminderIds,
        day,
        weighIn.minuteOn(day.weekday),
        title: text.title,
        body: text.body,
        tap: ReminderTap.weighIn,
      );
    }
  }
  if (workout.enabled && split != null) {
    for (final day in days) {
      if (started.contains(isoDay(day))) continue;
      // As if that day were today: with rolling on, a workout nobody has
      // started by then is still the next one up.
      final planned = weekSchedule(
        split,
        today: day,
        finished: sessions,
      )[day.weekday - 1]?.day;
      if (planned == null || planned.isRest) continue;
      final minute = workout.minuteOn(day.weekday);
      final text = workoutText(day, planned, split, sessions, facts);
      book(
        workoutReminderIds,
        day,
        minute,
        title: text.title,
        body: text.body,
        tap: ReminderTap.workout,
      );
      final late = minute + workoutLeadMinutes + followUpDelayMinutes;
      if (!followUp.enabled || late > latestFollowUpMinute) continue;
      book(
        followUpReminderIds,
        day,
        late,
        title: 'Still time for ${planned.name} today',
        body: split.rollMissedDays
            ? 'Start it now, or it moves to your next training day.'
            : 'Tap to start it.',
        tap: ReminderTap.workout,
      );
    }
  }

  final trains =
      workout.enabled &&
      (split?.trainingDays.any((d) => d.weekday != null) ?? false);
  if (weighIn.enabled || trains) {
    final last = DateTime(now.year, now.month, now.day + bookedDays);
    plans.add(
      ReminderPlan(
        id: pausedNoticeId,
        title: 'Reminders are paused',
        body:
            'Weigh-in and workout reminders stop after two weeks away. Open '
            'Pinggan to keep them going.',
        at: _at(last, (weighIn.enabled ? weighIn : workout).minuteOfDay),
      ),
    );
  }
  return (plans: plans, keepShowing: keep);
}

DateTime _at(DateTime day, int minuteOfDay) =>
    DateTime(day.year, day.month, day.day, minuteOfDay ~/ 60, minuteOfDay % 60);

String _meal(MealSlot s) => switch (s) {
  MealSlot.breakfast => 'breakfast',
  MealSlot.lunch => 'lunch',
  MealSlot.dinner => 'dinner',
  MealSlot.snack => 'snack',
  MealSlot.preWorkout => 'pre-workout meal',
  MealSlot.postWorkout => 'post-workout meal',
};

/// The budget level reached, for alerts at 80% and 100% (FR-NOTIF-3), or
/// null below 80% or with no budget.
int? budgetAlertLevel(double spentRm, double? budgetRm) {
  if (budgetRm == null || budgetRm <= 0) return null;
  if (spentRm >= budgetRm) return 100;
  if (spentRm >= budgetRm * 0.8) return 80;
  return null;
}

/// The next time [minuteOfDay] comes round after [now]: today if still to
/// come.
DateTime nextOccurrence(DateTime now, int minuteOfDay) {
  final today = _at(now, minuteOfDay);
  return today.isAfter(now)
      ? today
      : _at(DateTime(now.year, now.month, now.day + 1), minuteOfDay);
}

/// 480 → "8:00", 1170 → "19:30".
String minuteLabel(int minuteOfDay) =>
    '${minuteOfDay ~/ 60}:${(minuteOfDay % 60).toString().padLeft(2, '0')}';
