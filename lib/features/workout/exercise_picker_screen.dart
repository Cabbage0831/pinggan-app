import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/providers.dart';
import '../../data/database.dart';
import '../../data/workout_queries.dart';
import '../../domain/splits.dart';
import '../../theme/app_theme.dart';

/// Picks an exercise from the library by name or muscle (FR-SPLIT-3), or
/// adds the user's own (FR-SPLIT-9). Returns the exercise's ID.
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
      backgroundColor: AppColors.surface,
      builder: (_) => _NewExerciseSheet(name: _query.trim(), muscle: _muscle),
    );
    if (e != null && mounted) Navigator.of(context).pop(e.id);
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final q = _query.trim().toLowerCase();
    final all = (ref.watch(exercisesProvider).value ?? const {}).values;
    final shown =
        [
          for (final e in all)
            if ((q.isEmpty || e.name.toLowerCase().contains(q)) &&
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

/// Name, muscles and equipment for the user's own exercise (FR-SPLIT-9).
class _NewExerciseSheet extends ConsumerStatefulWidget {
  const _NewExerciseSheet({required this.name, required this.muscle});
  final String name;
  final Muscle? muscle;

  @override
  ConsumerState<_NewExerciseSheet> createState() => _NewExerciseSheetState();
}

class _NewExerciseSheetState extends ConsumerState<_NewExerciseSheet> {
  late final _name = TextEditingController(text: widget.name);
  late Muscle? _primary = widget.muscle;
  final _secondary = <Muscle>{};
  Equipment? _equipment;
  bool _saving = false;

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
              'New Exercise',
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
              onPressed: !ready || _saving
                  ? null
                  : () async {
                      setState(() => _saving = true);
                      final e = await ref
                          .read(databaseProvider)
                          .addCustomExercise(
                            name: _name.text.trim(),
                            primary: _primary!,
                            secondary: _secondary.toList(),
                            equipment: _equipment!,
                          );
                      if (context.mounted) Navigator.of(context).pop(e);
                    },
              child: const Text('Add Exercise'),
            ),
          ],
        ),
      ),
    );
  }
}
