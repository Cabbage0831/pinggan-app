import 'package:clock/clock.dart';
import 'package:drift/drift.dart' show Value;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/providers.dart';
import '../../data/database.dart';
import '../../data/queries.dart';
import '../../domain/reminders.dart';
import '../../domain/targets.dart';
import '../../theme/app_theme.dart';
import '../common/widgets.dart';
import '../settings/reminder_rows.dart';
import 'step_header.dart';

/// Onboarding step 4 (R6, N1): whether to be reminded about weigh-ins and
/// workouts. Saves everything from the four steps at once: the app opens
/// as soon as there's a profile, so nothing can be saved before this.
class RemindersStepScreen extends ConsumerStatefulWidget {
  const RemindersStepScreen({
    super.key,
    required this.body,
    required this.state,
    required this.district,
    required this.budgetRm,
    required this.goalType,
    required this.targets,
    required this.limitOverrideAck,
  });
  final BodyInput body;
  final String state;
  final String district;
  final double? budgetRm;
  final GoalType goalType;
  final Targets targets;
  final bool limitOverrideAck;

  @override
  ConsumerState<RemindersStepScreen> createState() =>
      _RemindersStepScreenState();
}

class _RemindersStepScreenState extends ConsumerState<RemindersStepScreen> {
  /// The reminders switched on.
  final _on = <ReminderKind>{};

  /// When each comes, in minutes after midnight.
  final _minutes = {
    for (final k in const [ReminderKind.weighIn, ReminderKind.workout])
      k: defaultReminderMinute(k, null),
  };
  bool _saving = false;
  String? _problem;

  Future<void> _toggle(ReminderKind kind, bool on) async {
    if (on && !await allowReminders(context, ref)) return;
    if (!mounted) return;
    setState(() {
      on ? _on.add(kind) : _on.remove(kind);
      // About a time that's no longer shown.
      if (kind == ReminderKind.workout) _problem = null;
    });
  }

  Future<void> _pickWeighIn() async {
    final minute = await pickMinute(context, _minutes[ReminderKind.weighIn]!);
    if (minute == null || !mounted) return;
    setState(() => _minutes[ReminderKind.weighIn] = minute);
  }

  /// Asks for the workout's time; the reminder comes an hour before.
  Future<void> _pickWorkout() async {
    final workout = await pickMinute(
      context,
      workoutMinute(_minutes[ReminderKind.workout]!),
    );
    if (workout == null || !mounted) return;
    final minute = workoutReminderMinute(workout);
    setState(() {
      _problem = minute == null ? workoutTooEarly : null;
      if (minute != null) _minutes[ReminderKind.workout] = minute;
    });
  }

  Future<void> _save() async {
    setState(() => _saving = true);
    final t = widget.targets;
    final body = widget.body;
    final now = clock.now();
    final today = isoDay(now);
    await ref
        .read(databaseProvider)
        .saveOnboarding(
          profile: ProfilesCompanion.insert(
            sex: body.sex,
            birthYear: now.year - body.age,
            heightCm: body.heightCm,
            activityLevel: body.activity,
            trainingDaysPerWeek: body.trainingDays,
            state: widget.state,
            district: widget.district,
            weeklyBudgetRm: Value(widget.budgetRm),
          ),
          goal: GoalsCompanion.insert(
            type: widget.goalType,
            rateKgPerWeek: t.rateKgPerWeek,
            kcalTarget: t.kcal,
            proteinG: t.proteinG,
            carbG: t.carbG,
            fatG: t.fatG,
            startDate: today,
            limitOverrideAck: Value(widget.limitOverrideAck),
          ),
          weight: BodyMetricsCompanion.insert(
            date: today,
            weightKg: body.weightKg,
          ),
          gettingStarted: true,
          reminders: {for (final k in _on) k: _minutes[k]!},
        );
    // The start gate now shows the app; drop the onboarding pages under it.
    if (mounted) Navigator.of(context).popUntil((r) => r.isFirst);
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
          children: [
            const StepHeader(
              step: 4,
              title: 'Reminders',
              subtitle: 'Both are optional. You can change them in Settings.',
            ),
            const SizedBox(height: 16),
            SectionCard(
              children: [
                _ReminderChoice(
                  label: 'Weigh-In',
                  note: 'Every day, unless you\'ve already weighed in.',
                  timeLabel: 'Time',
                  minute: _minutes[ReminderKind.weighIn]!,
                  on: _on.contains(ReminderKind.weighIn),
                  onToggle: (on) => _toggle(ReminderKind.weighIn, on),
                  onPickTime: _pickWeighIn,
                ),
                if (widget.body.trainingDays > 0) ...[
                  const Divider(height: 1),
                  _ReminderChoice(
                    label: 'Workout',
                    note:
                        'An hour before, on training days. Starts once you '
                        'pick a split.',
                    timeLabel: 'Workout Time',
                    minute: workoutMinute(_minutes[ReminderKind.workout]!),
                    on: _on.contains(ReminderKind.workout),
                    onToggle: (on) => _toggle(ReminderKind.workout, on),
                    onPickTime: _pickWorkout,
                  ),
                ],
                if (_problem case final p?)
                  Text(
                    p,
                    style: text.bodySmall?.copyWith(
                      color: context.colors.danger,
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
      bottomNavigationBar: BottomAction(
        label: 'Start Tracking',
        onPressed: _saving ? null : _save,
      ),
    );
  }
}

/// One reminder's switch, with its time once it's on.
class _ReminderChoice extends StatelessWidget {
  const _ReminderChoice({
    required this.label,
    required this.note,
    required this.timeLabel,
    required this.minute,
    required this.on,
    required this.onToggle,
    required this.onPickTime,
  });
  final String label;
  final String note;
  final String timeLabel;
  final int minute;
  final bool on;
  final ValueChanged<bool> onToggle;
  final VoidCallback onPickTime;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    // Material, so the rows' ripples show on the card.
    return Material(
      type: MaterialType.transparency,
      child: Column(
        children: [
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(label),
            subtitle: Text(note, style: text.bodySmall),
            value: on,
            onChanged: onToggle,
          ),
          if (on)
            ReminderTimeRow(
              label: timeLabel,
              minute: minute,
              onTap: onPickTime,
            ),
        ],
      ),
    );
  }
}
