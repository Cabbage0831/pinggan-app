import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/providers.dart';
import '../../data/database.dart';
import '../../data/workout_queries.dart';
import '../../domain/splits.dart';
import '../../theme/app_theme.dart';

/// Picks an exercise from the library by name or muscle (FR-SPLIT-3), or
/// adds, edits or deletes the user's own (FR-SPLIT-9). Returns the
/// exercise's ID.
class ExercisePickerScreen extends ConsumerStatefulWidget {
  const ExercisePickerScreen({super.key});

  @override
  ConsumerState<ExercisePickerScreen> createState() =>
      _ExercisePickerScreenState();
}

class _ExercisePickerScreenState extends ConsumerState<ExercisePickerScreen> {
  String _query = '';
  Muscle? _muscle;

  Future<void> _newExercise() async {
    final e = await showModalBottomSheet<Exercise>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      backgroundColor: context.colors.surface,
      builder: (_) => _NewExerciseSheet(name: _query.trim(), muscle: _muscle),
    );
    if (e != null && mounted) Navigator.of(context).pop(e.id);
  }

  Future<void> _editExercise(Exercise e) => showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    backgroundColor: context.colors.surface,
    builder: (_) => _NewExerciseSheet.edit(e),
  );

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final q = _query.trim().toLowerCase();
    final all = (ref.watch(exercisesProvider).value ?? const {}).values;
    final shown =
        [
          for (final e in all)
            if (!e.deleted &&
                (q.isEmpty || e.name.toLowerCase().contains(q)) &&
                (_muscle == null ||
                    e.primaryMuscle == _muscle ||
                    e.secondaryMuscles.contains(_muscle)))
              e,
        ]..sort((a, b) {
          // The chosen muscle's main exercises first, then by name.
          final pa = a.primaryMuscle == _muscle ? 0 : 1;
          final pb = b.primaryMuscle == _muscle ? 0 : 1;
          return pa != pb ? pa - pb : a.name.compareTo(b.name);
        });

    return Scaffold(
      appBar: AppBar(
        title: const Text('Add Exercise'),
        actions: [
          TextButton(onPressed: _newExercise, child: const Text('New')),
        ],
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 0),
            child: TextField(
              autofocus: false,
              decoration: const InputDecoration(
                hintText: 'Search exercises',
                prefixIcon: Icon(Icons.search),
              ),
              onChanged: (v) => setState(() => _query = v),
            ),
          ),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 4),
            child: Row(
              spacing: 6,
              children: [
                ChoiceChip(
                  label: const Text('All'),
                  selected: _muscle == null,
                  showCheckmark: false,
                  onSelected: (_) => setState(() => _muscle = null),
                ),
                for (final m in Muscle.values)
                  ChoiceChip(
                    label: Text(muscleName(m)),
                    selected: _muscle == m,
                    showCheckmark: false,
                    onSelected: (_) => setState(() => _muscle = m),
                  ),
              ],
            ),
          ),
          Expanded(
            child: shown.isEmpty
                ? Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      spacing: 8,
                      children: [
                        Text('No match', style: text.titleSmall),
                        OutlinedButton(
                          onPressed: _newExercise,
                          child: Text(
                            q.isEmpty
                                ? 'Add Your Own'
                                : 'Add "${_query.trim()}"',
                          ),
                        ),
                      ],
                    ),
                  )
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                    itemCount: shown.length,
                    separatorBuilder: (_, _) => const Divider(),
                    itemBuilder: (_, i) {
                      final e = shown[i];
                      return InkWell(
                        onTap: () => Navigator.of(context).pop(e.id),
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(minHeight: 56),
                          child: Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Text(e.name, style: text.titleSmall),
                                    Text(
                                      [
                                        muscleName(e.primaryMuscle),
                                        equipmentName(e.equipment),
                                        if (e.isCustom) 'My exercise',
                                      ].join(' · '),
                                      style: text.bodySmall,
                                    ),
                                  ],
                                ),
                              ),
                              if (e.isCustom)
                                IconButton(
                                  tooltip: 'Edit',
                                  onPressed: () => _editExercise(e),
                                  icon: const Icon(Icons.edit_outlined),
                                ),
                              Icon(
                                Icons.add_circle_outline,
                                color: Theme.of(context).colorScheme.primary,
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

/// Name, muscles and equipment for the user's own exercise (FR-SPLIT-9):
/// a new one, or [existing] to change or delete.
class _NewExerciseSheet extends ConsumerStatefulWidget {
  const _NewExerciseSheet({required this.name, required this.muscle})
    : existing = null;
  _NewExerciseSheet.edit(Exercise this.existing)
    : name = existing.name,
      muscle = existing.primaryMuscle;
  final String name;
  final Muscle? muscle;
  final Exercise? existing;

  @override
  ConsumerState<_NewExerciseSheet> createState() => _NewExerciseSheetState();
}

class _NewExerciseSheetState extends ConsumerState<_NewExerciseSheet> {
  late final _name = TextEditingController(text: widget.name);
  late Muscle? _primary = widget.muscle;
  late final _secondary = <Muscle>{...?widget.existing?.secondaryMuscles};
  late Equipment? _equipment = widget.existing?.equipment;
  bool _saving = false;

  Future<void> _save() async {
    setState(() => _saving = true);
    final db = ref.read(databaseProvider);
    final old = widget.existing;
    if (old == null) {
      final e = await db.addCustomExercise(
        name: _name.text.trim(),
        primary: _primary!,
        secondary: _secondary.toList(),
        equipment: _equipment!,
      );
      if (mounted) Navigator.of(context).pop(e);
    } else {
      await db.updateCustomExercise(
        old.id,
        name: _name.text.trim(),
        primary: _primary!,
        secondary: _secondary.toList(),
        equipment: _equipment!,
      );
      if (mounted) Navigator.of(context).pop();
    }
  }

  Future<void> _delete() async {
    final e = widget.existing!;
    final db = ref.read(databaseProvider);
    final used = await db.splitsUsingExercise(e.id);
    if (!mounted) return;
    if (used.isNotEmpty) {
      await showDialog<void>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Text('Exercise In Use'),
          content: Text(
            '${e.name} is planned in ${used.join(', ')}. '
            'Remove it from ${used.length == 1 ? 'that split' : 'those splits'}'
            ' first.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('OK'),
            ),
          ],
        ),
      );
      return;
    }
    final sure =
        await showDialog<bool>(
          context: context,
          builder: (ctx) => AlertDialog(
            title: const Text('Delete Exercise?'),
            content: Text(
              '${e.name} will leave your library. '
              'Past workouts keep their sets.',
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx, false),
                child: const Text('Cancel'),
              ),
              TextButton(
                onPressed: () => Navigator.pop(ctx, true),
                style: TextButton.styleFrom(
                  foregroundColor: context.colors.danger,
                ),
                child: const Text('Delete'),
              ),
            ],
          ),
        ) ==
        true;
    if (!sure || !mounted) return;
    setState(() => _saving = true);
    await db.deleteCustomExercise(e.id);
    if (mounted) Navigator.of(context).pop();
  }

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final ready =
        _name.text.trim().isNotEmpty && _primary != null && _equipment != null;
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
          spacing: 12,
          children: [
            Text(
              widget.existing == null ? 'New Exercise' : 'Edit Exercise',
              style: text.titleMedium?.copyWith(fontSize: 18),
            ),
            TextField(
              controller: _name,
              autofocus: widget.name.isEmpty,
              maxLength: 80,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(
                labelText: 'Name',
                counterText: '',
              ),
              onChanged: (_) => setState(() {}),
            ),
            Text('Main Muscle', style: text.labelLarge),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                for (final m in Muscle.values)
                  ChoiceChip(
                    label: Text(muscleName(m)),
                    selected: _primary == m,
                    showCheckmark: false,
                    onSelected: (_) => setState(() {
                      _primary = m;
                      _secondary.remove(m);
                    }),
                  ),
              ],
            ),
            Text('Also works (optional)', style: text.labelLarge),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                for (final m in Muscle.values)
                  if (m != _primary)
                    FilterChip(
                      label: Text(muscleName(m)),
                      selected: _secondary.contains(m),
                      onSelected: (on) => setState(
                        () => on ? _secondary.add(m) : _secondary.remove(m),
                      ),
                    ),
              ],
            ),
            Text('Equipment', style: text.labelLarge),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                for (final e in Equipment.values)
                  ChoiceChip(
                    label: Text(equipmentName(e)),
                    selected: _equipment == e,
                    showCheckmark: false,
                    onSelected: (_) => setState(() => _equipment = e),
                  ),
              ],
            ),
            FilledButton(
              onPressed: !ready || _saving ? null : _save,
              child: Text(
                widget.existing == null ? 'Add Exercise' : 'Save Changes',
              ),
            ),
            if (widget.existing != null)
              TextButton(
                onPressed: _saving ? null : _delete,
                style: TextButton.styleFrom(
                  foregroundColor: context.colors.danger,
                ),
                child: const Text('Delete Exercise'),
              ),
          ],
        ),
      ),
    );
  }
}
