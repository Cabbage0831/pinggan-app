import 'package:clock/clock.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/providers.dart';
import '../../data/adaptive_queries.dart';
import '../../data/database.dart';
import '../../data/queries.dart';
import '../../data/settings_queries.dart';
import '../../domain/adaptive.dart';
import '../common/widgets.dart';
import 'adaptive_settings.dart';
import 'check_in_screen.dart';

/// What a check-in still needs: "2 more weigh-ins and 3 more full days".
String checkInNeeds(CheckIn c) {
  String more(int n, String one) => '$n more $one${n == 1 ? '' : 's'}';
  final needs = [
    if (c.weighInsShort > 0)
      more(c.weighInsShort, 'weigh-in')
    else if (c.spanShort)
      'weigh-ins over $minWeighInSpanDays days or more',
    if (c.daysShort > 0) more(c.daysShort, 'full day'),
  ];
  return needs.join(' and ');
}

/// Today's card about adaptive targets (item 16), or nothing. [today] is
/// 'YYYY-MM-DD'.
class AdaptiveNoteCard extends ConsumerWidget {
  const AdaptiveNoteCard({super.key, required this.today});
  final String today;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final note = ref.watch(adaptiveNoteProvider(today));
    if (note == null) return const SizedBox.shrink();
    final db = ref.read(databaseProvider);

    void open(Widget page) =>
        Navigator.of(context)
            .push(MaterialPageRoute<void>(builder: (_) => page));

    final card = switch (note) {
      CheckInReady() => _Note(
        icon: Icons.insights,
        title: 'Weekly Check-In Ready',
        body: 'See what you really burn, and if your target should change.',
        actions: [
          FilledButton.tonal(
            style: _inRow,
            onPressed: () => open(const CheckInScreen()),
            child: const Text('Check In'),
          ),
        ],
      ),
      CheckInWaiting(:final checkIn) => _Note(
        icon: Icons.insights,
        title: 'Weekly Check-In',
        body:
            'Needs ${checkInNeeds(checkIn)}. A full day has breakfast, lunch '
            'and dinner logged or skipped.',
        actions: [
          TextButton(
            style: TextButton.styleFrom(
              padding: EdgeInsets.zero,
              minimumSize: const Size(48, 48),
            ),
            onPressed: () => db.recordCheckIn(
              checkIn,
              goalId: ref.read(targetsInForceProvider(null))!.goal.id,
              today: today,
              outcome: CheckInOutcome.skipped,
            ),
            child: const Text('Skip This Week'),
          ),
        ],
      ),
      TargetsUpdated(:final adjustment) => _Note(
        icon: Icons.insights,
        title: 'Target Updated',
        body: adjustment.kcalTarget == adjustment.oldKcal
            ? 'Protein ${grams(adjustment.proteinG)} a day, was '
                  '${grams(adjustment.oldProteinG)}. Calories stay at '
                  '${kcal(adjustment.kcalTarget)}.'
            : '${kcal(adjustment.kcalTarget)} a day, was '
                  '${kcal(adjustment.oldKcal)}. Protein '
                  '${grams(adjustment.proteinG)}.',
        onClose: () => db.writeMeta(seenUpdateKey, adjustment.id),
        actions: [
          OutlinedButton(
            onPressed: () => open(CheckInScreen.past(adjustment.id)),
            child: const Text('See Why'),
          ),
          TextButton(
            onPressed: () => db.undoCheckIn(adjustment.id),
            child: const Text('Undo'),
          ),
        ],
      ),
      SuggestPause(:final since) => _Note(
        icon: Icons.pause_circle_outline,
        title: 'Taking a Break?',
        body:
            'Nothing logged since ${shortDate(since)}. Pause adaptive targets '
            'and those days won\'t count.',
        actions: [
          OutlinedButton(
            onPressed: () => pauseAdaptiveTargets(context, db, from: since),
            child: const Text('Pause'),
          ),
          TextButton(
            onPressed: () => db.writeMeta(seenPauseNudgeKey, since),
            child: const Text('Not Now'),
          ),
        ],
      ),
      StillPaused(:final pause) => _Note(
        icon: Icons.pause_circle_outline,
        title: 'Adaptive Targets Paused',
        body: 'Since ${shortDate(pause.startDate)}. Back to normal?',
        actions: [
          OutlinedButton(
            onPressed: () => db.resumeAdaptive(isoDay(clock.now())),
            child: const Text('Resume'),
          ),
        ],
      ),
    };
    return Padding(padding: const EdgeInsets.only(bottom: 12), child: card);
  }
}

/// The theme's filled buttons are full width; this one sits in a row.
final _inRow = FilledButton.styleFrom(minimumSize: const Size(64, 48));

class _Note extends StatelessWidget {
  const _Note({
    required this.icon,
    required this.title,
    required this.body,
    required this.actions,
    this.onClose,
  });
  final IconData icon;
  final String title;
  final String body;
  final List<Widget> actions;
  final VoidCallback? onClose;

  @override
  Widget build(BuildContext context) => SectionCard(
    gap: 8,
    children: [
      CardTitle(
        icon,
        title,
        trailing: onClose == null
            ? null
            : IconButton(
                tooltip: 'Close',
                icon: const Icon(Icons.close),
                onPressed: onClose,
              ),
      ),
      Text(body, style: Theme.of(context).textTheme.bodyMedium),
      Wrap(
        spacing: 8,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: actions,
      ),
    ],
  );
}
