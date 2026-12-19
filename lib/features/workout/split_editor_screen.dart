import 'package:clock/clock.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/providers.dart';
import '../../data/database.dart';
import '../../data/queries.dart';
import '../../data/workout_queries.dart';
import '../../domain/splits.dart';
import '../../domain/training.dart';
import '../../theme/app_theme.dart';
import 'exercise_picker_screen.dart';

/// Edit split (FR-SPLIT-1 to 4, 6): days, their weekdays, exercises and
/// targets. Nothing is saved until "Save split".
class SplitEditorScreen extends ConsumerStatefulWidget {
  const SplitEditorScreen({super.key, required this.draft, this.isNew = false});
  final SplitDraft draft;
  final bool isNew;

  @override
  ConsumerState<SplitEditorScreen> createState() => _SplitEditorScreenState();
}

class _SplitEditorScreenState extends ConsumerState<SplitEditorScreen> {
  late SplitDraft _split = widget.draft;
  late bool _dirty = widget.isNew;
  int _day = 0;
  bool _saving = false;

  DayDraft get _current => _split.days[_day];

  void _change(VoidCallback f) => setState(() {
    f();
    _dirty = true;
  });

  Future<String?> _askText(String title, String initial) => showDialog<String>(
    context: context,
    builder: (_) => _NameDialog(title: title, initial: initial),
  );

  Future<void> _renameSplit() async {
    final name = await _askText('Split Name', _split.name);
    if (name != null && name.isNotEmpty) _change(() => _split.name = name);
  }

  Future<void> _renameDay() async {
    final name = await _askText('Day Name', _current.name);
    if (name != null && name.isNotEmpty) _change(() => _current.name = name);
  }

  void _addDay() {
    final used = {for (final d in _split.days) d.weekday};
    final free = [
      for (var w = 1; w <= 7; w++)
        if (!used.contains(w)) w,
    ].firstOrNull;
    _change(() {
      _split.days.add(
        DayDraft(name: 'Day ${_split.days.length + 1}', weekday: free),
      );
      _day = _split.days.length - 1;
    });
  }

  Future<void> _deleteDay() async {
    if (_split.days.length == 1) return;
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Delete ${_current.name}?'),
        content: const Text('Sessions you logged on it are kept.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: TextButton.styleFrom(foregroundColor: context.colors.danger),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (ok != true) return;
    _change(() {
      _split.days.removeAt(_day);
      _day = _day.clamp(0, _split.days.length - 1);
    });
  }

  /// A weekday taken by another day moves that day off the calendar.
  void _setWeekday(int? w) => _change(() {
    for (final d in _split.days) {
      if (w != null && d != _current && d.weekday == w) d.weekday = null;
    }
    _current.weekday = w;
  });

  Future<void> _addExercise() async {
    final id = await Navigator.of(context).push<String>(
      MaterialPageRoute(builder: (_) => const ExercisePickerScreen()),
    );
    if (id == null) return;
    _change(
      () => _current.exercises.add(
        ExerciseTarget.forRange(id, sets: 3, repMin: 8, repMax: 12),
      ),
    );
  }

  Future<void> _editTarget(ExerciseTarget t, Exercise? exercise) async {
    final result = await showModalBottomSheet<_TargetResult>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      backgroundColor: context.colors.surface,
      builder: (_) => _TargetSheet(
        target: t.copy(),
        name: exercise?.name ?? 'Exercise',
        equipment: exercise?.equipment,
      ),
    );
    switch (result) {
      case _Save(:final target):
        _change(() {
          final i = _current.exercises.indexOf(t);
          _current.exercises[i] = target;
        });
      case _Remove():
        _change(() => _current.exercises.remove(t));
      case null:
    }
  }

  Future<void> _useTemplate() async {
    final t = await showModalBottomSheet<SplitTemplate>(
      context: context,
      showDragHandle: true,
      backgroundColor: context.colors.surface,
      builder: (ctx) => SafeArea(
        child: ListView(
          shrinkWrap: true,
          padding: const EdgeInsets.only(bottom: 8),
          children: [
            const Padding(
              padding: EdgeInsets.fromLTRB(16, 0, 16, 8),
              child: Text('Replace this split\'s days with a template.'),
            ),
            for (final t in splitTemplates)
              ListTile(
                title: Text(t.name),
                subtitle: Text(t.blurb),
                onTap: () => Navigator.pop(ctx, t),
              ),
          ],
        ),
      ),
    );
    if (t == null) return;
    final fresh = t.build();
    _change(() {
      // Keep the split itself (and its ID); its old days are replaced.
      _split = SplitDraft(
        id: _split.id,
        name: fresh.name,
        days: fresh.days,
        weeks: _split.weeks,
        deloadWeek: _split.deloadWeek,
        startDate: _split.startDate,
        rollMissedDays: _split.rollMissedDays,
        queueStart: _split.queueStart,
      );
      _day = 0;
    });
  }

  Future<void> _editSchedule() async {
    final r = await showModalBottomSheet<_Schedule>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      backgroundColor: context.colors.surface,
      builder: (_) => _ScheduleSheet(
        initial: (
          weeks: _split.weeks,
          deloadWeek: _split.deloadWeek,
          roll: _split.rollMissedDays,
        ),
      ),
    );
    if (r == null) return;
    _change(() {
      final startsBlock = r.weeks != null && _split.weeks == null;
      _split
        ..weeks = r.weeks
        ..deloadWeek = r.deloadWeek
        ..rollMissedDays = r.roll;
      // A new block, or the first rolling calendar, starts this week.
      if (startsBlock || _split.startDate == null) {
        _split.startDate = isoDay(mondayOf(clock.now()));
      }
    });
  }

  Future<void> _save() async {
    setState(() => _saving = true);
    try {
      await ref.read(databaseProvider).saveSplit(_split);
      _dirty = false;
      if (mounted) Navigator.of(context).pop();
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<bool> _confirmDiscard() async =>
      await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Text('Discard Changes?'),
          content: Text(
            widget.isNew
                ? 'This split won\'t be saved.'
                : 'Your changes to this split won\'t be saved.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Keep Editing'),
            ),
            TextButton(
              onPressed: () => Navigator.pop(ctx, true),
              style: TextButton.styleFrom(
                foregroundColor: context.colors.danger,
              ),
              child: const Text('Discard'),
            ),
          ],
        ),
      ) ==
      true;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final library = ref.watch(exercisesProvider).value ?? const {};
    final day = _current;
    final training = _split.trainingDays.length;
    final weeklySets = _split.trainingDays.fold(0, (a, d) => a + d.totalSets);
    final problem = _split.problem;

    return PopScope(
      canPop: !_dirty,
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop) return;
        if (await _confirmDiscard() && context.mounted) {
          setState(() => _dirty = false);
          Navigator.of(context).pop();
        }
      },
      child: Scaffold(
        appBar: AppBar(
          title: InkWell(
            onTap: _renameSplit,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisSize: MainAxisSize.min,
                  spacing: 4,
                  children: [
                    Flexible(
                      child: Text(_split.name, overflow: TextOverflow.ellipsis),
                    ),
                    const Icon(Icons.edit_outlined, size: 16),
                  ],
                ),
                Text(
                  '$training training day${training == 1 ? '' : 's'} · '
                  '$weeklySets sets',
                  style: text.bodySmall,
                ),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: _useTemplate, child: const Text('Templates')),
          ],
        ),
        body: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            InkWell(
              onTap: _editSchedule,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 4, 12, 8),
                child: Row(
                  spacing: 8,
                  children: [
                    Icon(
                      Icons.event_repeat,
                      size: 20,
                      color: context.colors.textMuted,
                    ),
                    Expanded(
                      child: Text(
                        scheduleSummary(_split),
                        style: text.bodySmall,
                      ),
                    ),
                    Icon(Icons.chevron_right, color: context.colors.textMuted),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 0),
              child: Wrap(
                spacing: 6,
                runSpacing: 6,
                children: [
                  for (final (i, d) in _split.days.indexed)
                    ChoiceChip(
                      label: Text(d.name),
                      selected: i == _day,
                      showCheckmark: false,
                      onSelected: (_) => setState(() => _day = i),
                    ),
                  ActionChip(
                    avatar: const Icon(Icons.add, size: 18),
                    label: const Text('Day'),
                    tooltip: 'Add a day',
                    onPressed: _addDay,
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 10, 4, 0),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(day.name, style: text.titleSmall),
                        Text(
                          day.isRest
                              ? 'Rest Day'
                              : '${day.totalSets} sets · about '
                                    '${estimateMinutes(day)} min',
                          style: text.bodySmall,
                        ),
                      ],
                    ),
                  ),
                  DropdownButton<int?>(
                    value: day.weekday,
                    underline: const SizedBox.shrink(),
                    onChanged: _setWeekday,
                    items: [
                      const DropdownMenuItem(
                        value: null,
                        child: Text('No Weekday'),
                      ),
                      for (var w = 1; w <= 7; w++)
                        DropdownMenuItem(value: w, child: Text(weekdayName(w))),
                    ],
                  ),
                  PopupMenuButton<String>(
                    tooltip: 'More for ${day.name}',
                    onSelected: (v) => switch (v) {
                      'rename' => _renameDay(),
                      'rest' => _change(() => day.isRest = !day.isRest),
                      'delete' => _deleteDay(),
                      _ => null,
                    },
                    itemBuilder: (_) => [
                      const PopupMenuItem(
                        value: 'rename',
                        child: Text('Rename'),
                      ),
                      PopupMenuItem(
                        value: 'rest',
                        child: Text(
                          day.isRest
                              ? 'Make It a Training Day'
                              : 'Make It a Rest Day',
                        ),
                      ),
                      if (_split.days.length > 1)
                        const PopupMenuItem(
                          value: 'delete',
                          child: Text('Delete Day'),
                        ),
                    ],
                  ),
                ],
              ),
            ),
            Expanded(
              child: day.isRest
                  ? Padding(
                      padding: const EdgeInsets.all(16),
                      child: Text(
                        'A rest day. It shows on the calendar, with nothing '
                        'to log.',
                        style: text.bodySmall,
                      ),
                    )
                  : ReorderableListView(
                      padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                      buildDefaultDragHandles: false,
                      onReorderItem: (from, to) => _change(
                        () => day.exercises.insert(
                          to,
                          day.exercises.removeAt(from),
                        ),
                      ),
                      footer: Padding(
                        padding: const EdgeInsets.only(top: 4),
                        child: OutlinedButton.icon(
                          onPressed: _addExercise,
                          icon: const Icon(Icons.add),
                          label: const Text('Add Exercise'),
                        ),
                      ),
                      children: [
                        for (final (i, t) in day.exercises.indexed)
                          _ExerciseCard(
                            key: ObjectKey(t),
                            index: i,
                            target: t,
                            exercise: library[t.exerciseId],
                            onTap: () => _editTarget(t, library[t.exerciseId]),
                          ),
                      ],
                    ),
            ),
          ],
        ),
        bottomNavigationBar: DecoratedBox(
          decoration: BoxDecoration(
            color: context.colors.surface,
            border: Border(top: BorderSide(color: context.colors.border)),
          ),
          child: SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 16),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: 6,
                children: [
                  if (problem != null)
                    Text(
                      problem,
                      textAlign: TextAlign.center,
                      style: text.bodySmall?.copyWith(
                        color: context.colors.warning,
                      ),
                    ),
                  FilledButton(
                    onPressed: problem == null && !_saving ? _save : null,
                    child: const Text('Save Split'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ExerciseCard extends StatelessWidget {
  const _ExerciseCard({
    super.key,
    required this.index,
    required this.target,
    required this.exercise,
    required this.onTap,
  });
  final int index;
  final ExerciseTarget target;
  final Exercise? exercise;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final name = exercise?.name ?? 'Exercise';
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Material(
        color: context.colors.surface,
        shape: RoundedRectangleBorder(
          side: BorderSide(color: context.colors.border),
          borderRadius: BorderRadius.circular(14),
        ),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(14),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(0, 6, 12, 6),
            child: Row(
              children: [
                ReorderableDragStartListener(
                  index: index,
                  child: Tooltip(
                    message: 'Reorder $name',
                    child: SizedBox(
                      width: 44,
                      height: 44,
                      child: Icon(
                        Icons.drag_indicator,
                        color: context.colors.textMuted,
                      ),
                    ),
                  ),
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(name, style: text.titleSmall),
                      Text(targetLabel(target), style: text.bodySmall),
                    ],
                  ),
                ),
                if (exercise case final e?)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: Theme.of(context).colorScheme.primaryContainer,
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      muscleName(e.primaryMuscle),
                      style: text.labelSmall?.copyWith(
                        color: Theme.of(context).colorScheme.onPrimaryContainer,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

sealed class _TargetResult {}

class _Save extends _TargetResult {
  _Save(this.target);
  final ExerciseTarget target;
}

class _Remove extends _TargetResult {}

/// Sets, rep range, load or RPE and rest for one exercise (FR-SPLIT-4).
class _TargetSheet extends StatefulWidget {
  const _TargetSheet({
    required this.target,
    required this.name,
    required this.equipment,
  });
  final ExerciseTarget target;
  final String name;

  /// What the exercise uses, for whether 0 kg is a load.
  final Equipment? equipment;

  @override
  State<_TargetSheet> createState() => _TargetSheetState();
}

class _TargetSheetState extends State<_TargetSheet> {
  late final t = widget.target;
  late final _min = TextEditingController(text: '${t.repMin}');
  late final _max = TextEditingController(text: '${t.repMax}');
  late final _load = TextEditingController(
    text: t.loadKg == null ? '' : _fmt(t.loadKg!),
  );

  static String _fmt(double v) =>
      v == v.roundToDouble() ? '${v.round()}' : '$v';

  static const _rests = [60, 90, 120, 150, 180, 240];
  static const _rpes = [6.0, 7.0, 7.5, 8.0, 8.5, 9.0, 9.5, 10.0];

  @override
  void dispose() {
    _min.dispose();
    _max.dispose();
    _load.dispose();
    super.dispose();
  }

  String? get _problem {
    final lo = int.tryParse(_min.text);
    final hi = int.tryParse(_max.text);
    if (lo == null || hi == null || lo < 1 || hi < 1) {
      return 'Enter the rep range.';
    }
    if (lo > hi) return 'The first number of reps can\'t be the bigger one.';
    if (_load.text.isNotEmpty) {
      final kg = double.tryParse(_load.text);
      if (kg == null) return 'Enter the load in kg, or leave it blank.';
      // A session wouldn't log it: only bodyweight and band work go at 0.
      if (!loadAllowed(kg, widget.equipment)) {
        return 'Enter a load above 0 kg, or leave it blank.';
      }
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final problem = _problem;
    Widget repField(TextEditingController c, String label) => Expanded(
      child: TextField(
        controller: c,
        keyboardType: TextInputType.number,
        inputFormatters: [FilteringTextInputFormatter.digitsOnly],
        decoration: InputDecoration(labelText: label),
        onChanged: (_) => setState(() {}),
      ),
    );

    return Padding(
      padding: EdgeInsets.fromLTRB(
        16,
        0,
        16,
        16 + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 14,
          children: [
            Text(widget.name, style: text.titleMedium?.copyWith(fontSize: 18)),
            Row(
              children: [
                Text('Sets', style: text.labelLarge),
                const Spacer(),
                IconButton.outlined(
                  tooltip: 'One set fewer',
                  onPressed: t.sets > 1 ? () => setState(() => t.sets--) : null,
                  icon: const Icon(Icons.remove),
                ),
                SizedBox(
                  width: 48,
                  child: Text(
                    '${t.sets}',
                    textAlign: TextAlign.center,
                    style: text.headlineSmall,
                  ),
                ),
                IconButton.outlined(
                  tooltip: 'One set more',
                  onPressed: t.sets < 20
                      ? () => setState(() => t.sets++)
                      : null,
                  icon: const Icon(Icons.add),
                ),
              ],
            ),
            Row(
              spacing: 12,
              children: [
                repField(_min, 'Reps, from'),
                repField(_max, 'Reps, to'),
              ],
            ),
            TextField(
              controller: _load,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              inputFormatters: [
                FilteringTextInputFormatter.allow(RegExp(r'[0-9.]')),
              ],
              decoration: const InputDecoration(
                labelText: 'Load',
                suffixText: 'kg',
                helperText: 'Optional. Sessions suggest it from last time.',
              ),
              onChanged: (_) => setState(() {}),
            ),
            Text('Effort (RPE)', style: text.labelLarge),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                ChoiceChip(
                  label: const Text('None'),
                  selected: t.rpe == null,
                  showCheckmark: false,
                  onSelected: (_) => setState(() => t.rpe = null),
                ),
                for (final r in _rpes)
                  ChoiceChip(
                    label: Text(_fmt(r)),
                    selected: t.rpe == r,
                    showCheckmark: false,
                    onSelected: (_) => setState(() => t.rpe = r),
                  ),
              ],
            ),
            Text('Rest Between Sets', style: text.labelLarge),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                for (final s in {..._rests, t.restS}.toList()..sort())
                  ChoiceChip(
                    label: Text(restLabel(s)),
                    selected: t.restS == s,
                    showCheckmark: false,
                    onSelected: (_) => setState(() => t.restS = s),
                  ),
              ],
            ),
            if (problem != null)
              Text(
                problem,
                style: text.bodySmall?.copyWith(color: context.colors.danger),
              ),
            FilledButton(
              onPressed: problem != null
                  ? null
                  : () {
                      t
                        ..repMin = int.parse(_min.text)
                        ..repMax = int.parse(_max.text)
                        ..loadKg = _load.text.isEmpty
                            ? null
                            : double.parse(_load.text);
                      Navigator.pop(context, _Save(t));
                    },
              child: Text('Save · ${targetLabelPreview()}'),
            ),
            TextButton(
              onPressed: () => Navigator.pop(context, _Remove()),
              style: TextButton.styleFrom(
                foregroundColor: context.colors.danger,
              ),
              child: const Text('Remove from This Day'),
            ),
          ],
        ),
      ),
    );
  }

  /// "3 × 8–12", from what's typed so far.
  String targetLabelPreview() {
    final lo = _min.text;
    final hi = _max.text;
    return '${t.sets} × ${lo == hi ? lo : '$lo–$hi'}';
  }
}

/// Asks for a name. Owns its text field, so the field lives until the
/// dialog has finished closing.
class _NameDialog extends StatefulWidget {
  const _NameDialog({required this.title, required this.initial});
  final String title;
  final String initial;

  @override
  State<_NameDialog> createState() => _NameDialogState();
}

class _NameDialogState extends State<_NameDialog> {
  late final _c = TextEditingController(text: widget.initial);

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: Text(widget.title),
    content: TextField(
      controller: _c,
      autofocus: true,
      maxLength: 40,
      textCapitalization: TextCapitalization.sentences,
      decoration: const InputDecoration(counterText: ''),
      onSubmitted: (v) => Navigator.pop(context, v.trim()),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: const Text('Cancel'),
      ),
      TextButton(
        onPressed: () => Navigator.pop(context, _c.text.trim()),
        child: const Text('OK'),
      ),
    ],
  );
}

typedef _Schedule = ({int? weeks, int? deloadWeek, bool roll});

/// "6-week blocks · deload in week 6 · missed days roll forward".
String scheduleSummary(SplitDraft s) => [
  if (s.weeks case final w?) ...[
    '$w-week blocks',
    if (s.deloadWeek case final d?) 'deload in week $d',
  ] else
    'No blocks',
  s.rollMissedDays ? 'missed days roll forward' : 'missed days are skipped',
].join(' · ');

/// Block length, deload week (FR-SPLIT-7) and rolling missed days
/// (FR-SPLIT-6).
class _ScheduleSheet extends StatefulWidget {
  const _ScheduleSheet({required this.initial});
  final _Schedule initial;

  @override
  State<_ScheduleSheet> createState() => _ScheduleSheetState();
}

class _ScheduleSheetState extends State<_ScheduleSheet> {
  late int? _weeks = widget.initial.weeks;
  late int? _deload = widget.initial.deloadWeek;
  late bool _roll = widget.initial.roll;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 10,
          children: [
            Text(
              'Blocks and Calendar',
              style: text.titleMedium?.copyWith(fontSize: 18),
            ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Train in Blocks'),
              subtitle: const Text(
                'Count the weeks of a 4–8 week block, with an optional '
                'lighter week.',
              ),
              value: _weeks != null,
              onChanged: (on) => setState(() {
                _weeks = on ? 6 : null;
                _deload = on ? 6 : null;
              }),
            ),
            if (_weeks case final weeks?) ...[
              Text('Weeks in a Block', style: text.labelLarge),
              Wrap(
                spacing: 6,
                children: [
                  for (var w = 4; w <= 8; w++)
                    ChoiceChip(
                      label: Text('$w'),
                      selected: weeks == w,
                      showCheckmark: false,
                      onSelected: (_) => setState(() {
                        // Keep a last-week deload last.
                        if (_deload == weeks || (_deload ?? 0) > w) _deload = w;
                        _weeks = w;
                      }),
                    ),
                ],
              ),
              Text('Deload Week', style: text.labelLarge),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: [
                  ChoiceChip(
                    label: const Text('None'),
                    selected: _deload == null,
                    showCheckmark: false,
                    onSelected: (_) => setState(() => _deload = null),
                  ),
                  for (var w = 1; w <= weeks; w++)
                    ChoiceChip(
                      label: Text('Week $w'),
                      selected: _deload == w,
                      showCheckmark: false,
                      onSelected: (_) => setState(() => _deload = w),
                    ),
                ],
              ),
              Text(
                'In the deload week, sessions plan half the sets at your '
                'usual loads, and no load increases.',
                style: text.bodySmall,
              ),
            ],
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Roll Missed Days Forward'),
              subtitle: const Text(
                'Miss Wednesday\'s Pull and Friday shows Pull; the days '
                'after it move along. Off: a missed day is skipped.',
              ),
              value: _roll,
              onChanged: (on) => setState(() => _roll = on),
            ),
            FilledButton(
              onPressed: () => Navigator.pop<_Schedule>(context, (
                weeks: _weeks,
                deloadWeek: _deload,
                roll: _roll,
              )),
              child: const Text('Done'),
            ),
          ],
        ),
      ),
    );
  }
}
