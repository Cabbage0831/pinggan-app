import 'package:material_ui/material_ui.dart';

/// What a card shows before there's anything to show: an icon in a soft
/// circle in the tab's colour, one sentence, and maybe one button that
/// fixes it ("Log Weight", "Start a Workout").
class EmptyState extends StatelessWidget {
  const EmptyState({
    super.key,
    required this.icon,
    required this.message,
    this.action,
    this.onAction,
  }) : assert(
         (action == null) == (onAction == null),
         'A button needs both a label and an action',
       );

  final IconData icon;
  final String message;

  /// The button's label, or null for no button.
  final String? action;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final label = action;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 12,
      children: [
        // Decoration: the sentence says it all.
        ExcludeSemantics(
          child: Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: scheme.primaryContainer,
              shape: BoxShape.circle,
            ),
            child: Icon(icon, size: 24, color: scheme.primary),
          ),
        ),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 8,
            children: [
              Padding(
                // Centres one line of text on the circle.
                padding: const EdgeInsets.only(top: 12),
                child: Text(
                  message,
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ),
              if (label != null)
                OutlinedButton(
                  onPressed: onAction,
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size(0, 48),
                  ),
                  child: Text(label),
                ),
            ],
          ),
        ),
      ],
    );
  }
}
