import 'package:clock/clock.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/providers.dart';
import '../../data/database.dart';
import '../../domain/splits.dart';
import '../../theme/app_theme.dart';
import '../../app/rest_alarm.dart';
import '../../data/queries.dart';
import '../../data/session_queries.dart';
import '../../data/workout_queries.dart';
import '../../domain/training.dart';
import '../common/widgets.dart';
import '../shell/home_shell.dart';
import 'session_screen.dart';
import 'split_editor_screen.dart';

/// The Workout tab: this week's plan, today's session and sets per muscle
/// (FR-SPLIT-5, 6). Before a split is picked, offers the templates
/// (FR-SPLIT-1, 8).
class WorkoutScreen extends ConsumerWidget {
  const WorkoutScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final split = ref.watch(activeSplitProvider);
    final library = ref.watch(exercisesProvider).value ?? const {};
    return switch (split) {
      AsyncData(value: final s?) => _Plan(split: s, library: library),
      AsyncData() => const _PickSplit(),
      AsyncError(:final error) => SafeArea(
        child: Center(child: Text('$error')),
      ),
      _ => const Center(child: CircularProgressIndicator()),
    };
  }
}

Future<void> openSplitEditor(
  BuildContext context,
  SplitDraft draft, {
  bool isNew = false,
}) => Navigator.of(context).push(
  MaterialPageRoute<void>(
    builder: (_) => SplitEditorScreen(draft: draft, isNew: isNew),
  ),
);

/// Starts (or resumes) a session of [day] and opens it (FR-WLOG-1). The
/// first time, asks to send the rest timer's notifications.
Future<void> startSession(
  BuildContext context,
  WidgetRef ref,
  DayDraft day,
) async {
  // Read before the first await: the Workout tab may be gone after it.
  final navigator = Navigator.of(context);
  final db = ref.read(databaseProvider);
  await ref.read(restAlarmProvider).ensurePermission();
  final id = await db.startSession(
    splitDayId: day.id!,
    date: isoDay(clock.now()),
  );
  await navigator.push(
    MaterialPageRoute<void>(builder: (_) => SessionScreen(sessionId: id)),
  );
}

Future<void> resumeSession(BuildContext context, String id) => Navigator.of(
  context,
).push(MaterialPageRoute<void>(builder: (_) => SessionScreen(sessionId: id)));

class _PickSplit extends ConsumerWidget {
  const _PickSplit();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = Theme.of(context).textTheme;
    final days = ref.watch(profileProvider).value?.trainingDaysPerWeek ?? 0;
    final pick = recommendedTemplate(days);
    return TabPage(
      header: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 4,
        children: [
          Text('Workout', style: text.headlineLarge),
          Text(
            'Pick a split to start from. You can change every day, exercise '
            'and target afterwards.',
            style: text.bodySmall,
          ),
        ],
      ),
      children: [
        for (final t in splitTemplates) ...[
          _TemplateCard(
            template: t,
            recommended: t == pick,
            trainingDaysPerWeek: days,
            onTap: () => openSplitEditor(context, t.build(), isNew: true),
          ),
          const SizedBox(height: 8),
        ],
        const SizedBox(height: 4),
        OutlinedButton.icon(
          onPressed: () => openSplitEditor(
            context,
            SplitDraft(
              name: 'My split',
              days: [DayDraft(name: 'Day 1', weekday: DateTime.monday)],
            ),
            isNew: true,
          ),
          icon: const Icon(Icons.add),
          label: const Text('Build Your Own'),
        ),
      ],
    );
  }
}

class _TemplateCard extends StatelessWidget {
  const _TemplateCard({
    required this.template,
    required this.recommended,
    required this.trainingDaysPerWeek,
    required this.onTap,
  });
  final SplitTemplate template;
  final bool recommended;
  final int trainingDaysPerWeek;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Material(
      color: context.colors.surface,
      shape: RoundedRectangleBorder(
        side: BorderSide(
          color: recommended
              ? Theme.of(context).colorScheme.primary
              : context.colors.border,
          width: recommended ? 2 : 1,
        ),
        borderRadius: BorderRadius.circular(AppRadii.card),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadii.card),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 8, 12),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 2,
                  children: [
                    Text(template.name, style: text.titleSmall),
                    Text(template.blurb, style: text.bodySmall),
                    if (recommended)
                      Text(
                        'Fits your $trainingDaysPerWeek training days a week',
                        style: text.labelSmall?.copyWith(
                          color: Theme.of(context).colorScheme.primary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                  ],
                ),
              ),
              Icon(
                Icons.chevron_right,
                color: Theme.of(context).colorScheme.primary,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Plan extends ConsumerWidget {
  const _Plan({required this.split, required this.library});
  final SplitDraft split;
  final Map<String, Exercise> library;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = Theme.of(context).textTheme;
    final now = clock.now();
    final today = now.weekday;
    final monday = mondayOf(now);
    // Rolling counts from the split's start, so read sessions from there.
    final from = switch (queueAnchor(split)) {
      final d? when d.compareTo(isoDay(monday)) < 0 => d,
      _ => isoDay(monday),
    };
    final finished =
        ref
            .watch(
              finishedSessionsProvider((
                from,
                isoDay(DateTime(monday.year, monday.month, monday.day + 6)),
              )),
            )
            .value ??
        const <WorkoutSession>[];
    final sessions = [
      for (final s in finished) (date: s.date, dayId: s.splitDayId),
    ];
    final plan = weekSchedule(split, today: now, finished: sessions);
    final week = [for (final p in plan) p?.day];
    final todays = week[today - 1];
    final done = {
      for (var w = 1; w <= 7; w++)
        if (plan[w - 1]?.done ?? false) w,
    };
    final missed = {
      for (var w = 1; w <= 7; w++)
        if (plan[w - 1]?.missed ?? false) w,
    };
    final open = ref.watch(openSessionProvider).value;
    final doneToday = plan[today - 1]?.done ?? false;
    final block = blockLabel(split, now);
    final blockOver = block == 'block done';
    final deload = isDeload(split, now);
    return TabPage(
      shown: ref.watch(homeTabProvider) == HomeShell.workoutTab,
      header: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // The split is the title, shrunk to fit beside "Edit
                // split" if it's long; "Week 2 of 6" goes under it.
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(split.name, style: text.headlineLarge),
                ),
                if (block != null) ...[
                  const SizedBox(height: 2),
                  Text(_titleCase(block), style: text.titleMedium),
                ],
              ],
            ),
          ),
          // Raised 5 dp off the header's bottom edge.
          Padding(
            padding: const EdgeInsets.only(bottom: 5),
            child: OutlinedButton(
              // White, to stand out on the tinted band.
              style: OutlinedButton.styleFrom(
                backgroundColor: context.colors.surface,
              ),
              onPressed: () => openSplitEditor(context, split.copy()),
              child: const Text('Edit Split'),
            ),
          ),
        ],
      ),
      children: [
        _WeekStrip(week: week, today: today, done: done, missed: missed),
        const SizedBox(height: 14),
        if (blockOver) ...[
          _BlockDoneCard(
            weeks: split.weeks!,
            onStart: () => ref
                .read(databaseProvider)
                .startNewBlock(split.id!, isoDay(monday)),
          ),
          const SizedBox(height: 14),
        ],
        if (open != null)
          _ResumeCard(
            session: open,
            dayName:
                split.days
                    .where((d) => d.id == open.splitDayId)
                    .firstOrNull
                    ?.name ??
                'Workout',
          )
        else if (todays != null && !todays.isRest)
          _TodayCard(
            day: todays,
            library: library,
            doneToday: doneToday,
            deload: deload,
            onStart: () => startSession(context, ref, todays),
          )
        else
          _RestCard(
            next: nextTrainingDay(split, today: now, finished: sessions),
            trainingDays: split.trainingDays.toList(),
            onStart: (d) => startSession(context, ref, d),
          ),
        const SizedBox(height: 14),
        _SetsPerMuscle(split: split, library: library),
      ],
    );
  }
}

/// "deload · week 6 of 6" → "Deload · Week 6 of 6", under the title.
String _titleCase(String block) => block
    .split(' ')
    .map(
      (w) => w == 'of' || w.isEmpty ? w : w[0].toUpperCase() + w.substring(1),
    )
    .join(' ');

class _WeekStrip extends StatelessWidget {
  const _WeekStrip({
    required this.week,
    required this.today,
    this.done = const {},
    this.missed = const {},
  });
  final List<DayDraft?> week;
  final int today;

  /// Weekdays this week with a finished session.
  final Set<int> done;

  /// Training days already past with nothing logged.
  final Set<int> missed;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: context.colors.surface,
        border: Border.all(color: context.colors.border),
        borderRadius: BorderRadius.circular(AppRadii.card),
      ),
      // Equal-height cells, top-aligned: every dot sits on one line however
      // many lines each day's name takes.
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (var w = 1; w <= 7; w++)
              Expanded(
                child: Semantics(
                  label: [
                    weekdayName(w),
                    if (w == today) 'today',
                    week[w - 1]?.name ?? 'nothing planned',
                    if (done.contains(w)) 'done',
                    if (missed.contains(w)) 'missed',
                  ].join(', '),
                  excludeSemantics: true,
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 6),
                    decoration: w == today
                        ? BoxDecoration(
                            color: Theme.of(context)
                                .colorScheme
                                .primaryContainer,
                            borderRadius: BorderRadius.circular(10),
                          )
                        : null,
                    child: Column(
                      spacing: 6,
                      children: [
                        Text(
                          w == today ? 'Today' : weekdayShort(w),
                          style: text.labelSmall?.copyWith(
                            color: w == today
                                ? Theme.of(context).colorScheme.primary
                                : context.colors.textMuted,
                            fontWeight: w == today ? FontWeight.w600 : null,
                          ),
                        ),
                        _dot(
                          context,
                          Theme.of(context).colorScheme.primary,
                          week[w - 1],
                          w == today,
                          done.contains(w),
                          missed.contains(w),
                        ),
                        Text(
                          week[w - 1]?.name ?? '–',
                          maxLines: 2,
                          textAlign: TextAlign.center,
                          overflow: TextOverflow.ellipsis,
                          style: text.labelSmall?.copyWith(
                            fontWeight: week[w - 1]?.isRest == false
                                ? FontWeight.w600
                                : null,
                            color: week[w - 1]?.isRest == false
                                ? (w == today
                                      ? Theme.of(context).colorScheme.primary
                                      : null)
                                : context.colors.textMuted,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  /// A tick once trained; planned training days an open ring; rest and
  /// empty days a grey dot; missed days a quiet grey ✗ (a note, not a
  /// telling-off).
  Widget _dot(
    BuildContext context,
    Color accent,
    DayDraft? day,
    bool today,
    bool trained,
    bool missed,
  ) => missed
      ? Container(
          width: 28,
          height: 28,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(color: context.colors.inputBorder),
          ),
          child: Icon(Icons.close, size: 14, color: context.colors.textMuted),
        )
      : trained
      ? Container(
          width: 28,
          height: 28,
          decoration: BoxDecoration(shape: BoxShape.circle, color: accent),
          child: Icon(
            Icons.check,
            size: 14,
            color: Theme.of(context).colorScheme.onPrimary,
          ),
        )
      : Container(
          width: 28,
          height: 28,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: day == null || day.isRest
                ? context.colors.segmentTrack
                : null,
            border: day == null || day.isRest
                ? null
                : Border.all(
                    color: today ? accent : context.colors.inputBorder,
                    width: today ? 2 : 1,
                  ),
          ),
        );
}

class _TodayCard extends StatelessWidget {
  const _TodayCard({
    required this.day,
    required this.library,
    required this.doneToday,
    required this.onStart,
    this.deload = false,
  });
  final DayDraft day;
  final Map<String, Exercise> library;
  final bool doneToday;

  /// The block's lighter week: half the sets (FR-SPLIT-7).
  final bool deload;
  final VoidCallback onStart;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final n = day.exercises.length;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: accentCardGradient(Theme.of(context).colorScheme),
        borderRadius: BorderRadius.circular(AppRadii.card),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 12,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      [
                        'Today',
                        if (deload) 'deload, half the sets',
                        if (doneToday) 'done',
                      ].join(' · '),
                      style: text.bodySmall?.copyWith(
                        color: Theme.of(context).colorScheme.onPrimaryFixed,
                        fontWeight: doneToday ? FontWeight.w600 : null,
                      ),
                    ),
                    Text(
                      day.name,
                      style: text.headlineSmall?.copyWith(
                        color: Theme.of(context).colorScheme.onPrimaryFixed,
                      ),
                    ),
                  ],
                ),
              ),
              Flexible(
                child: Text(
                  '$n exercise${n == 1 ? '' : 's'} · about ${estimateMinutes(day)} min',
                  textAlign: TextAlign.right,
                  style: text.bodySmall?.copyWith(
                    color: Theme.of(context).colorScheme.onPrimaryFixed,
                  ),
                ),
              ),
            ],
          ),
          Text(
            [
              for (final e in day.exercises)
                library[e.exerciseId]?.name ?? 'Exercise',
            ].join(', '),
            style: text.bodyMedium?.copyWith(
              color: Theme.of(context).colorScheme.onPrimaryFixed,
            ),
          ),
          FilledButton(
            // Inverted on the coloured card: its text in the card's colour.
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.onPrimaryFixed,
              foregroundColor: Theme.of(context).colorScheme.primaryFixed,
            ),
            onPressed: onStart,
            child: Text(doneToday ? 'Train It Again' : 'Start Session'),
          ),
        ],
      ),
    );
  }
}

class _RestCard extends StatelessWidget {
  const _RestCard({
    required this.next,
    required this.trainingDays,
    required this.onStart,
  });

  /// The next training day, this week or next.
  final ({DayDraft day, DateTime date})? next;
  final List<DayDraft> trainingDays;
  final void Function(DayDraft) onStart;

  Future<void> _pick(BuildContext context) async {
    final day = await showModalBottomSheet<DayDraft>(
      context: context,
      showDragHandle: true,
      backgroundColor: context.colors.surface,
      builder: (ctx) => SafeArea(
        child: ListView(
          shrinkWrap: true,
          children: [
            for (final d in trainingDays)
              ListTile(
                title: Text(d.name),
                subtitle: Text(
                  '${d.exercises.length} exercises · about '
                  '${estimateMinutes(d)} min',
                ),
                onTap: () => Navigator.pop(ctx, d),
              ),
          ],
        ),
      ),
    );
    if (day != null) onStart(day);
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final next = this.next;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: context.colors.surface,
        border: Border.all(color: context.colors.border),
        borderRadius: BorderRadius.circular(AppRadii.card),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 2,
        children: [
          const CardTitle(Icons.bedtime_outlined, 'Rest Day'),
          Text(
            next == null
                ? 'No training days are on the calendar. Set weekdays in '
                      'Edit Split.'
                : 'Next: ${next.day.name} on ${weekdayName(next.date.weekday)}.',
            style: text.bodySmall,
          ),
          if (trainingDays.isNotEmpty) ...[
            const SizedBox(height: 10),
            Align(
              alignment: Alignment.centerLeft,
              child: OutlinedButton(
                onPressed: () => _pick(context),
                style: OutlinedButton.styleFrom(minimumSize: const Size(0, 48)),
                child: const Text('Train Anyway'),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _SetsPerMuscle extends ConsumerWidget {
  const _SetsPerMuscle({required this.split, required this.library});
  final SplitDraft split;
  final Map<String, Exercise> library;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = Theme.of(context).textTheme;
    final range = ref.watch(setsRangeProvider).value ?? defaultSetsRange;
    final sets = setsPerMuscle(split.days, (id) {
      final e = library[id];
      return e == null
          ? null
          : (primary: e.primaryMuscle, secondary: e.secondaryMuscles);
    });
    final flags = muscleFlags(sets, range);
    final flagged = {for (final (m, _) in flags) m};
    final scale = [
      25.0,
      range.high.toDouble(),
      ...sets.values,
    ].reduce((a, b) => a > b ? a : b);
    final band = (start: range.low / scale, end: range.high / scale);
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: context.colors.surface,
        border: Border.all(color: context.colors.border),
        borderRadius: BorderRadius.circular(AppRadii.card),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 10,
        children: [
          CardTitle(
            Icons.stacked_bar_chart,
            'Sets per Muscle, per Week',
            trailing: Text(
              'Aim ${range.low}–${range.high}',
              style: text.bodySmall,
            ),
          ),
          for (final m in Muscle.values)
            if (sets[m] case final s?)
              _MuscleBar(
                name: muscleName(m),
                sets: s,
                share: s / scale,
                band: band,
                range: range,
                flagged: flagged.contains(m),
              ),
          if (sets.isEmpty)
            Text('Add exercises to see the sets.', style: text.bodySmall),
          for (final (m, s) in flags.take(2))
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
              decoration: BoxDecoration(
                color: context.colors.userPriceBg,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                s.round() < range.low
                    ? '${muscleName(m)} gets ${setsLabel(s)} sets a week, below '
                          '${range.low}. Add an exercise for it to one of '
                          'your days.'
                    : '${muscleName(m)} gets ${setsLabel(s)} sets a week, above '
                          '${range.high}. Fewer sets may recover better.',
                style: text.bodySmall?.copyWith(
                  color: context.colors.userPriceText,
                ),
              ),
            ),
          Text(
            'Indirect work counts half: a bench press set is 1 chest set '
            'and ½ a triceps set.',
            style: text.labelSmall,
          ),
        ],
      ),
    );
  }
}

/// Sets as a screen reader says them: "17.5", not "17½".
String _spoken(double s) =>
    s == s.roundToDouble() ? '${s.round()}' : s.toStringAsFixed(1);

class _MuscleBar extends StatelessWidget {
  const _MuscleBar({
    required this.name,
    required this.sets,
    required this.share,
    required this.band,
    required this.range,
    required this.flagged,
  });
  final String name;
  final double sets;
  final double share;

  /// The target zone, as shares of the bar.
  final ({double start, double end}) band;
  final SetsRange range;
  final bool flagged;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    // In range: the tab's full colour (the soft shade was 1.4:1 on the
    // track, too faint to read). Off range: the warning colour with stripes
    // and a warning icon, since coral and orange are close in hue.
    final color = flagged
        ? context.colors.warning
        : Theme.of(context).colorScheme.primary;
    return Semantics(
      label:
          '$name, ${_spoken(sets)} sets'
          '${flagged ? ', outside ${range.low} to ${range.high}' : ''}',
      excludeSemantics: true,
      child: Row(
        children: [
          SizedBox(
            width: 92,
            child: Row(
              spacing: 2,
              children: [
                Flexible(
                  child: Text(
                    name,
                    style: text.bodySmall?.copyWith(
                      color: flagged ? color : context.colors.text,
                      fontWeight: flagged ? FontWeight.w600 : null,
                    ),
                  ),
                ),
                if (flagged)
                  Icon(Icons.warning_amber_rounded, size: 14, color: color),
              ],
            ),
          ),
          Expanded(
            child: FillBar(
              value: share,
              color: color,
              striped: flagged,
              band: band,
            ),
          ),
          SizedBox(
            width: 36,
            child: Text(
              setsLabel(sets),
              textAlign: TextAlign.right,
              style: text.bodySmall?.copyWith(
                fontWeight: FontWeight.w600,
                color: flagged ? color : context.colors.text,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// A session left open: resume it. Sets are saved as they're logged, so
/// nothing is lost when the app closes (FR-WLOG-6).
class _ResumeCard extends StatelessWidget {
  const _ResumeCard({required this.session, required this.dayName});
  final WorkoutSession session;
  final String dayName;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final today = isoDay(clock.now()) == session.date;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: accentCardGradient(Theme.of(context).colorScheme),
        borderRadius: BorderRadius.circular(AppRadii.card),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 12,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                today
                    ? 'In progress · '
                          '${clockLabel(clock.now().difference(session.startedAt))} so far'
                    : 'Not finished · from ${shortDate(session.date)}',
                style: text.bodySmall?.copyWith(
                  color: Theme.of(context).colorScheme.onPrimaryFixed,
                ),
              ),
              Text(
                dayName,
                style: text.headlineSmall?.copyWith(
                  color: Theme.of(context).colorScheme.onPrimaryFixed,
                ),
              ),
            ],
          ),
          FilledButton(
            // Inverted on the coloured card: its text in the card's colour.
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.onPrimaryFixed,
              foregroundColor: Theme.of(context).colorScheme.primaryFixed,
            ),
            onPressed: () => resumeSession(context, session.id),
            child: const Text('Resume Session'),
          ),
        ],
      ),
    );
  }
}

/// The block's last week has passed: offer the next one (FR-SPLIT-7).
class _BlockDoneCard extends StatelessWidget {
  const _BlockDoneCard({required this.weeks, required this.onStart});
  final int weeks;
  final VoidCallback onStart;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.primaryContainer,
        borderRadius: BorderRadius.circular(AppRadii.card),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 2,
        children: [
          Text('$weeks-Week Block Done', style: text.titleSmall),
          Text(
            'Start the next block this week, or change the split first.',
            style: text.bodySmall,
          ),
          TextButton(
            onPressed: onStart,
            style: TextButton.styleFrom(padding: EdgeInsets.zero),
            child: const Text('Start the Next Block'),
          ),
        ],
      ),
    );
  }
}
