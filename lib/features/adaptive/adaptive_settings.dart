import 'package:clock/clock.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/providers.dart';
import '../../data/adaptive_queries.dart';
import '../../data/database.dart';
import '../../data/fake_data.dart';
import '../../data/queries.dart';
import '../../domain/splits.dart';
import '../common/widgets.dart';

/// The Adaptive Targets rows' names and dialogs (Settings).

String adaptiveModeLabel(AdaptiveMode m) => switch (m) {
  AdaptiveMode.off => 'Off',
  AdaptiveMode.ask => 'Ask Me',
  AdaptiveMode.automatic => 'Automatic',
};

String _modeHint(AdaptiveMode m) => switch (m) {
  AdaptiveMode.off => 'Your target stays as your goal set it',
  AdaptiveMode.ask => 'You see the new target and choose',
  AdaptiveMode.automatic => 'New targets apply by themselves, with Undo',
};

String pauseReasonLabel(PauseReason r) => switch (r) {
  PauseReason.injury => 'Injury',
  PauseReason.sick => 'Sick',
  PauseReason.travel => 'Travelling',
  PauseReason.other => 'Something Else',
};

/// Asks for one of [options]; null if closed.
Future<T?> _pickOne<T>(
  BuildContext context, {
  required String title,
  required List<T> options,
  required String Function(T) label,
  String Function(T)? hint,
  T? current,
}) => showDialog<T>(
  context: context,
  builder: (context) => SimpleDialog(
    title: Text(title),
    children: [
      for (final o in options)
        ListTile(
          selected: o == current,
          title: Text(label(o)),
          subtitle: hint == null ? null : Text(hint(o)),
          trailing: o == current
              ? const ExcludeSemantics(child: Icon(Icons.check))
              : null,
          onTap: () => Navigator.of(context).pop(o),
        ),
    ],
  ),
);

Future<void> pickAdaptiveMode(
  BuildContext context,
  AppDatabase db,
  AdaptiveMode current,
) async {
  final m = await _pickOne(
    context,
    title: 'Weekly Check-In',
    options: AdaptiveMode.values,
    label: adaptiveModeLabel,
    hint: _modeHint,
    current: current,
  );
  if (m != null) await db.saveAdaptiveMode(m);
}

Future<void> pickCheckInDay(
  BuildContext context,
  AppDatabase db,
  int current,
) async {
  final d = await _pickOne(
    context,
    title: 'Check-In Day',
    options: [for (var d = 1; d <= 7; d++) d],
    label: weekdayName,
    current: current,
  );
  if (d != null) await db.saveCheckInDay(d);
}

/// Asks why, then pauses from [from] (today when null).
Future<void> pauseAdaptiveTargets(
  BuildContext context,
  AppDatabase db, {
  String? from,
}) async {
  final reason = await _pickOne(
    context,
    title: 'Why Are You Pausing?',
    options: PauseReason.values,
    label: pauseReasonLabel,
  );
  if (reason == null) return;
  await db.pauseAdaptive(from ?? isoDay(clock.now()), reason);
  if (!context.mounted) return;
  ScaffoldMessenger.of(context).showSnackBar(
    const SnackBar(
      content: Text(
        'Paused. Your target stays put and these days won\'t count. '
        'Resume in Settings.',
      ),
    ),
  );
}

/// Dev build only: fills the last four weeks with made-up meals and
/// weigh-ins, so a check-in can be tried on day one, and takes them out
/// again.
class FakeDataRow extends ConsumerWidget {
  const FakeDataRow({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final db = ref.read(databaseProvider);
    return SwitchRow(
      title: 'Fake 4 Weeks of Data',
      subtitle:
          'Fills empty days, to try a check-in. Off removes them, and any '
          'check-ins made meanwhile.',
      padding: const EdgeInsets.fromLTRB(16, 6, 12, 6),
      value: ref.watch(fakeDataOnProvider).value ?? false,
      onChanged: (on) => on ? db.addFakeMonth() : db.removeFakeMonth(),
    );
  }
}

final fakeDataOnProvider = StreamProvider<bool>(
  (ref) => ref.watch(databaseProvider).watchFakeMonthOn(),
);
