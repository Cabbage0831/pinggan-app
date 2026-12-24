import 'package:clock/clock.dart';

import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/haptics.dart';
import '../../app/providers.dart';
import '../../app/reminders.dart';
import '../../app/rest_alarm.dart';
import '../../data/database.dart';
import '../../data/session_queries.dart';
import '../../domain/reminder_text.dart';
import '../../domain/splits.dart';
import '../../domain/streaks.dart';
import '../../domain/training.dart';
import '../../theme/app_theme.dart';
import '../common/load_state.dart';
import '../common/widgets.dart';

final _sessionProvider = StreamProvider.family<WorkoutSession?, String>(
  (ref, id) => ref.watch(databaseProvider).watchSession(id),
);

final _setsProvider = StreamProvider.family<List<SetLog>, String>(
  (ref, id) => ref.watch(databaseProvider).watchSets(id),
);

/// What the session needs from before it started: the plan, last time's
/// sets and the best 1RM so far, per exercise.
class _History {
  const _History(this.day, this.previous, this.bestBefore);
  final DayDraft? day;
  final Map<String, List<LoggedSet>> previous;
  final Map<String, double?> bestBefore;
}

/// Follows the split: editing the day mid-session changes the plan (and
/// the deload week's halved sets) without leaving the session.
final _historyProvider = StreamProvider.family<_History, String>((
  ref,
  sessionId,
) async* {
  final db = ref.watch(databaseProvider);
  final session = await db.watchSession(sessionId).first;
  final dayId = session?.splitDayId;
  if (dayId == null) {
    yield const _History(null, {}, {});
    return;
  }
  await for (final day in db.watchDay(dayId)) {
    final previous = <String, List<LoggedSet>>{};
    final best = <String, double?>{};
    // The day's exercises, and any taken off it after sets were logged:
    // the session still shows those, with last time's sets and PRs.
    final ids = {
      for (final t in day?.exercises ?? const <ExerciseTarget>[]) t.exerciseId,
      for (final s in await db.setsOf(sessionId)) s.exerciseId,
    };
    for (final id in ids) {
      previous[id] = [
        for (final s in await db.previousSets(id, excludeSession: sessionId))
          s.logged,
      ];
      best[id] = await db.best1RmBefore(id, excludeSession: sessionId);
    }
    yield _History(day, previous, best);
  }
});

/// An active session (FR-WLOG-1 to 5): log each set's load, reps and
/// optional RPE, with last session's sets alongside, a rest timer after
/// each set, estimated 1RM, PRs and load-increase hints.
class SessionScreen extends ConsumerStatefulWidget {
  const SessionScreen({super.key, required this.sessionId});
  final String sessionId;

  @override
  ConsumerState<SessionScreen> createState() => _SessionScreenState();
}

class _SessionScreenState extends ConsumerState<SessionScreen> {
  final _kg = TextEditingController();
  final _reps = TextEditingController();
  double? _rpe;
  int _current = 0;

  /// The block's lighter week: half the sets, no load increases
  /// (FR-SPLIT-7). Set from the split each build.
  bool _deload = false;
  final _extraSets = <String, int>{};
  Timer? _tick;

  /// The set the inputs are filled in for, as "exerciseId#setNo".
  String? _filledFor;

  /// Whether this rest's end has buzzed, so it buzzes once.
  bool _restOverBuzzed = false;

  bool _finishing = false;

  /// A set is being saved.
  bool _logging = false;

  bool get _restOver {
    final rest = ref.read(restTimerProvider);
    return rest != null && rest.left(clock.now()) == Duration.zero;
  }

  @override
  void initState() {
    super.initState();
    // A rest that ended before the screen opened doesn't buzz.
    _restOverBuzzed = _restOver;
    // Elapsed time and the rest countdown.
    _tick = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      final over = _restOver;
      if (over && !_restOverBuzzed) {
        unawaited(ref.read(hapticsProvider).play(Buzz.restOver));
      }
      _restOverBuzzed = over;
      setState(() {});
    });
  }

  @override
  void dispose() {
    _tick?.cancel();
    _kg.dispose();
    _reps.dispose();
    super.dispose();
  }

  AppDatabase get _db => ref.read(databaseProvider);

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final sessionState = ref.watch(_sessionProvider(widget.sessionId));
    final session = sessionState.value;
    final historyState = ref.watch(_historyProvider(widget.sessionId));
    final history = historyState.value;
    final setsState = ref.watch(_setsProvider(widget.sessionId));
    final sets = setsState.value;
    final libraryState = ref.watch(exercisesProvider);
    final library = libraryState.value ?? const {};
    final rest = ref.watch(restTimerProvider);
    final splitState = ref.watch(activeSplitProvider);
    final split = splitState.value;
    // Loads the Haptics setting before the first buzz.
    ref.watch(hapticsProvider);

    // The first set's inputs are filled from the exercise and the deload
    // week once, so wait for those too. A failed load has no value either,
    // so the message stays once Riverpod stops retrying.
    if (session == null ||
        history == null ||
        sets == null ||
        !libraryState.hasValue ||
        !splitState.hasValue) {
      return Scaffold(
        appBar: AppBar(),
        body: LoadingOrFailed(
          'Your workout',
          states: [
            sessionState,
            historyState,
            setsState,
            libraryState,
            splitState,
          ],
        ),
      );
    }
    _deload = split != null && isDeload(split, DateTime.parse(session.date));

    final plan = _planOf(history.day, sets);
    final byExercise = <String, List<SetLog>>{};
    for (final s in sets) {
      (byExercise[s.exerciseId] ??= []).add(s);
    }
    if (_current >= plan.length) _current = 0;
    final target = plan.isEmpty ? null : plan[_current];
    final elapsed = clock.now().difference(session.startedAt);

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(history.day?.name ?? 'Workout'),
            Text('${clockLabel(elapsed)} elapsed', style: text.bodySmall),
          ],
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: OutlinedButton(
              onPressed: () => _finishOnce(plan, byExercise, history, library),
              child: const Text('Finish'),
            ),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: [
          if (rest != null) ...[
            _RestCard(rest: rest),
            const SizedBox(height: 14),
          ],
          if (target == null)
            Text(
              'This day has no exercises. Add some in Edit Split.',
              style: text.bodySmall,
            )
          else
            _exerciseCard(
              context,
              target,
              plan,
              byExercise[target.exerciseId] ?? const [],
              history,
              library[target.exerciseId],
            ),
          const SizedBox(height: 18),
          Text(
            'Exercises',
            style: text.titleSmall?.copyWith(color: context.colors.textMuted),
          ),
          const SizedBox(height: 8),
          Container(
            decoration: BoxDecoration(
              color: context.colors.surface,
              border: Border.all(color: context.colors.border),
              borderRadius: BorderRadius.circular(AppRadii.card),
            ),
            child: Column(
              children: [
                for (final (i, t) in plan.indexed) ...[
                  if (i > 0) const Divider(),
                  _PlanRow(
                    name: library[t.exerciseId]?.name ?? 'Exercise',
                    done: (byExercise[t.exerciseId] ?? const []).length,
                    planned: _planned(t),
                    target: t,
                    current: i == _current,
                    onTap: () => setState(() {
                      _current = i;
                      _filledFor = null;
                    }),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// The day's exercises, plus any logged that aren't in it (the split was
  /// edited mid-session).
  List<ExerciseTarget> _planOf(DayDraft? day, List<SetLog> sets) {
    final plan = [...?day?.exercises];
    final known = {for (final t in plan) t.exerciseId};
    for (final s in sets) {
      if (known.add(s.exerciseId)) {
        plan.add(
          ExerciseTarget.forRange(
            s.exerciseId,
            sets: sets.where((x) => x.exerciseId == s.exerciseId).length,
            repMin: s.reps,
            repMax: s.reps,
          ),
        );
      }
    }
    return plan;
  }

  int _planned(ExerciseTarget t) =>
      (_deload ? deloadSets(t.sets) : t.sets) + (_extraSets[t.exerciseId] ?? 0);

  /// The first set number not logged yet, or null when all are done.
  int? _nextSetNo(ExerciseTarget t, List<SetLog> logged) {
    final done = {for (final s in logged) s.setNo};
    for (var n = 1; n <= _planned(t); n++) {
      if (!done.contains(n)) return n;
    }
    return null;
  }

  ({double loadKg, String reason})? _increase(
    ExerciseTarget t,
    _History h,
    Exercise? e,
  ) => e == null || _deload
      ? null
      : suggestIncrease(
          previous: h.previous[t.exerciseId] ?? const [],
          targetSets: t.sets,
          repMax: t.repMax,
          equipment: e.equipment,
        );

  /// Fills the inputs for [setNo] of [t] with what to aim for.
  void _fill(ExerciseTarget t, int? setNo, _History h, Exercise? e) {
    final key = '${t.exerciseId}#$setNo';
    if (_filledFor == key) return;
    _filledFor = key;
    _rpe = null;
    if (setNo == null) return;
    final previous = h.previous[t.exerciseId] ?? const [];
    final kg = suggestedLoad(
      setNo: setNo,
      previous: previous,
      increase: _increase(t, h, e),
      targetKg: t.loadKg,
    );
    _kg.text = kg == null ? '' : kgLabel(kg);
    _reps.clear();
  }

  Widget _exerciseCard(
    BuildContext context,
    ExerciseTarget t,
    List<ExerciseTarget> plan,
    List<SetLog> logged,
    _History h,
    Exercise? exercise,
  ) {
    final text = Theme.of(context).textTheme;
    final name = exercise?.name ?? 'Exercise';
    final previous = h.previous[t.exerciseId] ?? const <LoggedSet>[];
    final next = _nextSetNo(t, logged);
    // Fill after this frame: changing a field's text mid-build would
    // rebuild it during the build.
    if (_filledFor != '${t.exerciseId}#$next') {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) setState(() => _fill(t, next, h, exercise));
      });
    }
    final increase = _increase(t, h, exercise);
    final bestBefore = h.bestBefore[t.exerciseId];
    final rows = [
      for (var n = 1; n <= _planned(t) || logged.any((s) => s.setNo >= n); n++)
        n,
    ];
    final today1Rm = best1Rm([for (final s in logged) s.logged]);
    final repsHint = next == null
        ? ''
        : '${suggestedReps(setNo: next, previous: previous, repMax: t.repMax)}';

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: context.colors.surface,
        border: Border.all(color: context.colors.border),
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
                'Exercise ${_current + 1} of ${plan.length}',
                style: text.labelSmall,
              ),
              Text(name, style: text.headlineSmall),
              Text(
                [
                  '${_planned(t)} set${_planned(t) == 1 ? '' : 's'} × ${t.repMin == t.repMax ? t.repMin : '${t.repMin}–${t.repMax}'} reps',
                  if (t.rpe case final r?) 'RPE ${kgLabel(r)}',
                ].join(' · '),
                style: text.bodySmall,
              ),
            ],
          ),
          if (_deload)
            const _Note(
              text:
                  'Deload week: half the sets at your usual loads. Stop 2–3 '
                  'reps short of failure.',
            )
          else if (increase != null)
            _Note(text: increase.reason)
          else if (previous.isEmpty)
            const _Note(
              text: 'First time: pick a load you can lift for the reps.',
            ),
          _SetTable(
            rows: rows,
            logged: {for (final s in logged) s.setNo: s},
            previous: {for (final s in previous) s.setNo: s},
            active: next,
            kg: _kg,
            reps: _reps,
            repsHint: repsHint,
            futureKg: (n) => suggestedLoad(
              setNo: n,
              previous: previous,
              increase: increase,
              targetKg: t.loadKg,
            ),
            prs: {
              for (final s in logged)
                if (isPr(s.logged, bestBefore)) s.setNo,
            },
            onDone: () => _logActive(t, next!, plan, h, repsHint, exercise),
            onEdit: (s) => _editSet(s, name, exercise?.equipment),
          ),
          if (next != null)
            _RpePicker(value: _rpe, onChanged: (r) => setState(() => _rpe = r)),
          Row(
            children: [
              Expanded(
                child: Text.rich(
                  TextSpan(
                    text: 'Est. 1RM ',
                    style: text.bodySmall,
                    children: [
                      TextSpan(
                        text: switch ((today1Rm, bestBefore)) {
                          (final d?, _) => '${kgLabel(_round(d))} kg',
                          (null, final b?) => 'best ${kgLabel(_round(b))} kg',
                          _ => '–',
                        },
                        style: text.bodySmall?.copyWith(
                          color: context.colors.text,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              TextButton(
                onPressed: () => setState(
                  () => _extraSets.update(
                    t.exerciseId,
                    (n) => n + 1,
                    ifAbsent: () => 1,
                  ),
                ),
                child: const Text('Add Set'),
              ),
            ],
          ),
        ],
      ),
    );
  }

  static double _round(double kg) => (kg * 2).round() / 2;

  Future<void> _logActive(
    ExerciseTarget t,
    int setNo,
    List<ExerciseTarget> plan,
    _History h,
    String repsHint,
    Exercise? exercise,
  ) async {
    // A second tap while a set saves would log it again and move on twice.
    if (_logging) return;
    _logging = true;
    try {
      await _logSet(t, setNo, plan, h, repsHint, exercise);
    } finally {
      _logging = false;
    }
  }

  Future<void> _logSet(
    ExerciseTarget t,
    int setNo,
    List<ExerciseTarget> plan,
    _History h,
    String repsHint,
    Exercise? exercise,
  ) async {
    // A blank load is 0, which only bodyweight and band work allow.
    final kg = _kg.text.trim().isEmpty ? 0.0 : double.tryParse(_kg.text);
    final reps = int.tryParse(
      _reps.text.trim().isEmpty ? repsHint : _reps.text.trim(),
    );
    if (kg == null ||
        !loadAllowed(kg, exercise?.equipment) ||
        reps == null ||
        reps <= 0) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(content: Text('Enter the load in kg and the reps.')),
        );
      return;
    }
    await _db.logSet(
      sessionId: widget.sessionId,
      exerciseId: t.exerciseId,
      setNo: setNo,
      reps: reps,
      loadKg: kg,
      rpe: _rpe,
    );
    if (!mounted) return;
    final pr = isPr((
      setNo: setNo,
      reps: reps,
      loadKg: kg,
      rpe: _rpe,
    ), h.bestBefore[t.exerciseId]);
    unawaited(
      ref.read(hapticsProvider).play(pr ? Buzz.personalRecord : Buzz.setSaved),
    );
    FocusScope.of(context).unfocus();

    // What's next: this exercise's next set, else the next one not done.
    final library = ref.read(exercisesProvider).value ?? const {};
    final logged = await _db.watchSets(widget.sessionId).first;
    String? nextLabel;
    final mine = logged.where((s) => s.exerciseId == t.exerciseId).toList();
    final again = _nextSetNo(t, mine);
    if (again != null) {
      nextLabel = '${library[t.exerciseId]?.name ?? 'Exercise'}, set $again';
    } else {
      for (var k = 1; k <= plan.length; k++) {
        final i = (_current + k) % plan.length;
        final o = plan[i];
        final n = _nextSetNo(
          o,
          logged.where((s) => s.exerciseId == o.exerciseId).toList(),
        );
        if (n != null) {
          nextLabel = '${library[o.exerciseId]?.name ?? 'Exercise'}, set $n';
          setState(() {
            _current = i;
            _filledFor = null;
          });
          break;
        }
      }
    }
    if (!mounted) return;
    if (nextLabel == null) {
      ref.read(restTimerProvider.notifier).skip();
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(content: Text('All sets done. Tap Finish to save.')),
        );
    } else {
      ref
          .read(restTimerProvider.notifier)
          .start(Duration(seconds: t.restS), next: nextLabel);
    }
  }

  Future<void> _editSet(SetLog s, String name, Equipment? equipment) async {
    final result = await showModalBottomSheet<_SetEdit>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      backgroundColor: context.colors.surface,
      builder: (_) => _EditSetSheet(set: s, name: name, equipment: equipment),
    );
    switch (result) {
      case _SetChanged(:final kg, :final reps, :final rpe):
        await _db.logSet(
          sessionId: s.sessionId,
          exerciseId: s.exerciseId,
          setNo: s.setNo,
          reps: reps,
          loadKg: kg,
          rpe: rpe,
        );
      case _SetDeleted():
        await _db.deleteSet(s.id);
      case null:
    }
  }

  /// [_finish], ignoring taps while it's already running.
  Future<void> _finishOnce(
    List<ExerciseTarget> plan,
    Map<String, List<SetLog>> byExercise,
    _History h,
    Map<String, Exercise> library,
  ) async {
    if (_finishing) return;
    _finishing = true;
    try {
      await _finish(plan, byExercise, h, library);
    } finally {
      _finishing = false;
    }
  }

  Future<void> _finish(
    List<ExerciseTarget> plan,
    Map<String, List<SetLog>> byExercise,
    _History h,
    Map<String, Exercise> library,
  ) async {
    final all = [for (final l in byExercise.values) ...l];
    final navigator = Navigator.of(context);
    final route = ModalRoute.of(context);
    // Back may close this screen while it saves, and ref with it.
    final db = _db;
    if (all.isEmpty) {
      final discard = await _confirm(
        'Nothing logged',
        'Discard this session?',
        'Discard',
        danger: true,
      );
      if (discard != true) return;
      ref.read(restTimerProvider.notifier).skip();
      await db.discardSession(widget.sessionId);
      if (route?.isCurrent ?? false) navigator.pop();
      return;
    }
    final left = plan.fold(
      0,
      (a, t) =>
          a +
          (_planned(t) - (byExercise[t.exerciseId] ?? const []).length).clamp(
            0,
            99,
          ),
    );
    if (left > 0 &&
        await _confirm(
              'Finish now?',
              '$left planned set${left == 1 ? '' : 's'} not done.',
              'Finish',
            ) !=
            true) {
      return;
    }
    ref.read(restTimerProvider.notifier).skip();
    final session = await db.watchSession(widget.sessionId).first;
    await db.finishSession(widget.sessionId);
    if (!mounted) return;
    final milestone = session == null ? null : await _milestone(session.date);
    if (!mounted) return;
    final messenger = ScaffoldMessenger.of(context);

    final prs = <String>[
      for (final MapEntry(key: id, value: sets) in byExercise.entries)
        if (best1Rm([for (final s in sets) s.logged]) case final b?
            when h.bestBefore[id] != null && b > h.bestBefore[id]! + 1e-9)
          '${library[id]?.name ?? 'Exercise'}: est. 1RM ${kgLabel(_round(b))} kg',
    ];
    final minutes = session == null
        ? 0
        : clock.now().difference(session.startedAt).inMinutes;
    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('${h.day?.name ?? 'Workout'} done'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 6,
          children: [
            Text(
              '${all.length} sets · $minutes min · '
              '${groupDigits(volumeKg([for (final s in all) s.logged]).round())} kg lifted',
            ),
            if (prs.isNotEmpty) ...[
              const SizedBox(height: 4),
              Text(
                'New Personal Records',
                style: Theme.of(ctx).textTheme.titleSmall,
              ),
              for (final p in prs) Text(p),
            ],
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Done'),
          ),
        ],
      ),
    );
    // A tapped reminder closes this screen along with the summary; another
    // pop would close the app's own screen.
    if (route?.isCurrent ?? false) navigator.pop();
    if (milestone != null) {
      messenger.showSnackBar(SnackBar(content: Text(milestone)));
    }
  }

  /// What to say if this workout, done on [date], completed a week that
  /// reached a milestone (R9, C).
  Future<String?> _milestone(String date) async {
    final split = ref.read(activeSplitProvider).value;
    if (split == null) return null;
    final breaks = ref.read(breaksProvider.future);
    final weeks = workoutMilestone(
      split,
      await _db.allSessions(),
      date: DateTime.parse(date),
      breaks: await breaks,
    );
    return weeks == null ? null : workoutMilestoneText(weeks);
  }

  Future<bool?> _confirm(
    String title,
    String body,
    String action, {
    bool danger = false,
  }) => showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text(title),
      content: Text(body),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(ctx, false),
          child: const Text('Keep Going'),
        ),
        TextButton(
          onPressed: () => Navigator.pop(ctx, true),
          style: danger
              ? TextButton.styleFrom(foregroundColor: context.colors.danger)
              : null,
          child: Text(action),
        ),
      ],
    ),
  );
}

class _Note extends StatelessWidget {
  const _Note({required this.text});
  final String text;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
    decoration: BoxDecoration(
      color: Theme.of(context).colorScheme.primaryContainer,
      borderRadius: BorderRadius.circular(10),
    ),
    child: Text(
      text,
      style: Theme.of(context).textTheme.bodySmall
          ?.copyWith(color: Theme.of(context).colorScheme.onPrimaryContainer),
    ),
  );
}

class _RestCard extends ConsumerWidget {
  const _RestCard({required this.rest});
  final Rest rest;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    final timer = ref.read(restTimerProvider.notifier);
    final left = rest.left(clock.now());
    final over = left == Duration.zero;
    final share = rest.total.inMilliseconds == 0
        ? 1.0
        : 1 - left.inMilliseconds / rest.total.inMilliseconds;
    Widget button(String label, String spoken, VoidCallback onTap) => Expanded(
      child: Semantics(
        label: spoken,
        button: true,
        excludeSemantics: true,
        child: TextButton(
          onPressed: onTap,
          style: TextButton.styleFrom(
            backgroundColor: context.colors.surface,
            minimumSize: const Size(48, 48),
          ),
          child: Text(label),
        ),
      ),
    );
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
      decoration: BoxDecoration(
        color: scheme.primaryContainer,
        borderRadius: BorderRadius.circular(AppRadii.card),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 12,
        children: [
          Row(
            spacing: 14,
            children: [
              // The time left inside a ring that fills as the rest runs.
              Semantics(
                label: over
                    ? 'Rest over'
                    : 'Rest, ${clockLabel(left)} left of '
                          '${clockLabel(rest.total)}',
                excludeSemantics: true,
                child: SizedBox.square(
                  dimension: 76,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      FillRing(
                        value: share,
                        color: scheme.primary,
                        track: context.colors.surface,
                        strokeWidth: 6,
                      ),
                      Padding(
                        padding: const EdgeInsets.all(12),
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: over
                              ? Icon(Icons.check, color: scheme.primary)
                              : Text(
                                  clockLabel(left),
                                  style: text.headlineSmall?.copyWith(
                                    fontFamily: AppFonts.display,
                                    color: context.colors.brandDeep,
                                  ),
                                ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 2,
                  children: [
                    Text(
                      over ? 'Rest Over' : 'Rest',
                      style: text.titleSmall?.copyWith(color: scheme.primary),
                    ),
                    if (!over)
                      Text(
                        'of ${clockLabel(rest.total)}',
                        style: text.bodySmall?.copyWith(
                          color: scheme.onPrimaryContainer,
                        ),
                      ),
                    Text(
                      'Next: ${rest.next}',
                      style: text.bodySmall?.copyWith(
                        color: scheme.onPrimaryContainer,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          Row(
            spacing: 8,
            children: over
                ? [button('OK', 'OK, close the rest timer', timer.skip)]
                : [
                    button(
                      '−30 s',
                      '30 seconds less rest',
                      () => timer.cut(const Duration(seconds: 30)),
                    ),
                    button(
                      '+30 s',
                      '30 seconds more rest',
                      () => timer.add(const Duration(seconds: 30)),
                    ),
                    button('Skip', 'Skip the rest', timer.skip),
                  ],
          ),
        ],
      ),
    );
  }
}

/// Set | Previous | kg | Reps | done, as in the design (FR-WLOG-1, 2).
class _SetTable extends StatelessWidget {
  const _SetTable({
    required this.rows,
    required this.logged,
    required this.previous,
    required this.active,
    required this.kg,
    required this.reps,
    required this.repsHint,
    required this.futureKg,
    required this.prs,
    required this.onDone,
    required this.onEdit,
  });
  final List<int> rows;
  final Map<int, SetLog> logged;
  final Map<int, LoggedSet> previous;
  final int? active;
  final TextEditingController kg;
  final TextEditingController reps;
  final String repsHint;
  final double? Function(int setNo) futureKg;
  final Set<int> prs;
  final VoidCallback onDone;
  final void Function(SetLog) onEdit;

  /// Column widths: null fills the rest.
  static const _cols = [36.0, null, 72.0, 56.0, 44.0];

  Widget _row(List<double?> cols, List<Widget> cells, {Color? background}) =>
      Container(
        constraints: const BoxConstraints(minHeight: 48),
        padding: background == null
            ? EdgeInsets.zero
            : const EdgeInsets.symmetric(vertical: 4),
        decoration: background == null
            ? null
            : BoxDecoration(
                color: background,
                borderRadius: BorderRadius.circular(12),
              ),
        child: Row(
          spacing: 8,
          children: [
            for (final (i, c) in cells.indexed)
              cols[i] == null
                  ? Expanded(child: c)
                  : SizedBox(width: cols[i], child: c),
          ],
        ),
      );

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    String prev(int n) => switch (previous[n]) {
      final p? => '${kgLabel(p.loadKg)} × ${p.reps}',
      null => '–',
    };
    // Large text: Previous moves under the set number, so nothing breaks
    // mid-word, and the kg and reps fields stop growing at 1.2× (their
    // numbers are big already).
    final large = MediaQuery.textScalerOf(context).scale(1) > 1.25;
    final cols = large ? <double?>[null, 72, 56, 44] : _cols;
    final muted = text.bodyMedium?.copyWith(color: context.colors.textMuted);
    final bold = text.bodyMedium?.copyWith(fontWeight: FontWeight.w600);
    // The set number and last session's set: two cells, or one stacked
    // cell with large text.
    List<Widget> lead(int n, TextStyle? style) => large
        ? [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('$n', style: style),
                Text(prev(n), style: muted),
              ],
            ),
          ]
        : [Text('$n', style: style), Text(prev(n), style: muted)];
    // The set being logged: big numbers, easy to read from the bench.
    final big = text.titleLarge?.copyWith(fontWeight: FontWeight.w600);

    Widget field(
      TextEditingController c,
      String label, {
      String? hint,
      bool decimal = true,
    }) => MediaQuery.withClampedTextScaling(
      maxScaleFactor: 1.2,
      child: TextField(
        controller: c,
        textAlign: TextAlign.center,
        keyboardType: TextInputType.numberWithOptions(decimal: decimal),
        inputFormatters: [
          decimal
              ? FilteringTextInputFormatter.allow(RegExp(r'[0-9.]'))
              : FilteringTextInputFormatter.digitsOnly,
        ],
        style: big,
        decoration: InputDecoration(
          hintText: hint,
          isDense: true,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 4,
            vertical: 12,
          ),
          semanticCounterText: label,
        ),
      ),
    );

    return Column(
      spacing: 6,
      children: [
        _row(cols, [
          Text('Set', style: text.labelSmall),
          if (!large) Text('Previous', style: text.labelSmall),
          Text('kg', style: text.labelSmall, textAlign: TextAlign.center),
          // Shrinks rather than wrapping "Rep/s" with large text.
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text('Reps', style: text.labelSmall),
          ),
          const SizedBox.shrink(),
        ]),
        for (final n in rows)
          if (logged[n] case final s?)
            InkWell(
              onTap: () => onEdit(s),
              borderRadius: BorderRadius.circular(12),
              child: _row(cols, [
                ...lead(n, bold),
                Text(
                  kgLabel(s.loadKg),
                  style: bold,
                  textAlign: TextAlign.center,
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  spacing: 2,
                  children: [
                    Text('${s.reps}', style: bold),
                    if (prs.contains(n))
                      Tooltip(
                        message: 'Personal record',
                        child: Icon(
                          Icons.emoji_events,
                          size: 14,
                          color: context.colors.warning,
                          semanticLabel: 'PR',
                        ),
                      ),
                  ],
                ),
                Semantics(
                  label: 'Set $n done. Tap to change.',
                  excludeSemantics: true,
                  child: Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      border: Border.all(
                        color: Theme.of(context).colorScheme.outline,
                      ),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(
                      Icons.check,
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                  ),
                ),
              ]),
            )
          else if (n == active)
            _row(cols, [
              ...lead(n, bold),
              field(kg, 'Set $n weight in kg'),
              field(reps, 'Set $n reps', hint: repsHint, decimal: false),
              IconButton.filled(
                tooltip: 'Set $n done',
                onPressed: onDone,
                style: IconButton.styleFrom(
                  minimumSize: const Size(44, 44),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                icon: const Icon(Icons.check),
              ),
            ], background: context.colors.background)
          else
            _row(cols, [
              ...lead(n, muted),
              Text(
                switch (futureKg(n)) {
                  final k? => kgLabel(k),
                  null => '–',
                },
                style: muted,
                textAlign: TextAlign.center,
              ),
              Text('–', style: muted, textAlign: TextAlign.center),
              const SizedBox.shrink(),
            ]),
      ],
    );
  }
}

const _rpes = [6.0, 7.0, 7.5, 8.0, 8.5, 9.0, 9.5, 10.0];

class _RpePicker extends StatelessWidget {
  const _RpePicker({required this.value, required this.onChanged});
  final double? value;
  final ValueChanged<double?> onChanged;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    spacing: 4,
    children: [
      Text(
        'Effort, RPE (Optional)',
        style: Theme.of(context).textTheme.labelSmall,
      ),
      SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          spacing: 6,
          children: [
            for (final r in _rpes)
              ChoiceChip(
                label: Text(kgLabel(r)),
                selected: value == r,
                showCheckmark: false,
                visualDensity: VisualDensity.compact,
                onSelected: (on) => onChanged(on ? r : null),
              ),
          ],
        ),
      ),
    ],
  );
}

class _PlanRow extends StatelessWidget {
  const _PlanRow({
    required this.name,
    required this.done,
    required this.planned,
    required this.target,
    required this.current,
    required this.onTap,
  });
  final String name;
  final int done;
  final int planned;
  final ExerciseTarget target;
  final bool current;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final finished = done >= planned;
    return InkWell(
      onTap: onTap,
      child: Container(
        constraints: const BoxConstraints(minHeight: 52),
        padding: const EdgeInsets.symmetric(horizontal: 16),
        color: current ? Theme.of(context).colorScheme.primaryContainer : null,
        child: Row(
          children: [
            if (finished)
              Padding(
                padding: const EdgeInsets.only(right: 8),
                child: Icon(
                  Icons.check_circle,
                  size: 18,
                  color: Theme.of(context).colorScheme.primary,
                ),
              ),
            Expanded(child: Text(name, style: text.titleSmall)),
            Text(
              done == 0
                  ? '$planned × ${target.repMin == target.repMax ? target.repMin : '${target.repMin}–${target.repMax}'}'
                  : '$done of $planned sets',
              style: text.bodySmall,
            ),
          ],
        ),
      ),
    );
  }
}

sealed class _SetEdit {}

class _SetChanged extends _SetEdit {
  _SetChanged(this.kg, this.reps, this.rpe);
  final double kg;
  final int reps;
  final double? rpe;
}

class _SetDeleted extends _SetEdit {}

class _EditSetSheet extends StatefulWidget {
  const _EditSetSheet({
    required this.set,
    required this.name,
    required this.equipment,
  });
  final SetLog set;
  final String name;

  /// Whether 0 kg is allowed: bodyweight and band work only.
  final Equipment? equipment;

  @override
  State<_EditSetSheet> createState() => _EditSetSheetState();
}

class _EditSetSheetState extends State<_EditSetSheet> {
  late final _kg = TextEditingController(text: kgLabel(widget.set.loadKg));
  late final _reps = TextEditingController(text: '${widget.set.reps}');
  late double? _rpe = widget.set.rpe;

  @override
  void dispose() {
    _kg.dispose();
    _reps.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    // A blank load is 0, as when the set was logged.
    final kg = _kg.text.trim().isEmpty ? 0.0 : double.tryParse(_kg.text);
    final reps = int.tryParse(_reps.text);
    final ok =
        kg != null &&
        loadAllowed(kg, widget.equipment) &&
        reps != null &&
        reps > 0;
    return Padding(
      padding: EdgeInsets.fromLTRB(
        16,
        0,
        16,
        16 + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 12,
        children: [
          Text(
            '${widget.name} · set ${widget.set.setNo}',
            style: text.titleMedium?.copyWith(fontSize: 18),
          ),
          Row(
            spacing: 12,
            children: [
              Expanded(
                child: TextField(
                  controller: _kg,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  inputFormatters: [
                    FilteringTextInputFormatter.allow(RegExp(r'[0-9.]')),
                  ],
                  decoration: const InputDecoration(
                    labelText: 'Load',
                    suffixText: 'kg',
                  ),
                  onChanged: (_) => setState(() {}),
                ),
              ),
              Expanded(
                child: TextField(
                  controller: _reps,
                  keyboardType: TextInputType.number,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  decoration: const InputDecoration(labelText: 'Reps'),
                  onChanged: (_) => setState(() {}),
                ),
              ),
            ],
          ),
          _RpePicker(value: _rpe, onChanged: (r) => setState(() => _rpe = r)),
          FilledButton(
            onPressed: ok
                ? () => Navigator.pop(context, _SetChanged(kg, reps, _rpe))
                : null,
            child: const Text('Save Set'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, _SetDeleted()),
            style: TextButton.styleFrom(foregroundColor: context.colors.danger),
            child: const Text('Delete Set'),
          ),
        ],
      ),
    );
  }
}
