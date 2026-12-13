import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/providers.dart';
import '../../domain/splits.dart';
import '../../theme/app_theme.dart';

// Each dialog owns its text controllers and disposes them in
// State.dispose, after the closing animation (see price_dialogs.dart).

final _decimal = [FilteringTextInputFormatter.allow(RegExp(r'[0-9.]'))];
final _whole = [FilteringTextInputFormatter.digitsOnly];

/// The weekly food budget (FR-COST-12). Pops the new budget, `0` for no
/// budget, or null if cancelled.
class BudgetDialog extends StatefulWidget {
  const BudgetDialog({super.key, required this.current});
  final double? current;

  @override
  State<BudgetDialog> createState() => _BudgetDialogState();
}

class _BudgetDialogState extends State<BudgetDialog> {
  late final _rm = TextEditingController(
    text: widget.current == null
        ? ''
        : widget.current! == widget.current!.roundToDouble()
        ? '${widget.current!.round()}'
        : widget.current!.toStringAsFixed(2),
  );

  @override
  void dispose() {
    _rm.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final v = double.tryParse(_rm.text.trim());
    final ok = v != null && v > 0;
    return AlertDialog(
      title: const Text('Weekly Food Budget'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 12,
        children: [
          const Text(
            'Today and Progress show your spend against it, Monday to '
            'Sunday.',
          ),
          TextField(
            controller: _rm,
            autofocus: true,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            inputFormatters: _decimal,
            decoration: const InputDecoration(
              labelText: 'Budget a Week',
              prefixText: 'RM ',
            ),
            onChanged: (_) => setState(() {}),
          ),
        ],
      ),
      actions: [
        if (widget.current != null)
          TextButton(
            onPressed: () => Navigator.of(context).pop(0.0),
            child: const Text('No Budget'),
          ),
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: ok ? () => Navigator.of(context).pop(v) : null,
          child: const Text('Save'),
        ),
      ],
    );
  }
}

/// The sets-per-muscle range (FR-SPLIT-5). Pops the new range or null.
class SetsRangeDialog extends StatefulWidget {
  const SetsRangeDialog({super.key, required this.current});
  final SetsRange current;

  @override
  State<SetsRangeDialog> createState() => _SetsRangeDialogState();
}

class _SetsRangeDialogState extends State<SetsRangeDialog> {
  late final _low = TextEditingController(text: '${widget.current.low}');
  late final _high = TextEditingController(text: '${widget.current.high}');

  @override
  void dispose() {
    _low.dispose();
    _high.dispose();
    super.dispose();
  }

  SetsRange? get _range {
    final low = int.tryParse(_low.text);
    final high = int.tryParse(_high.text);
    if (low == null || high == null) return null;
    final r = (low: low, high: high);
    return isValidSetsRange(r) ? r : null;
  }

  @override
  Widget build(BuildContext context) {
    final r = _range;
    Widget field(String label, TextEditingController c) => Expanded(
      child: TextField(
        controller: c,
        keyboardType: TextInputType.number,
        inputFormatters: _whole,
        decoration: InputDecoration(labelText: label, suffixText: 'sets'),
        onChanged: (_) => setState(() {}),
      ),
    );
    return AlertDialog(
      title: const Text('Sets per Muscle a Week'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 12,
        children: [
          const Text(
            'Workout flags chest, back, shoulders, arms and legs outside '
            'this range. 10–20 suits most lifters.',
          ),
          Row(
            spacing: 12,
            children: [field('At Least', _low), field('At Most', _high)],
          ),
          if (r == null)
            Text(
              'Between 1 and 40, the first below the second.',
              style: Theme.of(context).textTheme.bodySmall
                  ?.copyWith(color: context.colors.danger),
            ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(defaultSetsRange),
          child: const Text('Reset to 10–20'),
        ),
        FilledButton(
          onPressed: r == null ? null : () => Navigator.of(context).pop(r),
          child: const Text('Save'),
        ),
      ],
    );
  }
}

/// Where the user buys food (FR-ACC-7). Pops (state, district) or null.
class AreaDialog extends ConsumerStatefulWidget {
  const AreaDialog({super.key, required this.state, required this.district});
  final String state;
  final String district;

  @override
  ConsumerState<AreaDialog> createState() => _AreaDialogState();
}

class _AreaDialogState extends ConsumerState<AreaDialog> {
  late String _state = widget.state;
  late String? _district = widget.district;

  @override
  Widget build(BuildContext context) {
    final areas = ref.watch(areasProvider).value ?? const [];
    final districts =
        areas.where((a) => a.name == _state).firstOrNull?.districts ??
        const <String>[];
    return AlertDialog(
      title: const Text('Your Area'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 12,
        children: [
          const Text('Meal costs use PriceCatcher prices from here.'),
          DropdownButtonFormField<String>(
            initialValue: areas.any((a) => a.name == _state) ? _state : null,
            isExpanded: true,
            decoration: const InputDecoration(labelText: 'State'),
            items: [
              for (final a in areas)
                DropdownMenuItem(value: a.name, child: Text(a.name)),
            ],
            onChanged: (v) => setState(() {
              _state = v!;
              _district = null;
            }),
          ),
          DropdownButtonFormField<String>(
            key: ValueKey(_state),
            initialValue: districts.contains(_district) ? _district : null,
            isExpanded: true,
            hint: const Text('Choose'),
            decoration: const InputDecoration(labelText: 'District'),
            items: [
              for (final d in districts)
                DropdownMenuItem(value: d, child: Text(d)),
            ],
            onChanged: (v) => setState(() => _district = v),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: _district == null
              ? null
              : () => Navigator.of(context).pop((_state, _district!)),
          child: const Text('Save'),
        ),
      ],
    );
  }
}
