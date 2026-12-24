import 'package:clock/clock.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/providers.dart';
import '../../data/progress_queries.dart';
import '../../data/queries.dart';
import '../../domain/training.dart';

const _route = 'log-weight';

/// Asks for today's weight and saves it (FR-ACC-8), starting from the last
/// one. Opens over whatever is showing. Does nothing while it's already
/// open, e.g. for a second tap on the reminder.
Future<void> showLogWeight(BuildContext context, WidgetRef ref) async {
  final db = ref.read(databaseProvider);
  final last = await db.latestWeight();
  if (!context.mounted || _isOpen(Navigator.of(context))) return;
  final kg = await showDialog<double>(
    context: context,
    routeSettings: const RouteSettings(name: _route),
    builder: (_) => _WeightDialog(current: last?.weightKg),
  );
  if (kg == null) return;
  await db.saveWeight(date: isoDay(clock.now()), kg: kg);
}

bool _isOpen(NavigatorState navigator) {
  var open = false;
  // Stops at the first route, so it looks at the top one and pops nothing.
  navigator.popUntil((route) {
    open = route.settings.name == _route;
    return true;
  });
  return open;
}

class _WeightDialog extends StatefulWidget {
  const _WeightDialog({required this.current});
  final double? current;

  @override
  State<_WeightDialog> createState() => _WeightDialogState();
}

class _WeightDialogState extends State<_WeightDialog> {
  // Disposed in dispose(), after the closing animation (see price_dialogs).
  late final _kg = TextEditingController(
    text: widget.current == null ? '' : kgLabel(widget.current!),
  );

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
      title: const Text('Today\'s Weight'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 12,
        children: [
          const Text(
            'Weigh in at the same time each day, e.g. after waking. '
            'One weight a day: saving again replaces it.',
          ),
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
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: v == null ? null : () => Navigator.of(context).pop(v),
          child: const Text('Save'),
        ),
      ],
    );
  }
}
