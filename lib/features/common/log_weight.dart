import 'package:clock/clock.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/providers.dart';
import '../../app/reminders.dart';
import '../../data/enums.dart';
import '../../data/progress_queries.dart';
import '../../data/queries.dart';
import '../../domain/reminder_text.dart';
import '../../domain/reminders.dart';
import '../../domain/streaks.dart';
import '../../domain/training.dart';

const _route = 'log-weight';

/// Asks for today's weight and saves it (FR-ACC-8), starting from the last
/// one. Opens over whatever is showing. Does nothing while it's already
/// open, e.g. for a second tap on the reminder.
Future<void> showLogWeight(BuildContext context, WidgetRef ref) async {
  final db = ref.read(databaseProvider);
  final last = await db.latestWeight();
  if (!context.mounted || _isOpen(Navigator.of(context))) return;
  // Used after saving, when this screen may have closed.
  final providers = ProviderScope.containerOf(context, listen: false);
  final messenger = ScaffoldMessenger.of(context);
  final kg = await showDialog<double>(
    context: context,
    routeSettings: const RouteSettings(name: _route),
    builder: (_) => _WeightDialog(current: last?.weightKg),
  );
  if (kg == null) return;
  final now = clock.now();
  await db.saveWeight(date: isoDay(now), kg: kg);
  // Only the day's first weigh-in: changing it reaches nothing new.
  if (last?.date == isoDay(now)) return;
  if (await _milestone(providers, now) case final text?) {
    messenger.showSnackBar(SnackBar(content: Text(text)));
  }
}

/// What to say if the weigh-in just saved reached a milestone (R9, C).
Future<String?> _milestone(ProviderContainer providers, DateTime today) async {
  final db = providers.read(databaseProvider);
  final weighIn = reminderSettings(await db.select(db.reminders).get())
      .firstWhere((r) => r.kind == ReminderKind.weighIn);
  final offDays = weighIn.enabled ? weighIn.offDays : const <int>{};
  final reached = weighInMilestone(
    await db.weighInDates(),
    today: today,
    offDays: offDays,
    breaks: await providers.read(breaksProvider.future),
  );
  return reached == null
      ? null
      : weighInMilestoneText(reached, daily: offDays.isEmpty);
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
