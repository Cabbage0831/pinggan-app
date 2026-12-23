import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/providers.dart';
import '../../data/database.dart';
import '../../data/session_queries.dart';
import '../../domain/progress.dart';
import '../../domain/training.dart';
import '../../theme/app_theme.dart';
import '../common/load_state.dart';
import '../common/widgets.dart';

String _exerciseName(Map<String, Exercise> library, String id) =>
    library[id]?.name ?? 'Exercise';

/// "18 sets · 6,240 kg · 52 min".
String sessionTotals(SessionLog log) => [
  '${log.setCount} set${log.setCount == 1 ? '' : 's'}',
  if (log.volumeKg > 0) '${groupDigits(log.volumeKg.round())} kg',
  if (log.duration case final d? when d.inMinutes > 0) '${d.inMinutes} min',
].join(' · ');

/// One finished workout: the day, each exercise with its sets and top set,
/// and the totals. Tapping opens every set. [maxExercises] caps the list
/// (the rest show as "+2 more"); [headerOnly] shows just the day.
class SessionTile extends StatelessWidget {
  const SessionTile({
    super.key,
    required this.log,
    required this.library,
    this.maxExercises,
    this.headerOnly = false,
  });
  final SessionLog log;
  final Map<String, Exercise> library;
  final int? maxExercises;
  final bool headerOnly;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final shown = maxExercises == null
        ? log.exercises
        : log.exercises.take(maxExercises!).toList();
    final more = log.exercises.length - shown.length;
    return InkWell(
      borderRadius: BorderRadius.circular(AppRadii.button),
      onTap: () => Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => SessionDetailScreen(log: log, library: library),
        ),
      ),
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: headerOnly ? 14 : 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 4,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    '${DateFormat('EEE d MMM').format(DateTime.parse(log.session.date))}'
                    ' · ${log.dayName ?? 'Workout'}',
                    overflow: TextOverflow.ellipsis,
                    style: text.bodyLarge?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                Icon(Icons.chevron_right, color: context.colors.textMuted),
              ],
            ),
            if (!headerOnly)
              for (final e in shown)
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        _exerciseName(library, e.exerciseId),
                        overflow: TextOverflow.ellipsis,
                        style: text.bodyMedium,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      '${e.sets.length} set${e.sets.length == 1 ? '' : 's'}'
                      ' · top ${setLabel(topSet(e.sets))}',
                      style: text.bodyMedium?.copyWith(
                        color: context.colors.textMuted,
                      ),
                    ),
                  ],
                ),
            if (!headerOnly) ...[
              if (more > 0) Text('+$more more', style: text.bodySmall),
              Text(sessionTotals(log), style: text.bodySmall),
            ],
          ],
        ),
      ),
    );
  }
}

/// Every finished workout, newest first.
class WorkoutHistoryScreen extends ConsumerWidget {
  const WorkoutHistoryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = Theme.of(context).textTheme;
    final history = ref.watch(workoutHistoryProvider);
    final library =
        ref.watch(exercisesProvider).value ?? const <String, Exercise>{};
    return Scaffold(
      appBar: AppBar(title: const Text('Workout History')),
      body: switch (history.value) {
        null => LoadingOrFailed('Your workouts', states: [history]),
        [] => Padding(
          padding: const EdgeInsets.all(16),
          child: Text(
            'No workouts yet. Finish a session on the Workout tab and it '
            'shows up here.',
            style: text.bodyMedium,
          ),
        ),
        final logs => ListView.separated(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
          itemCount: logs.length,
          separatorBuilder: (_, _) => const Divider(),
          itemBuilder: (_, i) =>
              SessionTile(log: logs[i], library: library, headerOnly: true),
        ),
      },
    );
  }
}

/// One workout, every set: weight, reps and RPE.
class SessionDetailScreen extends ConsumerWidget {
  const SessionDetailScreen({
    super.key,
    required this.log,
    required this.library,
  });
  final SessionLog log;
  final Map<String, Exercise> library;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(
        title: Text(log.dayName ?? 'Workout'),
        actions: [
          IconButton(
            tooltip: 'Delete Workout',
            icon: const Icon(Icons.delete_outline),
            onPressed: () async {
              final ok = await confirmDanger(
                context,
                title: 'Delete This Workout?',
                body:
                    'Its sets come off your workout history, your 1RM '
                    'trend and the weekly counts. This can\'t be undone.',
              );
              if (!ok || !context.mounted) return;
              final messenger = ScaffoldMessenger.of(context);
              await ref.read(databaseProvider).discardSession(log.session.id);
              if (context.mounted) Navigator.of(context).pop();
              messenger.showSnackBar(
                const SnackBar(content: Text('Workout deleted.')),
              );
            },
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: [
          Text(
            DateFormat('EEEE, d MMMM y')
                .format(DateTime.parse(log.session.date)),
            style: text.titleMedium,
          ),
          const SizedBox(height: 2),
          Text(sessionTotals(log), style: text.bodySmall),
          const SizedBox(height: 12),
          for (final e in log.exercises) ...[
            SectionCard(
              gap: 6,
              children: [
                Text(
                  _exerciseName(library, e.exerciseId),
                  style: text.titleMedium,
                ),
                for (final s in e.sets)
                  Row(
                    children: [
                      SizedBox(
                        width: 56,
                        child: Text('Set ${s.setNo}', style: text.bodySmall),
                      ),
                      Expanded(
                        child: Text(setLabel(s), style: text.bodyMedium),
                      ),
                      if (s.rpe case final r?)
                        Text('RPE ${kgLabel(r)}', style: text.bodySmall),
                    ],
                  ),
              ],
            ),
            const SizedBox(height: 12),
          ],
        ],
      ),
    );
  }
}
