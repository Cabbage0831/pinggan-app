import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/providers.dart';
import '../../theme/app_theme.dart';
import '../common/widgets.dart';

/// Today (FR-DASH-1). For now it shows the targets from onboarding; eaten
/// amounts, spend and the workout card arrive with build items 3–6.
class TodayScreen extends ConsumerWidget {
  const TodayScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final goal = ref.watch(activeGoalProvider).value;
    final text = Theme.of(context).textTheme;
    if (goal == null) return const Center(child: CircularProgressIndicator());

    const eaten = 0;
    final left = goal.kcalTarget - eaten;

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 24, 16, 24),
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      DateFormat('EEEE, d MMMM').format(DateTime.now()),
                      style: text.bodySmall,
                    ),
                    const SizedBox(height: 2),
                    Text('Today', style: text.headlineLarge),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: AppColors.primarySoft,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  goalLabel(goal.type, goal.rateKgPerWeek),
                  style: text.labelMedium?.copyWith(
                    color: AppColors.primary,
                    fontSize: 12,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          SectionCard(
            children: [
              Row(
                children: [
                  SizedBox.square(
                    dimension: 120,
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        const CircularProgressIndicator(
                          value: 0,
                          strokeWidth: 12,
                          backgroundColor: AppColors.primarySoft,
                        ),
                        Center(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                groupDigits(left),
                                style: text.headlineSmall,
                              ),
                              Text('kcal left', style: text.bodySmall),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 20),
                  Expanded(
                    child: Column(
                      spacing: 10,
                      children: [
                        _Row('Eaten', '${groupDigits(eaten)} kcal'),
                        _Row('Target', '${groupDigits(goal.kcalTarget)} kcal'),
                      ],
                    ),
                  ),
                ],
              ),
              MacroBar(
                label: 'Protein',
                eaten: 0,
                target: goal.proteinG,
                color: AppColors.primary,
              ),
              MacroBar(
                label: 'Carbs',
                eaten: 0,
                target: goal.carbG,
                color: AppColors.carbs,
              ),
              MacroBar(
                label: 'Fat',
                eaten: 0,
                target: goal.fatG,
                color: AppColors.fat,
              ),
            ],
          ),
          const SizedBox(height: 14),
          SectionCard(
            gap: 4,
            children: [
              Text('Your targets are set', style: text.titleSmall),
              Text(
                'Logging food comes in the next build, then spend and workouts.',
                style: text.bodySmall,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Row extends StatelessWidget {
  const _Row(this.label, this.value);
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: text.bodyMedium?.copyWith(color: AppColors.textMuted),
        ),
        Text(
          value,
          style: text.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
        ),
      ],
    );
  }
}
