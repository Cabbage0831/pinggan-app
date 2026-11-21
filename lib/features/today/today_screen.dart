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
    final day = isoDay(DateTime.now());
    final entries =
        ref.watch(entriesForDayProvider(day)).value ?? const <MealEntry>[];
    final now = DateTime.now();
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
    final pricesUpdated = ref.watch(pricesUpdatedProvider).value;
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
                        CircularProgressIndicator(
                          value: (eaten.kcal / goal.kcalTarget)
                              .clamp(0, 1)
                              .toDouble(),
                          strokeWidth: 12,
                          strokeCap: StrokeCap.round,
                          color: left < 0 ? AppColors.fat : AppColors.primary,
                          backgroundColor: AppColors.primarySoft,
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
                color: AppColors.primary,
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
            state: profile?.state,
            pricesUpdated: pricesUpdated,
          ),
          const SizedBox(height: 18),
          Text('Meals', style: text.titleMedium),
          const SizedBox(height: 8),
          Container(
            decoration: BoxDecoration(
              color: AppColors.surface,
              border: Border.all(color: AppColors.border),
              borderRadius: BorderRadius.circular(AppRadii.card),
            ),
            child: Column(
              children: [
                for (final (i, slot) in slots.indexed) ...[
                  if (i > 0) const Divider(),
                  _MealRow(
                    slot: slot,
                    entries: entries.where((e) => e.slot == slot).toList(),
                    payment: todayPayments
                        .where((p) => p.slot == slot)
                        .firstOrNull,
                    onOpen: () => open(MealDetailScreen(day: day, slot: slot)),
                    onAdd: () => open(LogFoodScreen(slot: slot, pushed: true)),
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
            OutlinedButton(
              onPressed: onAdd,
              style: OutlinedButton.styleFrom(minimumSize: const Size(44, 44)),
              child: const Text('Add food'),
            ),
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
    required this.state,
    required this.pricesUpdated,
  });
  final Spend today;
  final Spend week;
  final double? budgetRm;
  final String? state;
  final String? pricesUpdated;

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
        Row(
          children: [
            figure('Food spend today', rm(today.rm)),
            figure('Per 10 g protein', per10 == null ? '–' : rm(per10)),
          ],
        ),
        Row(
          children: [
            Expanded(child: Text('This week', style: text.labelMedium)),
            Text(
              budget != null && budget > 0
                  ? '${rm(week.rm)} of ${rm(budget)}'
                  : rm(week.rm),
              style: text.bodySmall,
            ),
          ],
        ),
        if (budget != null && budget > 0)
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: (week.rm / budget).clamp(0, 1).toDouble(),
              minHeight: 8,
              // Warned at 80% and 100% (FR-COST-12).
              color: week.rm >= budget
                  ? AppColors.danger
                  : week.rm >= budget * 0.8
                  ? AppColors.fat
                  : AppColors.primary,
              backgroundColor: AppColors.barTrack,
            ),
          ),
        if (today.unpriced > 0)
          Text(
            '${today.unpriced} item${today.unpriced == 1 ? '' : 's'} today '
            'without a price ${today.unpriced == 1 ? 'isn\'t' : 'aren\'t'} counted.',
            style: text.bodySmall?.copyWith(color: AppColors.fat),
          ),
        Text(
          pricesUpdated == null
              ? 'PriceCatcher prices download when you\'re online.'
              : 'Prices: DOSM PriceCatcher${state == null ? '' : ', $state'} '
                    '· updated ${shortDate(pricesUpdated!)}',
          style: text.labelSmall,
        ),
      ],
    );
  }
}
