import 'package:clock/clock.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/providers.dart';
import '../../data/database.dart';
import '../../data/plan_queries.dart';
import '../../data/price_queries.dart';
import '../../data/queries.dart';
import '../../domain/nutrition.dart';
import '../../domain/meal_planner.dart';
import '../../domain/pricing.dart';
import '../../domain/targets.dart';
import '../../theme/app_theme.dart';
import '../common/widgets.dart';
import '../log_food/log_food_screen.dart';
import '../meals/meal_detail_screen.dart';
import '../meals/meal_scan_flow.dart';
import '../plan/plan_setup_screen.dart';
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

/// Today's switch (item 14, C4): what was logged, or what the followed
/// meal plan says for the day.
class _ShowPlan extends Notifier<bool> {
  @override
  bool build() => false;

  void set(bool v) => state = v;
}

final _showPlanProvider = NotifierProvider<_ShowPlan, bool>(_ShowPlan.new);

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
    final today = clock.now();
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
    final targets = ref.watch(dayTargetsProvider(now.weekday));
    final showPlan = ref.watch(_showPlanProvider);
    if (goal == null || targets == null) {
      return const Center(child: CircularProgressIndicator());
    }

    final eaten = totalOf(entries);
    final left = targets.kcal - eaten.kcal.round();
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
          // Wraps under the goal when large text leaves too little room
          // (with Back to Today when looking at another day).
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 8,
            runSpacing: 6,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 6,
                ),
                // White, to stand out on the tinted band.
                decoration: BoxDecoration(
                  color: context.colors.surface,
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
                Semantics(
                  label: left < 0
                      ? '${groupDigits(-left)} calories over your '
                            '${groupDigits(targets.kcal)} target'
                      : '${groupDigits(left)} calories left of '
                            '${groupDigits(targets.kcal)}',
                  excludeSemantics: true,
                  child: SizedBox.square(
                    dimension: 120,
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        FillRing(
                          value: eaten.kcal / targets.kcal,
                          color: left < 0
                              ? context.colors.warning
                              : context.colors.kcal,
                          striped: left < 0,
                        ),
                        Center(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                left < 0
                                    ? '+${groupDigits(-left)}'
                                    : groupDigits(left),
                                style: text.headlineSmall,
                              ),
                              Text(
                                left < 0 ? 'kcal Over' : 'kcal left',
                                style: left < 0
                                    ? text.bodySmall?.copyWith(
                                        color: context.colors.text,
                                        fontWeight: FontWeight.w700,
                                      )
                                    : text.bodySmall,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 20),
                Expanded(
                  child: Column(
                    spacing: 10,
                    children: [
                      _Row('Eaten', kcal(eaten.kcal)),
                      _Row(switch (targets.kind) {
                        DayKind.training => 'Target · Training',
                        DayKind.rest => 'Target · Lighter',
                        DayKind.flat => 'Target',
                      }, kcal(targets.kcal)),
                    ],
                  ),
                ),
              ],
            ),
            MacroBar(
              label: 'Protein',
              eaten: eaten.proteinG.round(),
              target: targets.proteinG,
              color: context.colors.protein,
            ),
            MacroBar(
              label: 'Carbs',
              eaten: eaten.carbG.round(),
              target: targets.carbG,
              color: context.colors.carbs,
            ),
            MacroBar(
              label: 'Fat',
              eaten: eaten.fatG.round(),
              target: targets.fatG,
              color: context.colors.fat,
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
        // Switches only the card below (logged meals or the plan's), so it
        // sits right above it.
        Align(
          alignment: Alignment.centerRight,
          child: SegmentedButton<bool>(
            showSelectedIcon: false,
            style: const ButtonStyle(visualDensity: VisualDensity.compact),
            segments: const [
              ButtonSegment(value: false, label: Text('Logged')),
              ButtonSegment(value: true, label: Text('Plan')),
            ],
            selected: {showPlan},
            onSelectionChanged: (v) =>
                ref.read(_showPlanProvider.notifier).set(v.single),
          ),
        ),
        const SizedBox(height: 12),
        if (showPlan)
          _PlanCard(day: day, weekday: now.weekday, entries: entries)
        else
          Container(
            decoration: BoxDecoration(
              color: context.colors.surface,
              border: Border.all(color: context.colors.border),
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
                                slot: slotForTime(clock.now()),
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
            style: text.bodyMedium?.copyWith(color: context.colors.textMuted),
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
                ? context.colors.danger
                : week.rm >= budget * 0.8
                ? context.colors.warning
                : Theme.of(context).colorScheme.primary,
          ),
        if (today.unpriced > 0)
          Text(
            '${today.unpriced} item${today.unpriced == 1 ? '' : 's'} today '
            'without a price ${today.unpriced == 1 ? 'isn\'t' : 'aren\'t'} counted.',
            style: text.bodySmall?.copyWith(color: context.colors.warning),
          ),
      ],
    );
  }
}

/// Today's Plan view (C4): the followed plan's meals for the day, each
/// ready to log in one tap.
class _PlanCard extends ConsumerWidget {
  const _PlanCard({
    required this.day,
    required this.weekday,
    required this.entries,
  });
  final String day;
  final int weekday;
  final List<MealEntry> entries;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = Theme.of(context).textTheme;
    final followed = ref.watch(followedPlanProvider).value;
    if (followed == null) {
      return SectionCard(
        gap: 8,
        children: [
          const CardTitle(Icons.event_note_outlined, 'Meal Plan'),
          Text(
            'You\'re not following a meal plan. Make one from your '
            'shop\'s prices and follow it to see its meals here.',
            style: text.bodySmall,
          ),
          OutlinedButton(
            onPressed: () => openMealPlans(context, ref),
            child: const Text('Plan My Week'),
          ),
        ],
      );
    }
    final plan = ref.watch(weekPlanProvider(followed.id)).value;
    final planned = plan?.days[weekday - 1];
    return SectionCard(
      gap: 10,
      children: [
        CardTitle(
          Icons.event_note_outlined,
          followed.name,
          trailing: TextButton(
            onPressed: () => openMealPlans(context, ref),
            child: const Text('Open'),
          ),
        ),
        if (planned == null)
          const Center(child: CircularProgressIndicator())
        else if (planned.meals.isEmpty)
          Text('Nothing planned for today.', style: text.bodySmall)
        else
          for (final MapEntry(key: slot, value: items)
              in planned.meals.entries) ...[
            _PlannedMeal(
              slot: slot,
              items: items,
              logged: entries.any((e) => e.slot == slot),
              onLog: () async {
                final db = ref.read(databaseProvider);
                final n = await db.logPlannedMeal(
                  day,
                  slot,
                  items,
                  await db.loadPriceBook(),
                );
                if (!context.mounted) return;
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      'Logged $n food${n == 1 ? '' : 's'} to '
                      '${slotName(slot)}',
                    ),
                  ),
                );
              },
              onLogOut: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) =>
                      LogFoodScreen(slot: slot, day: day, pushed: true),
                ),
              ),
            ),
          ],
      ],
    );
  }
}

class _PlannedMeal extends StatelessWidget {
  const _PlannedMeal({
    required this.slot,
    required this.items,
    required this.logged,
    required this.onLog,
    required this.onLogOut,
  });
  final MealSlot slot;
  final List<PlanItem> items;
  final bool logged;
  final VoidCallback onLog;
  final VoidCallback onLogOut;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final out = items.where((i) => i.isEatingOut).firstOrNull;
    final total = items.fold(Macros.zero, (a, i) => a + i.macros);
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '${slotName(slot)}${logged ? ' · logged' : ''}',
                style: text.titleSmall,
              ),
              Text(
                out != null
                    ? 'Eating out · ~${kcal(out.macros.kcal)} · '
                          '${rm(out.eatingOutRm)}'
                    : items.isEmpty
                    ? 'Nothing planned'
                    : '${items.map((i) => '${i.name.split(',').first} '
                              '${i.amount}').join(', ')} · '
                          '${kcal(total.kcal)}',
                style: text.bodySmall,
              ),
            ],
          ),
        ),
        const SizedBox(width: 8),
        if (out != null)
          OutlinedButton(onPressed: onLogOut, child: const Text('Log Food'))
        else if (items.isNotEmpty)
          FilledButton.tonal(
            // The theme's filled buttons are full width; this one sits in
            // a row.
            style: FilledButton.styleFrom(minimumSize: const Size(44, 40)),
            onPressed: onLog,
            child: const Text('Log This'),
          ),
      ],
    );
  }
}
