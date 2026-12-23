import 'package:material_ui/material_ui.dart';

import '../../domain/getting_started.dart';
import '../../theme/app_theme.dart';
import '../common/widgets.dart';

/// A new user's first steps, each a shortcut to where it's done, ticked
/// off as they go. Gone once every step is done or it's hidden.
class GettingStartedCard extends StatelessWidget {
  const GettingStartedCard({
    super.key,
    required this.progress,
    required this.onOpen,
    required this.onHide,
  });
  final GettingStarted progress;
  final ValueChanged<GettingStartedStep> onOpen;
  final VoidCallback onHide;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return SectionCard(
      gap: 4,
      children: [
        CardTitle(
          Icons.flag_outlined,
          'Getting Started',
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                '${progress.done.length} of ${progress.steps.length} done',
                style: text.bodySmall,
              ),
              IconButton(
                tooltip: 'Hide Getting Started',
                icon: const Icon(Icons.close, size: AppIconSizes.list),
                onPressed: onHide,
              ),
            ],
          ),
        ),
        for (final step in progress.steps)
          _StepRow(
            step: step,
            done: progress.done.contains(step),
            onOpen: () => onOpen(step),
          ),
      ],
    );
  }
}

class _StepRow extends StatelessWidget {
  const _StepRow({
    required this.step,
    required this.done,
    required this.onOpen,
  });
  final GettingStartedStep step;
  final bool done;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final muted = context.colors.textMuted;
    final (title, hint) = switch (step) {
      GettingStartedStep.logFood => (
        'Log Your First Food',
        'Search the list, or scan a label',
      ),
      GettingStartedStep.snapMeal => (
        'Snap a Meal',
        'Calories and protein from a photo',
      ),
      GettingStartedStep.finishWorkout => (
        'Finish a Workout',
        'Pick a split, then log your sets',
      ),
      GettingStartedStep.weighInAgain => (
        'Weigh In Again',
        'On another day, to start your trend',
      ),
    };
    return MergeSemantics(
      // Its own Material, so the tap ripple shows over the card's colour.
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          borderRadius: BorderRadius.circular(8),
          onTap: done ? null : onOpen,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 48),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Row(
                spacing: 12,
                children: [
                  Icon(
                    done ? Icons.check_circle : Icons.radio_button_unchecked,
                    size: AppIconSizes.list,
                    color: done ? Theme.of(context).colorScheme.primary : muted,
                    semanticLabel: done ? 'Done' : 'To do',
                  ),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          style: text.titleSmall?.copyWith(
                            color: done ? muted : null,
                          ),
                        ),
                        if (!done) Text(hint, style: text.bodySmall),
                      ],
                    ),
                  ),
                  if (!done)
                    Icon(
                      Icons.chevron_right,
                      size: AppIconSizes.list,
                      color: muted,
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
