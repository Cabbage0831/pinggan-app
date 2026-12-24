import 'dart:async';

import 'package:animations/animations.dart';
import 'package:clock/clock.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/haptics.dart';
import '../../app/providers.dart';
import '../../data/adaptive_queries.dart';
import '../../data/database.dart';
import '../../data/getting_started_queries.dart';
import '../../data/plan_queries.dart';
import '../../data/price_queries.dart';
import '../../data/queries.dart';
import '../../domain/adaptive.dart';
import '../../domain/food_name.dart';
import '../../domain/getting_started.dart';
import '../../domain/nutrition.dart';
import '../../domain/meal_planner.dart';
import '../../domain/pricing.dart';
import '../../domain/splits.dart';
import '../../theme/app_theme.dart';
import '../adaptive/adaptive_note_card.dart';
import '../adaptive/check_in_screen.dart';
import '../common/load_state.dart';
import '../common/widgets.dart';
import '../log_food/log_food_screen.dart';
import '../meals/meal_detail_screen.dart';
import '../meals/meal_scan_flow.dart';
import '../plan/plan_setup_screen.dart';
import '../shell/home_shell.dart';
import 'day_receipt.dart';
import 'getting_started_card.dart';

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
    final goalState = ref.watch(activeGoalProvider);
    final goal = goalState.value;
    final offset = ref.watch(_dayOffsetProvider);
    final today = clock.now();
    // The day shown: today, or an earlier one picked with the arrows.
    final now = DateTime(today.year, today.month, today.day + offset);
    final day = isoDay(now);
    final entries =
        ref.watch(entriesForDayProvider(day)).value ?? const <MealEntry>[];
    final monday = mondayOf(now);
    final week = (
      isoDay(monday),
      isoDay(DateTime(monday.year, monday.month, monday.day + 6)), // Sunday
    );
    final weekEntries =
        ref.watch(entriesBetweenProvider(week)).value ?? const <MealEntry>[];
    final weekPayments =
        ref.watch(paymentsBetweenProvider(week)).value ?? const <MealPayment>[];
    final todayPayments = weekPayments.where((p) => p.date == day).toList();
    final profile = ref.watch(profileProvider).value;
    final targets = ref.watch(dayTargetsOnProvider(day));
    final adjustment = ref.watch(targetsInForceProvider(day))?.adjustment;
    final adaptive =
        (ref.watch(adaptiveModeProvider).value ?? AdaptiveMode.off) !=
        AdaptiveMode.off;
    final mark =
        (ref.watch(dayMarksProvider((day, day))).value ?? const []).firstOrNull;
    // Applies a due check-in in Automatic mode.
    ref.watch(autoCheckInProvider(isoDay(today)));
    final showPlan = ref.watch(_showPlanProvider);
    final startedSteps = ref.watch(gettingStartedDoneProvider);
    final started = ref.watch(gettingStartedProvider);
    // Turns the card off for good once it's finished: training days added
    // later, or an update with the scanner, would add a step and bring it
    // back.
    ref.listen(gettingStartedProvider, (_, now) {
      if (now?.finished ?? false) {
        unawaited(ref.read(databaseProvider).saveGettingStartedOn(false));
      }
    });
    // Waits for the Getting Started card too, so it doesn't push the page
    // down a moment after it opens. If that fails, Today opens without it.
    if (goal == null ||
        targets == null ||
        !(startedSteps.hasValue || startedSteps.hasError)) {
      return LoadingOrFailed(
        'Your goal',
        states: [
          goalState,
          ref.watch(goalsProvider),
          ref.watch(checkInsProvider),
        ],
      );
    }

    final eaten = totalOf(entries);
    final slots = [
      for (final s in MealSlot.values)
        if (_mainSlots.contains(s) || entries.any((e) => e.slot == s)) s,
    ];

    void open(Widget page) =>
        Navigator.of(context)
            .push(MaterialPageRoute<void>(builder: (_) => page));

    Future<void> snap() async {
      final added = await snapMeal(
        context,
        ref,
        day: day,
        slot: slotForTime(clock.now()),
      );
      if (added == null || !context.mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Added $added')));
    }

    void openStep(GettingStartedStep step) {
      final tabs = ref.read(homeTabProvider.notifier);
      switch (step) {
        case GettingStartedStep.logFood:
          tabs.show(HomeShell.logFoodTab);
        case GettingStartedStep.snapMeal:
          unawaited(snap());
        case GettingStartedStep.finishWorkout:
          tabs.show(HomeShell.workoutTab);
        case GettingStartedStep.weighInAgain:
          tabs.show(HomeShell.progressTab);
      }
    }

    Future<void> hideGettingStarted() async {
      final db = ref.read(databaseProvider);
      final messenger = ScaffoldMessenger.of(context);
      await db.saveGettingStartedOn(false);
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: const Text('Getting Started hidden'),
            action: SnackBarAction(
              label: 'Undo',
              onPressed: () => db.saveGettingStartedOn(true),
            ),
          ),
        );
    }

    return TabPage(
      shown: ref.watch(homeTabProvider) == HomeTab.today,
      header: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 2,
        children: [
          Row(
            children: [
              // "Today" (or "Yesterday", or the weekday further back) is the
              // title at one fixed size, with the date under it (as on
              // Workout and Progress), so the title always fits beside the
              // arrows.
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      switch (offset) {
                        0 => 'Today',
                        -1 => 'Yesterday',
                        _ => DateFormat('EEEE').format(now),
                      },
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: text.headlineLarge,
                    ),
                    Text(
                      offset >= -1
                          ? DateFormat('EEEE, d MMMM').format(now)
                          : DateFormat('d MMMM').format(now),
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
        // Eases shut when it's hidden, or on an earlier day.
        AnimatedSize(
          duration: AppMotion.of(context, AppMotion.base),
          curve: AppMotion.standard,
          alignment: Alignment.topCenter,
          child: started == null || started.finished || offset != 0
              ? const SizedBox(width: double.infinity)
              : Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: GettingStartedCard(
                    progress: started,
                    onOpen: openStep,
                    onHide: hideGettingStarted,
                  ),
                ),
        ),
        if (offset == 0) AdaptiveNoteCard(today: day),
        DayReceipt(
          eaten: eaten,
          targets: targets,
          today: spendOf(entries, todayPayments),
          week: spendOf(weekEntries, weekPayments),
          budgetRm: profile?.weeklyBudgetRm,
          isToday: offset == 0,
          weekOf: monday == mondayOf(today) ? null : isoDay(monday),
          adjustedOn: adjustment?.date,
          onAdjusted: adjustment == null
              ? null
              : () => open(CheckInScreen.past(adjustment.id)),
          onAddPrices: switch (firstUnpricedSlot(
            slots,
            entries,
            todayPayments,
          )) {
            final slot? => () => open(MealDetailScreen(day: day, slot: slot)),
            null => null,
          },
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
        _SwitchedCard(
          showPlan: showPlan,
          child: showPlan
              ? _PlanCard(day: day, weekday: now.weekday, entries: entries)
              : Container(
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
                                  onPressed: snap,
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
                          entries: entries
                              .where((e) => e.slot == slot)
                              .toList(),
                          payment: todayPayments
                              .where((p) => p.slot == slot)
                              .firstOrNull,
                          skipped: isSkipped(mark, slot),
                          onSkip: adaptive && mainMeals.contains(slot)
                              ? (v) => ref
                                    .read(databaseProvider)
                                    .setMealSkipped(day, slot, v)
                              : null,
                          onOpen: () =>
                              open(MealDetailScreen(day: day, slot: slot)),
                          onAdd: () => open(
                            LogFoodScreen(slot: slot, day: day, pushed: true),
                          ),
                        ),
                      ],
                      // For a day that looks complete but isn't.
                      if (adaptive &&
                          ((mark?.partlyLogged ?? false) ||
                              mealsAllDone(entries, mark))) ...[
                        const Divider(),
                        SwitchRow(
                          title: 'Didn\'t Log Everything',
                          subtitle: 'Leaves this day out of your check-in.',
                          padding: const EdgeInsets.fromLTRB(16, 6, 12, 6),
                          value: mark?.partlyLogged ?? false,
                          onChanged: (v) => ref
                              .read(databaseProvider)
                              .setPartlyLogged(day, v),
                        ),
                      ],
                    ],
                  ),
                ),
        ),
      ],
    );
  }
}

/// The card under the Logged / Plan switch: the new one fades through the
/// old (Material's pattern for swapping content in place) while the space
/// eases to its height, instead of both snapping. Instant when motion is
/// reduced.
class _SwitchedCard extends StatelessWidget {
  const _SwitchedCard({required this.showPlan, required this.child});
  final bool showPlan;
  final Widget child;

  @override
  Widget build(BuildContext context) => AnimatedSize(
    duration: AppMotion.of(context, AppMotion.base),
    curve: AppMotion.standard,
    alignment: Alignment.topCenter,
    child: PageTransitionSwitcher(
      duration: AppMotion.of(context, AppMotion.base),
      // Each card as tall as itself, top-aligned, so the shorter one
      // doesn't stretch while they cross.
      layoutBuilder: (children) =>
          Stack(alignment: Alignment.topCenter, children: children),
      transitionBuilder: (child, animation, secondaryAnimation) =>
          FadeThroughTransition(
            animation: animation,
            secondaryAnimation: secondaryAnimation,
            fillColor: Colors.transparent,
            child: child,
          ),
      child: KeyedSubtree(key: ValueKey(showPlan), child: child),
    ),
  );
}

class _MealRow extends StatelessWidget {
  const _MealRow({
    required this.slot,
    required this.entries,
    required this.payment,
    required this.skipped,
    required this.onSkip,
    required this.onOpen,
    required this.onAdd,
  });
  final MealSlot slot;
  final List<MealEntry> entries;
  final MealPayment? payment;

  /// Marked as skipped on purpose, so the day still counts as complete.
  final bool skipped;

  /// Marks it skipped or not; null when that isn't asked.
  final ValueChanged<bool>? onSkip;
  final VoidCallback onOpen;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    if (entries.isEmpty) {
      final name = Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(slotName(slot), style: text.titleSmall),
          Text(
            skipped && onSkip != null ? 'Skipped' : 'Not logged yet',
            style: text.bodySmall,
          ),
        ],
      );
      final buttons = [
        if (onSkip case final onSkip?)
          TextButton(
            onPressed: () => onSkip(!skipped),
            child: Text(
              skipped ? 'Undo' : 'Skip',
              semanticsLabel:
                  '${skipped ? 'Undo skipping' : 'Skip'} '
                  '${slotName(slot)}',
            ),
          ),
        OutlinedButton(onPressed: onAdd, child: const Text('Add Food')),
      ];
      // Large text leaves no room for the name beside two buttons.
      final stacked = MediaQuery.textScalerOf(context).scale(1) >= 1.3;
      return Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
        child: stacked
            ? Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  name,
                  const SizedBox(height: 4),
                  Wrap(spacing: 8, children: buttons.reversed.toList()),
                ],
              )
            : Row(
                children: [
                  Expanded(child: name),
                  ...buttons,
                ],
              ),
      );
    }
    final names = entries.map((e) => shortFoodName(e.name)).toSet();
    final summary =
        names.take(3).join(', ') +
        (names.length > 3 ? ' +${names.length - 3}' : '') +
        (payment != null ? ' · price paid' : '');
    final spend = spendOf(entries, [?payment]);
    final priced = payment != null || spend.unpriced < entries.length;
    // A snapped meal shows its photo, while the phone still keeps it.
    final photo = entries.map((e) => e.photo).nonNulls.firstOrNull;
    return InkWell(
      onTap: onOpen,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(
          children: [
            if (photo != null) MealPhotoThumb(photo, size: 40),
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
    // Loads the Haptics setting before the first buzz.
    ref.watch(hapticsProvider);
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
          LoadingOrFailed(
            'Your meal plan',
            states: watchWeekPlanLoad(ref, followed.id),
          )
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
                if (n > 0) {
                  unawaited(ref.read(hapticsProvider).play(Buzz.foodLogged));
                }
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
                    : '${items.map((i) => '${shortFoodName(i.name)} '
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
