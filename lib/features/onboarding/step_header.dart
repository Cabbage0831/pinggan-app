import 'package:material_ui/material_ui.dart';

import '../../theme/app_theme.dart';

/// "Step 1 of 2", the progress segments, the title and an optional subtitle.
class StepHeader extends StatelessWidget {
  const StepHeader({
    super.key,
    required this.step,
    required this.title,
    this.subtitle,
    this.steps = 2,
  });
  final int step;
  final int steps;
  final String title;
  final String? subtitle;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 8,
      children: [
        Text(
          'Step $step of $steps',
          style: text.labelMedium?.copyWith(color: context.colors.brand),
        ),
        Row(
          spacing: 6,
          children: [
            for (var i = 1; i <= steps; i++)
              Expanded(
                child: Container(
                  height: 4,
                  decoration: BoxDecoration(
                    color: i <= step
                        ? context.colors.brand
                        : context.colors.inputBorder,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 2),
        Text(title, style: text.headlineMedium),
        if (subtitle != null)
          Text(
            subtitle!,
            style: text.bodyMedium?.copyWith(color: context.colors.textMuted),
          ),
      ],
    );
  }
}
