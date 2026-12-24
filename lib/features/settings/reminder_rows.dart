import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/notifications.dart';
import '../../app/providers.dart';
import '../../app/reminders.dart';
import '../../data/database.dart';
import '../../data/settings_queries.dart';
import '../../domain/reminders.dart';
import '../../domain/splits.dart';
import '../../theme/app_theme.dart';
import '../common/widgets.dart';

/// Asks for a time, in minutes after midnight; null if cancelled.
Future<int?> pickMinute(BuildContext context, int current) async {
  final t = await showTimePicker(
    context: context,
    initialTime: TimeOfDay(hour: current ~/ 60, minute: current % 60),
  );
  return t == null ? null : t.hour * 60 + t.minute;
}

/// Why a workout before 1:00 can't have a reminder.
const workoutTooEarly =
    'Pick 1:00 or later, so the reminder comes on the same day.';

/// Asks for permission to notify, for a reminder being turned on. Says so
/// if the phone refuses, and returns false.
Future<bool> allowReminders(BuildContext context, WidgetRef ref) async {
  final allowed = await ref.read(reminderSchedulerProvider).ensurePermission();
  if (!context.mounted) return allowed;
  ref.invalidate(notificationsEnabledProvider);
  if (!allowed) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text(
          'Notifications are off for Pinggan. Turn them on in the '
          'phone\'s settings to get reminders.',
        ),
      ),
    );
  }
  return allowed;
}

/// "Every day" or "Mon, Wed, Fri".
String weighInDaysLabel(Set<int> offDays) => offDays.isEmpty
    ? 'Every day'
    : [
        for (var w = 1; w <= 7; w++)
          if (!offDays.contains(w)) weekdayShort(w),
      ].join(', ');

/// The split's days with a place on the calendar, Monday first.
List<DayDraft> _scheduledDays(SplitDraft? split) =>
    [...?split?.trainingDays.where((d) => d.weekday != null)]
      ..sort((a, b) => a.weekday!.compareTo(b.weekday!));

/// A reminder: tap the row to change when it comes, the switch to turn it
/// on or off (FR-NOTIF-4).
class ReminderRow extends ConsumerWidget {
  const ReminderRow(this.r, {super.key, required this.budgetSet});
  final ReminderSetting r;
  final bool budgetSet;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = Theme.of(context).textTheme;
    final db = ref.read(databaseProvider);

    Future<void> save({int? minute, bool? enabled}) => db.saveReminder(
      r.kind,
      r.slot,
      minuteOfDay: minute ?? r.minuteOfDay,
      enabled: enabled ?? r.enabled,
    );

    Future<void> toggle(bool on) async {
      if (on && !await allowReminders(context, ref)) return;
      await save(enabled: on);
    }

    Future<void> pickMealTime() async {
      final minute = await pickMinute(context, r.minuteOfDay);
      if (minute != null) await save(minute: minute);
    }

    Future<void> openSheet(Widget sheet) => showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => sheet,
    );

    final (label, time, sub, onTap) = switch (r.kind) {
      ReminderKind.meal => (
        slotName(r.slot!),
        minuteLabel(r.minuteOfDay),
        null,
        pickMealTime,
      ),
      ReminderKind.weighIn => (
        'Weigh-In',
        minuteLabel(r.minuteOfDay),
        weighInDaysLabel(r.offDays),
        () => openSheet(const WeighInReminderSheet()),
      ),
      ReminderKind.workout => (
        'Workout',
        '1 h before',
        _workoutTimes(_scheduledDays(ref.watch(activeSplitProvider).value)),
        () => openSheet(const WorkoutReminderSheet()),
      ),
      ReminderKind.workoutFollowUp => (
        'Workout Follow-Up',
        null,
        '2 h after, if you haven\'t started',
        null,
      ),
      ReminderKind.budget => (
        'Budget Alerts',
        null,
        budgetSet
            ? 'At 80% and 100% of your weekly budget'
            : 'Set a weekly food budget first',
        null,
      ),
    };
    final canSwitch = switch (r.kind) {
      ReminderKind.budget => budgetSet,
      // Part of the workout reminder: off, and stays off, without it.
      ReminderKind.workoutFollowUp =>
        ref
                .watch(remindersProvider)
                .value
                ?.any((s) => s.kind == ReminderKind.workout && s.enabled) ??
            false,
      _ => true,
    };

    return InkWell(
      onTap: onTap,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 56),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 6, 12, 6),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text.rich(
                      TextSpan(
                        text: label,
                        children: [
                          if (time != null)
                            TextSpan(
                              text: ' · $time',
                              style: TextStyle(color: context.colors.textMuted),
                            ),
                        ],
                      ),
                      style: text.bodyLarge,
                    ),
                    if (sub != null) Text(sub, style: text.bodySmall),
                  ],
                ),
              ),
              Semantics(
                label: '$label reminder',
                child: Switch(
                  value: r.enabled,
                  onChanged: canSwitch ? toggle : null,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// "Training days at 19:00", or that they differ.
  String _workoutTimes(List<DayDraft> days) {
    final times = {for (final d in days) r.minuteOn(d.weekday!)};
    return switch (times.length) {
      0 => 'On your training days',
      1 => 'Training days at ${minuteLabel(workoutMinute(times.single))}',
      _ => 'Training days, at different times',
    };
  }
}

/// A title and a tappable time.
class ReminderTimeRow extends StatelessWidget {
  const ReminderTimeRow({
    super.key,
    required this.label,
    required this.minute,
    this.onTap,
  });
  final String label;
  final int minute;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => ListTile(
    contentPadding: EdgeInsets.zero,
    title: Text(label),
    trailing: Text(
      minuteLabel(minute),
      style: Theme.of(context).textTheme.titleMedium,
    ),
    onTap: onTap,
  );
}

/// The sheets' frame: a title over [children].
class _Sheet extends StatelessWidget {
  const _Sheet({required this.title, required this.children});
  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => SafeArea(
    child: SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 8,
        children: [
          Text(title, style: Theme.of(context).textTheme.titleLarge),
          ...children,
          const SizedBox(height: 4),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Done'),
          ),
        ],
      ),
    ),
  );
}

ReminderSetting? _watchReminder(WidgetRef ref, ReminderKind kind) => ref
    .watch(remindersProvider)
    .value
    ?.where((r) => r.kind == kind)
    .firstOrNull;

/// The weigh-in reminder's time and days. Changes save as they're made.
class WeighInReminderSheet extends ConsumerWidget {
  const WeighInReminderSheet({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final r = _watchReminder(ref, ReminderKind.weighIn);
    if (r == null) return const SizedBox.shrink();
    final db = ref.read(databaseProvider);

    Future<void> setDay(int weekday, bool on) => on
        ? db.clearReminderDay(r.kind, weekday)
        : db.saveReminder(
            r.kind,
            null,
            weekday: weekday,
            minuteOfDay: r.minuteOfDay,
            enabled: false,
          );

    return _Sheet(
      title: 'Weigh-In Reminder',
      children: [
        ReminderTimeRow(
          label: 'Time',
          minute: r.minuteOfDay,
          onTap: () async {
            final minute = await pickMinute(context, r.minuteOfDay);
            if (minute == null) return;
            await db.saveReminder(
              r.kind,
              null,
              minuteOfDay: minute,
              enabled: r.enabled,
            );
          },
        ),
        Wrap(
          spacing: 8,
          runSpacing: 4,
          children: [
            for (var w = 1; w <= 7; w++)
              FilterChip(
                label: Text(weekdayShort(w)),
                tooltip: weekdayName(w),
                selected: !r.offDays.contains(w),
                // The last day stays on; the switch in Settings turns the
                // whole reminder off.
                onSelected: r.offDays.length == 6 && !r.offDays.contains(w)
                    ? null
                    : (on) => setDay(w, on),
              ),
          ],
        ),
        Text(
          'Days you\'ve already weighed in are skipped. At least one day '
          'stays on.',
          style: Theme.of(context).textTheme.bodySmall,
        ),
      ],
    );
  }
}

/// The workout time for each training day; the reminder comes an hour
/// before. Changes save as they're made.
class WorkoutReminderSheet extends ConsumerStatefulWidget {
  const WorkoutReminderSheet({super.key});

  @override
  ConsumerState<WorkoutReminderSheet> createState() =>
      _WorkoutReminderSheetState();
}

class _WorkoutReminderSheetState extends ConsumerState<WorkoutReminderSheet> {
  String? _problem;

  /// Asks for a workout time and returns when to remind for it. Null if
  /// cancelled, or too early for a reminder the same day.
  Future<int?> _pick(int reminderMinute) async {
    final workout = await pickMinute(context, workoutMinute(reminderMinute));
    if (workout == null || !mounted) return null;
    final minute = workoutReminderMinute(workout);
    setState(() => _problem = minute == null ? workoutTooEarly : null);
    return minute;
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final r = _watchReminder(ref, ReminderKind.workout);
    if (r == null) return const SizedBox.shrink();
    final days = _scheduledDays(ref.watch(activeSplitProvider).value);
    final db = ref.read(databaseProvider);

    Future<void> pickUsual() async {
      final minute = await _pick(r.minuteOfDay);
      if (minute == null) return;
      await db.saveReminder(
        r.kind,
        null,
        minuteOfDay: minute,
        enabled: r.enabled,
      );
    }

    Future<void> pickFor(int weekday) async {
      final minute = await _pick(r.minuteOn(weekday));
      if (minute == null) return;
      // The usual time again: the day follows it from now on.
      if (minute == r.minuteOfDay) {
        return db.clearReminderDay(r.kind, weekday);
      }
      await db.saveReminder(
        r.kind,
        null,
        weekday: weekday,
        minuteOfDay: minute,
        enabled: true,
      );
    }

    return _Sheet(
      title: 'Workout Times',
      children: [
        Text(
          days.isEmpty
              ? 'Pick a split with training days first. Reminders start then.'
              : 'You\'re reminded an hour before. Days you\'ve already '
                    'started a workout are skipped.',
          style: text.bodySmall,
        ),
        ReminderTimeRow(
          label: 'Usual Time',
          minute: workoutMinute(r.minuteOfDay),
          onTap: pickUsual,
        ),
        for (final d in days)
          ReminderTimeRow(
            label: '${weekdayName(d.weekday!)} · ${d.name}',
            minute: workoutMinute(r.minuteOn(d.weekday!)),
            onTap: () => pickFor(d.weekday!),
          ),
        if (_problem case final p?)
          Text(
            p,
            style: text.bodySmall?.copyWith(color: context.colors.danger),
          ),
      ],
    );
  }
}
