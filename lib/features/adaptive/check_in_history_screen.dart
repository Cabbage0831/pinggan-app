import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/providers.dart';
import '../../data/database.dart';
import '../../theme/app_theme.dart';
import '../common/load_state.dart';
import '../common/widgets.dart';
import 'check_in_screen.dart';

String checkInDate(String iso) =>
    DateFormat('EEE, d MMM y').format(DateTime.parse(iso));

/// "2,100 → 1,900 kcal", or what was done instead.
String checkInResult(TargetAdjustment a) => switch (a.outcome) {
  CheckInOutcome.accepted || CheckInOutcome.auto =>
    a.kcalTarget != a.oldKcal
        ? '${groupDigits(a.oldKcal)} → ${kcal(a.kcalTarget)}'
        : a.proteinG != a.oldProteinG
        ? 'Protein ${a.oldProteinG} → ${grams(a.proteinG)}'
        : 'Stayed at ${kcal(a.kcalTarget)}',
  CheckInOutcome.kept => 'Kept ${kcal(a.oldKcal)}',
  CheckInOutcome.skipped => 'Skipped',
  CheckInOutcome.undone => 'Undone, back to ${kcal(a.oldKcal)}',
};

/// Every weekly check-in, newest first; tap one to see its working.
class CheckInHistoryScreen extends ConsumerWidget {
  const CheckInHistoryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(checkInsProvider);
    final rows = state.value;
    return Scaffold(
      appBar: AppBar(title: const Text('Check-In History')),
      body: rows == null
          ? LoadingOrFailed('Your check-ins', states: [state])
          : ListView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
              children: [
                Material(
                  color: context.colors.surface,
                  clipBehavior: Clip.antiAlias,
                  shape: RoundedRectangleBorder(
                    side: BorderSide(color: context.colors.border),
                    borderRadius: BorderRadius.circular(AppRadii.card),
                  ),
                  child: Column(
                    children: [
                      for (final (i, a) in rows.indexed) ...[
                        if (i > 0) const Divider(),
                        ListTile(
                          title: Text(checkInResult(a)),
                          subtitle: Text(
                            [
                              checkInDate(a.date),
                              if (a.burnKcal case final burn?)
                                'burn ~${kcal((burn / 10).round() * 10)}',
                            ].join(' · '),
                          ),
                          trailing: const Icon(Icons.chevron_right),
                          onTap: () => Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) => CheckInScreen.past(a.id),
                            ),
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
