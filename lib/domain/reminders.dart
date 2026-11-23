import '../data/database.dart';
import 'splits.dart';

/// One reminder as Settings shows it (FR-NOTIF-1, 2, 3, 4).
typedef ReminderSetting = ({
  ReminderKind kind,
  MealSlot? slot,
  int minuteOfDay,
  bool enabled,
});

/// Meals with a reminder, in the order Settings lists them.
const reminderMeals = [MealSlot.breakfast, MealSlot.lunch, MealSlot.dinner];

/// The time each reminder starts at, in minutes after midnight.
int defaultReminderMinute(ReminderKind kind, MealSlot? slot) =>
    switch ((kind, slot)) {
      (ReminderKind.meal, MealSlot.breakfast) => 8 * 60,
      (ReminderKind.meal, MealSlot.lunch) => 13 * 60,
      (ReminderKind.meal, _) => 19 * 60 + 30,
      (ReminderKind.workout, _) => 18 * 60,
      (ReminderKind.budget, _) => 0,
    };

/// Every reminder Settings shows, from the stored rows. Ones never set
/// are off: reminders are opt-in.
List<ReminderSetting> reminderSettings(List<Reminder> rows) {
  ReminderSetting of(ReminderKind kind, MealSlot? slot) {
    final r = rows.where((r) => r.kind == kind && r.slot == slot).firstOrNull;
    return (
      kind: kind,
      slot: slot,
      minuteOfDay: r?.minuteOfDay ?? defaultReminderMinute(kind, slot),
      enabled: r?.enabled ?? false,
    );
  }

  return [
    for (final m in reminderMeals) of(ReminderKind.meal, m),
    of(ReminderKind.workout, null),
    of(ReminderKind.budget, null),
  ];
}

/// A notification to repeat: every day, or every week on [weekday]
/// (1 = Monday).
class ReminderPlan {
  const ReminderPlan({
    required this.id,
    required this.title,
    required this.body,
    required this.minuteOfDay,
    this.weekday,
  });

  /// Notification IDs [reminderIdFirst]–[reminderIdLast] belong to
  /// reminders, so they can be replaced without touching the rest timer.
  final int id;
  final String title;
  final String body;
  final int minuteOfDay;
  final int? weekday;

  @override
  bool operator ==(Object other) =>
      other is ReminderPlan &&
      other.id == id &&
      other.title == title &&
      other.body == body &&
      other.minuteOfDay == minuteOfDay &&
      other.weekday == weekday;

  @override
  int get hashCode => Object.hash(id, title, body, minuteOfDay, weekday);

  @override
  String toString() =>
      'ReminderPlan($id, $title, ${weekday ?? 'daily'} @ $minuteOfDay)';
}

const reminderIdFirst = 2000;
const reminderIdLast = 2199;

/// The budget alert's notification ID; it shows at once, never repeats.
const budgetAlertId = 2190;

/// The repeating notifications for [settings]: one a day per meal
/// reminder on, and one per training weekday of [split] for the workout
/// reminder (FR-NOTIF-2). Unscheduled and rest days get none.
List<ReminderPlan> reminderPlans(
  List<ReminderSetting> settings,
  SplitDraft? split,
) => [
  for (final s in settings)
    if (s.enabled)
      ...switch (s.kind) {
        ReminderKind.meal => [
          ReminderPlan(
            id: reminderIdFirst + s.slot!.index,
            title: 'Log your ${_meal(s.slot!)}',
            body: 'Add what you ate so today\'s totals stay right.',
            minuteOfDay: s.minuteOfDay,
          ),
        ],
        ReminderKind.workout => [
          for (final d in split?.days ?? const <DayDraft>[])
            if (!d.isRest && d.weekday != null)
              ReminderPlan(
                id: reminderIdFirst + 100 + d.weekday!,
                title: 'Workout today: ${d.name}',
                body: 'Start it from the Workout tab.',
                minuteOfDay: s.minuteOfDay,
                weekday: d.weekday,
              ),
        ],
        ReminderKind.budget => const <ReminderPlan>[],
      },
];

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

/// The next time [minuteOfDay] comes round after [now] (today if still to
/// come), on [weekday] when given.
DateTime nextOccurrence(DateTime now, int minuteOfDay, {int? weekday}) {
  var at = DateTime(
    now.year,
    now.month,
    now.day,
    minuteOfDay ~/ 60,
    minuteOfDay % 60,
  );
  if (!at.isAfter(now)) {
    at = DateTime(at.year, at.month, at.day + 1, at.hour, at.minute);
  }
  if (weekday != null) {
    final ahead = (weekday - at.weekday) % 7;
    at = DateTime(at.year, at.month, at.day + ahead, at.hour, at.minute);
  }
  return at;
}

/// 480 → "8:00", 1170 → "19:30".
String minuteLabel(int minuteOfDay) =>
    '${minuteOfDay ~/ 60}:${(minuteOfDay % 60).toString().padLeft(2, '0')}';
