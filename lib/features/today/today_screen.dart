import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/providers.dart';
import '../../data/database.dart';
import '../../data/queries.dart';
import '../../domain/nutrition.dart';
import '../../domain/pricing.dart';
import '../../theme/app_theme.dart';
import '../common/widgets.dart';
import '../log_food/log_food_screen.dart';
import '../meals/meal_detail_screen.dart';
import '../meals/meal_scan_flow.dart';
import '../shell/home_shell.dart';

/// The day Today shows: 0 = today, -1 = yesterday, …
class _DayOffset extends Notifier<int> {
  @override
  int build() => 0;

  void back() => state--;
  void forward() => state = state < 0 ? state + 1 : 0;
  void today() => state = 0;
}

final _dayOffsetProvider = NotifierProvider<_DayOffset, int>(_DayOffset.new);

/// Today (FR-DASH-1): calories and macros against target, food spend
/// (FR-COST-10, 12) and the meals. The workout card arrives with build
/// item 6.
class TodayScreen extends ConsumerWidget {
  const TodayScreen({super.key});

  /// Always listed, even when empty; pre/post-workout only once used.
  static const _mainSlots = [
    MealSlot.breakfast,
    MealSlot.lunch,
    MealSlot.dinner,
    MealSlot.snack,
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = Theme.of(context).textTheme;
    final goal = ref.watch(activeGoalProvider).value;
    final offset = ref.watch(_dayOffsetProvider);
    final today = DateTime.now();
    // The day shown: today, or an earlier one picked with the arrows.
    final now = DateTime(today.year, today.month, today.day + offset);
    final day = isoDay(now);
    final entries =
        ref.watch(entriesForDayProvider(day)).value ?? const <MealEntry>[];
    final week = (
      isoDay(now.subtract(Duration(days: now.weekday - 1))), // Monday
      isoDay(now.add(Duration(days: DateTime.sunday - now.weekday))),
    );
    final weekEntries =
        ref.watch(entriesBetweenProvider(week)).value ?? const <MealEntry>[];
    final weekPayments =
        ref.watch(paymentsBetweenProvider(week)).value ?? const <MealPayment>[];
    final todayPayments = weekPayments.where((p) => p.date == day).toList();
    final profile = ref.watch(profileProvider).value;
    if (goal == null) return const Center(child: CircularProgressIndicator());

    final eaten = totalOf(entries);
    final left = goal.kcalTarget - eaten.kcal.round();
    final slots = [
      for (final s in MealSlot.values)
        if (_mainSlots.contains(s) || entries.any((e) => e.slot == s)) s,
    ];

    void open(Widget page) =>
        Navigator.of(context)
            .push(MaterialPageRoute<void>(builder: (_) => page));

    return TabPage(
      shown: ref.watch(homeTabProvider) == HomeTab.today,
      header: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 2,
        children: [
          Row(
            children: [
              // The date is the title at one fixed size, with the weekday
              // under it (as on Workout and Progress): "30 September" fits
              // beside the arrows where "Wednesday, 30 September" didn't.
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      DateFormat('d MMMM').format(now),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: text.headlineLarge,
                    ),
                    Text(
                      DateFormat('EEEE').format(now),
                      style: text.titleMedium,
                    ),
                  ],
                ),
              ),
              // Earlier days, to see, edit or delete what was logged.
              IconButton(
                tooltip: 'Previous day',
                iconSize: 30,
                icon: const Icon(Icons.chevron_left),
                onPressed: ref.read(_dayOffsetProvider.notifier).back,
              ),
              IconButton(
                tooltip: 'Next day',
                iconSize: 30,
                icon: const Icon(Icons.chevron_right),
                onPressed: offset == 0
                    ? null
                    : ref.read(_dayOffsetProvider.notifier).forward,
              ),
            ],
          ),
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 6,
                ),
                // White, to stand out on the tinted band.
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  goalLabel(goal.type, goal.rateKgPerWeek),
                  style: text.labelMedium?.copyWith(
                    color: Theme.of(context).colorScheme.primary,
                    fontSize: 12,
                  ),
                ),
              ),
              const Spacer(),
              if (offset != 0)
                TextButton(
                  onPressed: ref.read(_dayOffsetProvider.notifier).today,
                  child: const Text('Back to Today'),
                ),
            ],
          ),
        ],
      ),
      children: [
        SectionCard(
          children: [
            const CardTitle(Icons.donut_large, 'Today\'s Macros'),
            Row(
              children: [
                SizedBox.square(
                  dimension: 120,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      AnimatedFill(
                        value: eaten.kcal / goal.kcalTarget,
                        builder: (_, v) => CircularProgressIndicator(
                          value: v,
                          strokeWidth: 12,
                          strokeCap: StrokeCap.round,
                          color: left < 0 ? AppColors.fat : AppColors.protein,
                          backgroundColor: AppColors.primarySoft,
                        ),
                      ),
                      Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              groupDigits(left.abs()),
                              style: text.headlineSmall,
                            ),
                            Text(
                              left < 0 ? 'kcal over' : 'kcal left',
                              style: text.bodySmall,
                            ),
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
                      _Row('Eaten', kcal(eaten.kcal)),
                      _Row('Target', kcal(goal.kcalTarget)),
                    ],
                  ),
                ),
              ],
            ),
            MacroBar(
              label: 'Protein',
              eaten: eaten.proteinG.round(),
              target: goal.proteinG,
              color: AppColors.protein,
            ),
            MacroBar(
              label: 'Carbs',
              eaten: eaten.carbG.round(),
              target: goal.carbG,
              color: AppColors.carbs,
            ),
            MacroBar(
              label: 'Fat',
              eaten: eaten.fatG.round(),
              target: goal.fatG,
              color: AppColors.fat,
            ),
          ],
        ),
        const SizedBox(height: 12),
        _SpendCard(
          today: spendOf(entries, todayPayments),
          week: spendOf(weekEntries, weekPayments),
          budgetRm: profile?.weeklyBudgetRm,
        ),
        const SizedBox(height: 12),
        Container(
          decoration: BoxDecoration(
            color: AppColors.surface,
            border: Border.all(color: AppColors.border),
            borderRadius: BorderRadius.circular(AppRadii.card),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // The card's title, inside it like every other card.
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
                child: CardTitle(
                  Icons.restaurant,
                  'Meals',
                  // Snap Meal: the meal is picked from the time of day and
                  // can be changed before saving.
                  trailing: ref.watch(mealScannerProvider).isAvailable
                      ? TextButton.icon(
                          onPressed: () async {
                            final added = await snapMeal(
                              context,
                              ref,
                              day: day,
                              slot: slotForTime(DateTime.now()),
                            );
                            if (added == null || !context.mounted) return;
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text('Added $added')),
                            );
                          },
                          icon: const Icon(Icons.photo_camera_outlined),
                          label: const Text('Snap Meal'),
                        )
                      : null,
                ),
              ),
              for (final (i, slot) in slots.indexed) ...[
                if (i > 0) const Divider(),
                _MealRow(
                  slot: slot,
                  entries: entries.where((e) => e.slot == slot).toList(),
                  payment: todayPayments
                      .where((p) => p.slot == slot)
                      .firstOrNull,
                  onOpen: () => open(MealDetailScreen(day: day, slot: slot)),
                  onAdd: () =>
                      open(LogFoodScreen(slot: slot, day: day, pushed: true)),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _MealRow extends StatelessWidget {
  const _MealRow({
    required this.slot,
    required this.entries,
    required this.payment,
    required this.onOpen,
    required this.onAdd,
  });
  final MealSlot slot;
  final List<MealEntry> entries;
  final MealPayment? payment;
  final VoidCallback onOpen;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    if (entries.isEmpty) {
      return Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(slotName(slot), style: text.titleSmall),
                  Text('Not logged yet', style: text.bodySmall),
                ],
              ),
            ),
            OutlinedButton(onPressed: onAdd, child: const Text('Add Food')),
          ],
        ),
      );
    }
    final names = entries.map((e) => e.name.split(',').first).toSet();
    final summary =
        names.take(3).join(', ') +
        (names.length > 3 ? ' +${names.length - 3}' : '') +
        (payment != null ? ' · price paid' : '');
    final spend = spendOf(entries, [?payment]);
    final priced = payment != null || spend.unpriced < entries.length;
    return InkWell(
      onTap: onOpen,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(slotName(slot), style: text.titleSmall),
                  Text(
                    summary,
                    style: text.bodySmall,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  kcal(totalOf(entries).kcal),
                  style: text.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
                ),
                if (priced) Text(rm(spend.rm), style: text.bodySmall),
              ],
            ),
          ],
        ),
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
    // The label gives way first, so large text settings never overflow.
    return Row(
      children: [
        Expanded(
          child: Text(
            label,
            overflow: TextOverflow.ellipsis,
            style: text.bodyMedium?.copyWith(color: AppColors.textMuted),
          ),
        ),
        const SizedBox(width: 8),
        Text(
          value,
          style: text.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
        ),
      ],
    );
  }
}

/// Food spend today and this week (FR-COST-10), against the weekly budget
/// when one is set (FR-COST-12).
class _SpendCard extends StatelessWidget {
  const _SpendCard({
    required this.today,
    required this.week,
    required this.budgetRm,
  });
  final Spend today;
  final Spend week;
  final double? budgetRm;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    Widget figure(String label, String value) => Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: text.bodySmall),
          Text(
            value,
            style: text.titleMedium?.copyWith(
              fontFamily: AppFonts.display,
              fontSize: 20,
            ),
          ),
        ],
      ),
    );
    final per10 = today.per10gProtein;
    final budget = budgetRm;
    return SectionCard(
      gap: 12,
      children: [
        const CardTitle(Icons.payments_outlined, 'Food Spend'),
        Row(
          children: [
            figure('Today', rm(today.rm)),
            figure('Per 10 g Protein', per10 == null ? '–' : rm(per10)),
          ],
        ),
        Row(
          children: [
            Expanded(child: Text('This Week', style: text.labelMedium)),
            Text(
              budget != null && budget > 0
                  ? '${rm(week.rm)} of ${rm(budget)}'
                  : rm(week.rm),
              style: text.bodySmall,
            ),
          ],
        ),
        if (budget != null && budget > 0)
          FillBar(
            value: week.rm / budget,
            // Warned at 80% and 100% (FR-COST-12).
            color: week.rm >= budget
                ? AppColors.danger
                : week.rm >= budget * 0.8
                ? AppColors.fat
                : Theme.of(context).colorScheme.primary,
          ),
        if (today.unpriced > 0)
          Text(
            '${today.unpriced} item${today.unpriced == 1 ? '' : 's'} today '
            'without a price ${today.unpriced == 1 ? 'isn\'t' : 'aren\'t'} counted.',
            style: text.bodySmall?.copyWith(color: AppColors.fat),
          ),
      ],
    );
  }
}
