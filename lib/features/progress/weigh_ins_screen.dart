import 'package:clock/clock.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/providers.dart';
import '../../data/database.dart';
import '../../data/progress_queries.dart';
import '../../data/queries.dart';
import '../../domain/progress.dart';
import '../../domain/training.dart';
import '../../theme/app_theme.dart';
import '../common/load_state.dart';
import '../common/widgets.dart';

final _allWeightsProvider = StreamProvider<List<BodyMetric>>(
  (ref) => ref.watch(databaseProvider).watchAllWeights(),
);

String _longDate(String iso) =>
    DateFormat('EEE, d MMM y').format(DateTime.parse(iso));

/// Every weigh-in, newest first: add a missed day, change a weight or its
/// date, or delete one.
class WeighInsScreen extends ConsumerWidget {
  const WeighInsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = Theme.of(context).textTheme;
    final weightsState = ref.watch(_allWeightsProvider);
    final weights = weightsState.value;
    final db = ref.read(databaseProvider);

    void say(String m) =>
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(m)));

    /// Saves [w] (new if null) as [kg] on [date]. A date that already has a
    /// weigh-in is replaced, after asking.
    Future<void> save(BodyMetric? w, ({String date, double kg}) v) async {
      final there = await db.weightOn(v.date);
      if (there != null && there.id != w?.id) {
        if (!context.mounted) return;
        final ok = await confirmDanger(
          context,
          title: 'Replace That Weigh-In?',
          body:
              '${_longDate(v.date)} already has ${kgLabel(there.weightKg)} '
              'kg. One weigh-in a day: it\'s replaced with '
              '${kgLabel(v.kg)} kg.',
          action: 'Replace',
        );
        if (!ok) return;
      }
      if (w == null) {
        await db.saveWeight(date: v.date, kg: v.kg);
      } else {
        await db.updateWeight(w.id, date: v.date, kg: v.kg);
      }
    }

    Future<void> edit(BodyMetric? w) async {
      final v = await showDialog<({String date, double kg})>(
        context: context,
        builder: (_) => _WeighInDialog(weighIn: w),
      );
      if (v != null) await save(w, v);
    }

    Future<void> delete(BodyMetric w) async {
      final ok = await confirmDanger(
        context,
        title: 'Delete This Weigh-In?',
        body:
            '${kgLabel(w.weightKg)} kg on ${_longDate(w.date)} comes off '
            'your weight trend. This can\'t be undone.',
      );
      if (!ok) return;
      await db.deleteWeight(w.id);
      say('Weigh-in deleted.');
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Weigh-Ins')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: [
          Align(
            alignment: Alignment.centerLeft,
            child: OutlinedButton.icon(
              onPressed: () => edit(null),
              icon: const Icon(Icons.add),
              label: const Text('Add Weigh-In'),
            ),
          ),
          const SizedBox(height: 12),
          if (weights == null)
            LoadingOrFailed('Your weigh-ins', states: [weightsState])
          else if (weights.isEmpty)
            Text('No weigh-ins yet.', style: text.bodyMedium)
          else
            // A Material, not a coloured box, so the rows' tap ripples show.
            Material(
              color: context.colors.surface,
              clipBehavior: Clip.antiAlias,
              shape: RoundedRectangleBorder(
                side: BorderSide(color: context.colors.border),
                borderRadius: BorderRadius.circular(AppRadii.card),
              ),
              child: Column(
                children: [
                  for (final (i, w) in weights.indexed) ...[
                    if (i > 0) const Divider(),
                    ListTile(
                      title: Text('${kgLabel(w.weightKg)} kg'),
                      subtitle: Text(
                        unusualWeighIn(
                              (date: w.date, kg: w.weightKg),
                              switch (weights.elementAtOrNull(i + 1)) {
                                final b? => (date: b.date, kg: b.weightKg),
                                null => null,
                              },
                            )
                            ? '${_longDate(w.date)}\nUnusual jump, probably '
                                  'water'
                            : _longDate(w.date),
                      ),
                      onTap: () => edit(w),
                      trailing: PopupMenuButton<bool>(
                        tooltip: 'More for ${_longDate(w.date)}',
                        onSelected: (isEdit) => isEdit ? edit(w) : delete(w),
                        itemBuilder: (_) => const [
                          PopupMenuItem(value: true, child: Text('Edit')),
                          PopupMenuItem(value: false, child: Text('Delete')),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ),
        ],
      ),
    );
  }
}

/// A weigh-in's kg and day (today or earlier). New when [weighIn] is null.
class _WeighInDialog extends StatefulWidget {
  const _WeighInDialog({required this.weighIn});
  final BodyMetric? weighIn;

  @override
  State<_WeighInDialog> createState() => _WeighInDialogState();
}

class _WeighInDialogState extends State<_WeighInDialog> {
  late final _kg = TextEditingController(
    text: widget.weighIn == null ? '' : kgLabel(widget.weighIn!.weightKg),
  );
  late String _date = widget.weighIn?.date ?? isoDay(clock.now());

  @override
  void dispose() {
    _kg.dispose();
    super.dispose();
  }

  double? get _value {
    final v = double.tryParse(_kg.text.trim());
    // The database accepts 20–400 kg (BodyMetrics).
    return v != null && v >= 20 && v <= 400 ? v : null;
  }

  @override
  Widget build(BuildContext context) {
    final v = _value;
    return AlertDialog(
      title: Text(widget.weighIn == null ? 'Add Weigh-In' : 'Edit Weigh-In'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 12,
        children: [
          TextField(
            controller: _kg,
            autofocus: true,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            inputFormatters: [
              FilteringTextInputFormatter.allow(RegExp(r'[0-9.]')),
            ],
            decoration: InputDecoration(
              labelText: 'Weight',
              suffixText: 'kg',
              errorText: _kg.text.isNotEmpty && v == null
                  ? 'Between 20 and 400 kg'
                  : null,
            ),
            onChanged: (_) => setState(() {}),
          ),
          OutlinedButton.icon(
            icon: const Icon(Icons.calendar_today_outlined, size: 18),
            label: Text(_longDate(_date)),
            onPressed: () async {
              final picked = await showDatePicker(
                context: context,
                initialDate: DateTime.parse(_date),
                firstDate: DateTime(2020),
                lastDate: clock.now(),
              );
              if (picked != null) setState(() => _date = isoDay(picked));
            },
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: v == null
              ? null
              : () => Navigator.of(context).pop((date: _date, kg: v)),
          child: const Text('Save'),
        ),
      ],
    );
  }
}
