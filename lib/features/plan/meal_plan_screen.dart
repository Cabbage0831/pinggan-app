import 'dart:async';

import 'package:clock/clock.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/haptics.dart';
import '../../app/providers.dart';
import '../../data/database.dart' hide ReceiptLine;
import '../../data/plan_queries.dart';
import '../../data/settings_queries.dart';
import '../../domain/food_name.dart';
import '../../domain/food_value.dart';
import '../../domain/meal_planner.dart';
import '../../domain/places.dart';
import '../../domain/pricing.dart';
import '../../domain/shopping.dart';
import '../../domain/splits.dart';
import '../../domain/targets.dart';
import '../../theme/app_theme.dart';
import '../common/load_state.dart';
import '../common/empty_state.dart';
import '../common/receipt.dart';
import '../common/widgets.dart';
import '../settings/settings_dialogs.dart';
import 'plan_setup_screen.dart';

/// Saved meal plans (B9): the one followed first, then newest first.
class MealPlansScreen extends ConsumerWidget {
  const MealPlansScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = Theme.of(context).textTheme;
    final plans = ref.watch(plansProvider).value ?? const <MealPlan>[];
    final sorted = [...plans]
      ..sort((a, b) => (b.followed ? 1 : 0) - (a.followed ? 1 : 0));
    return Scaffold(
      appBar: AppBar(title: const Text('Meal Plans')),
      bottomNavigationBar: BottomAction(
        label: 'Plan My Week',
        onPressed: () => Navigator.of(context).push(
          MaterialPageRoute<void>(builder: (_) => const PlanSetupScreen()),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: [
          Text(
            'Follow one plan at a time: Today shows its meals, ready to '
            'log. A plan works for any week, with the latest prices.',
            style: text.bodySmall,
          ),
          const SizedBox(height: 12),
          if (sorted.isEmpty)
            Text('No plans yet.', style: text.bodyMedium)
          else
            Container(
              decoration: BoxDecoration(
                color: context.colors.surface,
                border: Border.all(color: context.colors.border),
                borderRadius: BorderRadius.circular(AppRadii.card),
              ),
              child: Column(
                children: [
                  for (final (i, p) in sorted.indexed) ...[
                    if (i > 0) const Divider(),
                    ListTile(
                      title: Text(p.name),
                      subtitle: Text(
                        'Made ${DateFormat('d MMM').format(p.createdAt)}',
                      ),
                      trailing: p.followed
                          ? Chip(
                              label: const Text('Following'),
                              visualDensity: VisualDensity.compact,
                              side: BorderSide.none,
                              backgroundColor: Theme.of(context)
                                  .colorScheme
                                  .primaryContainer,
                            )
                          : const Icon(Icons.chevron_right),
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => MealPlanScreen(planId: p.id),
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

/// One plan (title "Meal Plan"): the Week Receipt, each day's meals with
/// swaps, and the shopping list as a till roll. Either a fresh [draft]
/// not saved yet, or a saved plan by [planId].
class MealPlanScreen extends ConsumerStatefulWidget {
  const MealPlanScreen({super.key, this.planId, this.draft})
    : assert((planId == null) != (draft == null));

  final String? planId;
  final WeekPlan? draft;

  @override
  ConsumerState<MealPlanScreen> createState() => _MealPlanScreenState();
}

class _MealPlanScreenState extends ConsumerState<MealPlanScreen> {
  late WeekPlan? _draft = widget.draft;
  late String? _planId = widget.planId;
  int _weekday = clock.now().weekday;

  /// A draft's ticks, kept here until it's saved.
  Set<String> _draftTicks = const {};

  bool get _saved => _planId != null;

  /// Saved on this screen: the Week Receipt prints.
  bool _printed = false;

  /// The Week Receipt's print is still to play (until it lands).
  bool _printPending = false;

  Future<void> _update(WeekPlan plan) async {
    if (_saved) {
      await ref.read(databaseProvider).replacePlanItems(_planId!, plan);
    } else {
      setState(() => _draft = plan);
    }
  }

  /// Set while Save's name dialog and insert run, so a second tap can't
  /// save the plan twice.
  bool _saving = false;

  Future<void> _toggleTick(String id) async {
    if (_saved) {
      await ref.read(databaseProvider).togglePlanTick(_planId!, id);
    } else {
      setState(
        () => _draftTicks = _draftTicks.contains(id)
            ? _draftTicks.difference({id})
            : {..._draftTicks, id},
      );
    }
  }

  Future<void> _clearTicks() async {
    if (_saved) {
      await ref.read(databaseProvider).setPlanTicks(_planId!, const {});
    } else {
      setState(() => _draftTicks = const {});
    }
  }

  WeekPlan _withDay(WeekPlan plan, PlanDay day) =>
      WeekPlan([for (final d in plan.days) d.weekday == day.weekday ? day : d]);

  Future<void> _save(WeekPlan plan) async {
    if (_saving) return;
    _saving = true;
    try {
      final name = await _askName(
        context,
        'Save Plan',
        'Week of ${DateFormat('d MMM').format(_nextMonday())}',
      );
      if (name == null || !mounted) return;
      final db = ref.read(databaseProvider);
      final id = await db.savePlan(name, plan, follow: true);
      if (_draftTicks.isNotEmpty) await db.setPlanTicks(id, _draftTicks);
      if (!mounted) return;
      setState(() {
        // Prints the Week Receipt; the buzz comes when it lands.
        _printed = true;
        _printPending = true;
        _planId = id;
        _draft = null;
        _draftTicks = const {};
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Saved. Today now shows this plan.')),
      );
    } finally {
      _saving = false;
    }
  }

  Future<void> _setBudget(double? current) async {
    final v = await showDialog<double>(
      context: context,
      builder: (_) => BudgetDialog(current: current),
    );
    if (v == null) return;
    await ref.read(databaseProvider).saveBudget(v > 0 ? v : null);
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final plan = _saved ? ref.watch(weekPlanProvider(_planId!)).value : _draft;
    final saved = _saved
        ? (ref.watch(plansProvider).value ?? const <MealPlan>[])
              .where((p) => p.id == _planId)
              .firstOrNull
        : null;
    final budget = ref.watch(profileProvider).value?.weeklyBudgetRm;
    final foods = ref.watch(planFoodsProvider).value ?? const <PlanFood>[];
    final book = ref.watch(priceBookProvider);
    final leaveOut = ref.watch(planLeaveOutProvider).value ?? const {};
    final ticks = _saved
        ? ref.watch(planTicksProvider(_planId!)).value ?? const <String>{}
        : _draftTicks;
    // Loaded now, so the save buzz knows whether haptics are on.
    ref.watch(hapticsProvider);

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        bottomNavigationBar: plan == null
            ? null
            : !_saved
            ? BottomAction(
                label: 'Save and Follow',
                onPressed: () => _save(plan),
              )
            : saved != null && !saved.followed
            ? BottomAction(
                label: 'Follow This Plan',
                onPressed: () =>
                    ref.read(databaseProvider).followPlan(saved.id),
              )
            : null,
        // As on Add From Label: the header sits on the tinted band, which
        // draws under the status bar itself.
        body: SafeArea(
          top: false,
          bottom: false,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TabHeaderBand(
                padding: const EdgeInsets.fromLTRB(8, 8, 8, 0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        const BackButton(),
                        Expanded(
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            alignment: Alignment.centerLeft,
                            child: Text(
                              saved?.name ?? 'Meal Plan',
                              style: text.titleLarge,
                            ),
                          ),
                        ),
                        if (saved != null) _PlanMenu(plan: saved),
                      ],
                    ),
                    const TabBar(
                      dividerColor: Colors.transparent,
                      tabs: [_PlanTab('Meals'), _PlanTab('Shopping List')],
                    ),
                  ],
                ),
              ),
              Expanded(
                child: plan == null
                    ? LoadingOrFailed(
                        'Your meal plan',
                        states: watchWeekPlanLoad(ref, _planId!),
                      )
                    : TabBarView(
                        children: [
                          ListView(
                            padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
                            children: [
                              ReceiptPrint(
                                printed: _printed,
                                play: _printPending,
                                onPrinted: () {
                                  _printPending = false;
                                  unawaited(
                                    ref
                                        .read(hapticsProvider)
                                        .play(Buzz.planSaved),
                                  );
                                },
                                child: _WeekReceipt(
                                  receipt: WeekReceipt.of(
                                    plan,
                                    budgetRm: budget,
                                  ),
                                  onSetBudget: () => _setBudget(budget),
                                ),
                              ),
                              const SizedBox(height: 12),
                              _DayPicker(
                                weekday: _weekday,
                                today: clock.now().weekday,
                                plan: plan,
                                onPick: (w) => setState(() => _weekday = w),
                              ),
                              const SizedBox(height: 12),
                              _DayCard(
                                day: plan.days[_weekday - 1],
                                onSwap: (item) => _swap(
                                  plan,
                                  plan.days[_weekday - 1],
                                  item.food!,
                                  foods,
                                  leaveOut,
                                ),
                                onEditOut: (slot, out) => _editOut(
                                  plan,
                                  plan.days[_weekday - 1],
                                  slot,
                                  out,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                'Grams are raw weights, before cooking.',
                                style: text.bodySmall?.copyWith(
                                  color: context.colors.textMuted,
                                ),
                              ),
                            ],
                          ),
                          _ShoppingTab(
                            plan: plan,
                            book: book,
                            ticked: ticks,
                            onToggle: _toggleTick,
                            onClear: _clearTicks,
                          ),
                        ],
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _swap(
    WeekPlan plan,
    PlanDay day,
    PlanFood from,
    List<PlanFood> foods,
    Set<String> leaveOut,
  ) async {
    final choices = swapChoices(
      from,
      foods,
    ).where((f) => !leaveOut.contains(f.id)).take(8).toList();
    final picked = await showModalBottomSheet<(PlanFood?, bool)>(
      context: context,
      builder: (context) => SafeArea(
        child: ListView(
          shrinkWrap: true,
          children: [
            ListTile(
              title: Text(
                'Swap ${shortFoodName(from.food.name)}',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              subtitle: const Text('Cheapest for what it gives first.'),
            ),
            if (choices.isEmpty)
              const ListTile(title: Text('Nothing similar has a price.')),
            for (final c in choices)
              ListTile(
                title: Text(c.food.name),
                subtitle: Text(_valueLine(c)),
                onTap: () => Navigator.of(context).pop((c, false)),
              ),
            const Divider(),
            ListTile(
              leading: const Icon(Icons.block),
              title: Text('Never Suggest ${shortFoodName(from.food.name)}'),
              subtitle: const Text(
                'Swaps it here and leaves it out of new '
                'plans.',
              ),
              enabled: choices.isNotEmpty,
              onTap: () => Navigator.of(context).pop((choices.first, true)),
            ),
          ],
        ),
      ),
    );
    final (to, never) = picked ?? (null, false);
    if (to == null) return;
    final db = ref.read(databaseProvider);
    if (never) await db.setPlanLeaveOut({...leaveOut, from.id});
    final swapped = swapFood(
      day,
      from,
      to,
      foods,
      leaveOut: {...leaveOut, if (never) from.id},
    );
    await _update(_withDay(plan, swapped));
  }

  Future<void> _editOut(
    WeekPlan plan,
    PlanDay day,
    MealSlot slot,
    EatingOut out,
  ) async {
    final edited = await showDialog<EatingOut>(
      context: context,
      builder: (_) => _EatingOutDialog(slot: slot, out: out),
    );
    if (edited == null) return;
    final meals = {
      ...day.meals,
      slot: [PlanItem.eatingOut(edited)],
    };
    await _update(_withDay(plan, day.copyWith(meals: meals)));
  }
}

/// A tab whose label shrinks to fit its half of the row, so large text
/// doesn't cut it off.
class _PlanTab extends StatelessWidget {
  const _PlanTab(this.label);
  final String label;

  @override
  Widget build(BuildContext context) => Tab(
    child: FittedBox(fit: BoxFit.scaleDown, child: Text(label)),
  );
}

/// A saved plan's menu: follow, rename, delete.
class _PlanMenu extends ConsumerWidget {
  const _PlanMenu({required this.plan});
  final MealPlan plan;

  @override
  Widget build(BuildContext context, WidgetRef ref) => PopupMenuButton<String>(
    onSelected: (v) async {
      final db = ref.read(databaseProvider);
      switch (v) {
        case 'follow':
          await db.followPlan(plan.followed ? null : plan.id);
        case 'rename':
          final name = await _askName(context, 'Rename', plan.name);
          if (name != null) await db.renamePlan(plan.id, name);
        case 'delete':
          if (!context.mounted) return;
          if (await confirmDanger(
            context,
            title: 'Delete this plan?',
            body: 'Meals you logged from it stay logged.',
          )) {
            await db.deletePlan(plan.id);
            if (context.mounted) Navigator.of(context).pop();
          }
      }
    },
    itemBuilder: (_) => [
      PopupMenuItem(
        value: 'follow',
        child: Text(plan.followed ? 'Stop Following' : 'Follow'),
      ),
      const PopupMenuItem(value: 'rename', child: Text('Rename')),
      const PopupMenuItem(value: 'delete', child: Text('Delete')),
    ],
  );
}

/// The swap sheet's value for a food: protein per ringgit for protein
/// sources, the same measure as Log Food and Progress; price per 100 g for
/// the rest, which are there for their calories.
String _valueLine(PlanFood f) {
  final v = isProteinSource(f.food) ? proteinPerRm(f.food, f.quote) : null;
  return v != null
      ? '${v.toStringAsFixed(1)} g protein per RM'
      : '${rm(f.rmPerGram * 100)} per 100 g';
}

DateTime _nextMonday() {
  final now = clock.now();
  return DateTime(now.year, now.month, now.day + (8 - now.weekday) % 7);
}

Future<String?> _askName(
  BuildContext context,
  String title,
  String initial,
) async {
  final name = await showDialog<String>(
    context: context,
    builder: (_) => _NameDialog(title: title, initial: initial),
  );
  return name == null || name.isEmpty ? null : name;
}

/// Asks for a plan's name. Owns its text field's controller, so it lives
/// until the dialog has finished closing.
class _NameDialog extends StatefulWidget {
  const _NameDialog({required this.title, required this.initial});
  final String title;
  final String initial;

  @override
  State<_NameDialog> createState() => _NameDialogState();
}

class _NameDialogState extends State<_NameDialog> {
  late final _controller = TextEditingController(text: widget.initial);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: Text(widget.title),
    content: TextField(
      controller: _controller,
      autofocus: true,
      maxLength: 60,
      decoration: const InputDecoration(labelText: 'Name'),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.of(context).pop(),
        child: const Text('Cancel'),
      ),
      FilledButton(
        onPressed: () => Navigator.of(context).pop(_controller.text.trim()),
        child: const Text('Save'),
      ),
    ],
  );
}

/// The week's cost printed as a receipt (item 18, PR 8): groceries and
/// eating out, the 7-day total, a day's share, protein per ringgit, and
/// the weekly budget, the same lines and bar as Today's receipt. Over
/// budget is orange with stripes and says by how much: a tracker, not a
/// judge.
class _WeekReceipt extends StatelessWidget {
  const _WeekReceipt({required this.receipt, required this.onSetBudget});
  final WeekReceipt receipt;
  final VoidCallback onSetBudget;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final r = receipt;
    final perRm = r.proteinPerRm;
    final budget = r.budgetRm;
    final under = r.underRm;
    return ReceiptCard(
      gap: 10,
      children: [
        const CardTitle(Icons.receipt_long_outlined, 'Week Receipt'),
        ReceiptLine('Groceries', rm(r.groceriesRm)),
        if (r.eatingOutRm > 0) ReceiptLine('Eating Out', rm(r.eatingOutRm)),
        const DashedRule(),
        ReceiptLine.counting(
          '7 Days',
          amount: r.totalRm,
          format: rm,
          bold: true,
        ),
        ReceiptLine('A Day', rm(r.perDayRm)),
        ReceiptLine(
          'Protein per RM',
          perRm == null ? '–' : '${perRm.toStringAsFixed(1)} g',
          semanticsLabel: perRm == null
              ? 'Protein per ringgit, not known'
              : 'Protein per ringgit, ${perRm.toStringAsFixed(1)} grams. '
                    'Higher is better.',
        ),
        const DashedRule(),
        if (budget != null && under != null) ...[
          ReceiptLine.counting(
            'Budget',
            amount: r.totalRm,
            format: (v) => '${rm(v)} of ${rm(budget)}',
          ),
          FillBar(
            value: r.totalRm / budget,
            color: r.over
                ? context.colors.warning
                : Theme.of(context).colorScheme.primary,
            striped: r.over,
          ),
          if (r.over) ...[
            ReceiptLine.counting(
              'Over Budget',
              amount: -under,
              format: rm,
              bold: true,
            ),
            Text(
              'Eating out less or leaving out pricier foods brings it down.',
              style: text.bodySmall,
            ),
          ] else
            ReceiptLine.counting(
              'Under Budget',
              amount: under,
              format: rm,
              bold: true,
            ),
        ] else
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton.icon(
              onPressed: onSetBudget,
              icon: const Icon(Icons.savings_outlined),
              label: const Text('Set a Weekly Budget'),
            ),
          ),
      ],
    );
  }
}

class _DayPicker extends StatelessWidget {
  const _DayPicker({
    required this.weekday,
    required this.today,
    required this.plan,
    required this.onPick,
  });
  final int weekday;
  final int today;
  final WeekPlan plan;
  final ValueChanged<int> onPick;

  @override
  Widget build(BuildContext context) => Row(
    spacing: AppSpacing.xs,
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      for (final d in plan.days)
        Expanded(
          child: _DayTile(
            day: d,
            selected: d.weekday == weekday,
            today: d.weekday == today,
            onTap: () => onPick(d.weekday),
          ),
        ),
    ],
  );
}

/// One day of the picker: its short name over what it costs, so the
/// dearer days stand out before you open them, and a dot under today.
/// Every tile is the same width; the picked one is filled in the accent
/// colour. At least 56 dp tall, and taller when the text is large.
class _DayTile extends StatelessWidget {
  const _DayTile({
    required this.day,
    required this.selected,
    required this.today,
    required this.onTap,
  });
  final PlanDay day;
  final bool selected;
  final bool today;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    final cost = day.groceryRm + day.eatingOutRm;
    final fg = selected ? scheme.onPrimary : context.colors.text;
    // Seven tiles share the row, so under large text each line shrinks to
    // fit its tile instead of overflowing it.
    Widget fit(Widget child) => FittedBox(fit: BoxFit.scaleDown, child: child);
    return Semantics(
      button: true,
      selected: selected,
      label:
          '${weekdayName(day.weekday)}${today ? ', today' : ''}, '
          '${rm(cost)}',
      excludeSemantics: true,
      child: Material(
        color: selected ? scheme.primary : context.colors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadii.input),
          side: BorderSide(
            color: selected ? scheme.primary : context.colors.border,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 56),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 6),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                spacing: 2,
                children: [
                  fit(
                    Text(
                      weekdayShort(day.weekday),
                      maxLines: 1,
                      style: text.labelMedium?.copyWith(color: fg),
                    ),
                  ),
                  // Ringgit only: "RM" on all seven would crowd the tiles.
                  fit(
                    Text(
                      cost.toStringAsFixed(2),
                      maxLines: 1,
                      style: text.bodySmall?.copyWith(
                        color: selected
                            ? scheme.onPrimary
                            : context.colors.textMuted,
                      ),
                    ),
                  ),
                  Container(
                    width: 5,
                    height: 5,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: !today
                          ? Colors.transparent
                          : selected
                          ? scheme.onPrimary
                          : scheme.primary,
                    ),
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

/// One day: its targets and totals, then each meal with its foods. Each
/// food is a button that opens its swaps; a meal out opens its numbers.
class _DayCard extends StatelessWidget {
  const _DayCard({
    required this.day,
    required this.onSwap,
    required this.onEditOut,
  });
  final PlanDay day;
  final ValueChanged<PlanItem> onSwap;
  final void Function(MealSlot slot, EatingOut out) onEditOut;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final t = day.targets;
    final total = day.total;
    final kind = switch (t.kind) {
      DayKind.training => 'Training Day',
      DayKind.rest => 'Lighter Day',
      DayKind.flat => null,
    };
    return SectionCard(
      gap: 12,
      children: [
        CardTitle(
          Icons.calendar_today_outlined,
          weekdayName(day.weekday),
          trailing: Text(
            [?kind, rm(day.groceryRm + day.eatingOutRm)].join(' · '),
            style: text.bodySmall,
          ),
        ),
        MacroBar(
          label: 'Calories',
          eaten: total.kcal.round(),
          target: t.kcal,
          unit: 'kcal',
          color: context.colors.kcal,
        ),
        MacroBar(
          label: 'Protein',
          eaten: total.proteinG.round(),
          target: t.proteinG,
          color: context.colors.protein,
        ),
        Text(
          'Carbs ${total.carbG.round()} / ${t.carbG} g · '
          'Fat ${total.fatG.round()} / ${t.fatG} g',
          style: text.bodySmall,
        ),
        if (day.problem != null)
          Text(
            day.problem!,
            style: text.bodySmall?.copyWith(color: context.colors.warning),
          ),
        for (final MapEntry(key: slot, value: items) in day.meals.entries) ...[
          const Divider(height: 1),
          Text(slotName(slot), style: text.titleSmall),
          if (items.isEmpty) Text('Nothing Planned', style: text.bodySmall),
          for (final i in items)
            _PlanItemRow(
              item: i,
              onTap: i.isEatingOut
                  ? () => onEditOut(slot, i.eatingOut!)
                  : () => onSwap(i),
              semanticsLabel: i.isEatingOut
                  ? 'Edit ${slotName(slot)} Out, '
                        '${rm(i.eatingOutRm)}'
                  : 'Swap ${shortFoodName(i.name)}, ${i.amount}, '
                        '${rm(i.groceryRm)}',
            ),
        ],
      ],
    );
  }
}

/// One food (or meal out) of a day, a 48 dp button.
class _PlanItemRow extends StatelessWidget {
  const _PlanItemRow({
    required this.item,
    required this.onTap,
    required this.semanticsLabel,
  });
  final PlanItem item;
  final VoidCallback onTap;
  final String semanticsLabel;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final i = item;
    return Semantics(
      button: true,
      label: semanticsLabel,
      excludeSemantics: true,
      child: Tooltip(
        message: i.isEatingOut ? 'Edit' : 'Swap',
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(8),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 48),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          i.isEatingOut ? 'Eating Out' : shortFoodName(i.name),
                          style: text.bodyMedium,
                        ),
                        Text(
                          i.isEatingOut
                              ? '~${kcal(i.macros.kcal)} · '
                                    '${i.macros.proteinG.round()} g protein'
                              : '${i.amount} · ${kcal(i.macros.kcal)}',
                          style: text.bodySmall,
                        ),
                      ],
                    ),
                  ),
                  Text(
                    rm(i.isEatingOut ? i.eatingOutRm : i.groceryRm),
                    style: text.bodySmall,
                  ),
                  const SizedBox(width: 4),
                  Icon(
                    i.isEatingOut ? Icons.edit_outlined : Icons.swap_horiz,
                    size: 20,
                    color: context.colors.textMuted,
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

/// The week's foods to buy (B1, B6, B7), printed like a till roll: grouped
/// by where each price is from, ticked off in the shop, with what the
/// week's share costs and what the till will charge.
class _ShoppingTab extends StatelessWidget {
  const _ShoppingTab({
    required this.plan,
    required this.book,
    required this.ticked,
    required this.onToggle,
    required this.onClear,
  });
  final WeekPlan plan;
  final AsyncValue<PriceBook> book;
  final Set<String> ticked;
  final ValueChanged<String> onToggle;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final b = book.value;
    if (b == null) return LoadingOrFailed('Prices', states: [book]);
    final lines = shoppingList(plan, b);
    const padding = EdgeInsets.fromLTRB(16, 12, 16, 24);
    if (lines.isEmpty) {
      return ListView(
        padding: padding,
        children: const [
          SectionCard(
            children: [
              EmptyState(
                icon: Icons.storefront_outlined,
                message: 'Every meal is eaten out, so there\'s nothing to buy.',
              ),
            ],
          ),
        ],
      );
    }
    final onList = {for (final l in lines) l.food.id};
    final done = ticked.intersection(onList);
    final totals = tillTotals(lines, ticked: done);
    final best = bestProteinPerRm(lines);
    return ListView(
      padding: padding,
      children: [
        ReceiptCard(
          gap: 8,
          children: [
            CardTitle(
              Icons.shopping_basket_outlined,
              'Shopping List',
              trailing: Text(
                done.isEmpty
                    ? '${lines.length} items'
                    : '${done.length} of ${lines.length} ticked',
                style: text.bodySmall,
              ),
            ),
            for (final g in tillRoll(lines, b)) ...[
              _GroupHeader(group: g),
              for (final l in g.lines)
                _ShoppingRow(
                  line: l,
                  ticked: done.contains(l.food.id),
                  onTap: () => onToggle(l.food.id),
                ),
            ],
            const DashedRule(),
            ReceiptLine('This Week\'s Share', rm(totals.share)),
            ReceiptLine('At the Till', rm(totals.till), bold: true),
            if (done.isNotEmpty)
              ReceiptLine('Left to Buy', rm(totals.left), bold: true),
            Text(
              'The share counts only what this week eats, so a big pack '
              'shows part of its price. At the Till is whole packs.',
              style: text.bodySmall?.copyWith(color: context.colors.textMuted),
            ),
            if (done.isNotEmpty)
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: onClear,
                  child: const Text('Clear Ticks'),
                ),
              ),
          ],
        ),
        if (best.isNotEmpty) ...[
          const SizedBox(height: 12),
          SectionCard(
            gap: 10,
            children: [
              const CardTitle(
                Icons.emoji_events_outlined,
                'Best Protein per Ringgit',
              ),
              Text(
                'The protein foods on this list that give the most protein '
                'for RM 1.',
                style: text.bodySmall,
              ),
              for (final (i, (f, v)) in best.indexed)
                Semantics(
                  label:
                      '${i + 1}. ${shortFoodName(f.food.name)}, '
                      '${v.toStringAsFixed(1)} grams per ringgit',
                  excludeSemantics: true,
                  child: Row(
                    spacing: 12,
                    children: [
                      RankBadge(i + 1),
                      Expanded(
                        child: Text(
                          shortFoodName(f.food.name),
                          style: text.bodyMedium,
                        ),
                      ),
                      Text(
                        '${v.toStringAsFixed(1)} g per RM',
                        style: text.bodyMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ],
      ],
    );
  }
}

/// The heading over one shop's foods on the till roll.
class _GroupHeader extends StatelessWidget {
  const _GroupHeader({required this.group});
  final TillGroup group;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final km = group.km;
    final (title, note) = switch (group.kind) {
      PriceSourceKind.yours => ('Your Prices', null),
      PriceSourceKind.yourShop => (group.shop ?? 'Your Shop', 'Your shop'),
      PriceSourceKind.nearbyShop => (
        group.shop ?? 'Nearby Shop',
        km == null ? 'Near your shop' : '${distanceLabel(km)} from your shop',
      ),
      PriceSourceKind.median => ('Any Shop', 'Typical prices in your area'),
    };
    return Semantics(
      header: true,
      child: Padding(
        padding: const EdgeInsets.only(top: 6),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 6,
          children: [
            Text.rich(
              TextSpan(
                text: title,
                children: [
                  if (note != null)
                    TextSpan(
                      text: '  ·  $note',
                      style: text.bodySmall?.copyWith(
                        color: context.colors.textMuted,
                      ),
                    ),
                ],
              ),
              style: text.labelLarge?.copyWith(fontWeight: FontWeight.w700),
            ),
            const DashedRule(),
          ],
        ),
      ),
    );
  }
}

/// One food on the till roll: a tick box, what to buy, and what the till
/// charges for it. Ticked foods are struck through and stay where they
/// are, so nothing moves under your thumb.
class _ShoppingRow extends StatelessWidget {
  const _ShoppingRow({
    required this.line,
    required this.ticked,
    required this.onTap,
  });
  final ShoppingLine line;
  final bool ticked;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final q = line.food.quote;
    final weeks = line.weeksPerPack;
    // "Lasts 3 weeks" only means something for a pack you take home.
    final buy = [
      '${groupDigits(line.grams.round())} g',
      if (!soldLoose(q)) ...[
        'Buy ${line.packsToBuy} × ${q.unitLabel}',
        if (weeks != null) 'lasts $weeks weeks',
      ],
    ].join(' · ');
    final name = shortFoodName(line.food.food.name);
    final price = rm(tillRm(line));
    final cheaper = line.cheaper;
    // Shown and read out the same, only while it's still to buy.
    final cheaperText = cheaper == null || ticked
        ? null
        : 'Cheaper at ${cheaper.shop}'
              '${cheaper.km == null ? '' : ' (${distanceLabel(cheaper.km!)} away)'}'
              ': ${rm(cheaper.rm)} '
              '(${(cheaper.share * 100).round()}% less)';
    final muted = context.colors.textMuted;
    // Ticking greys the line and strikes it through, fading over a beat
    // rather than snapping.
    Widget tickFade(TextStyle style, Widget child) => AnimatedDefaultTextStyle(
      duration: AppMotion.of(context, AppMotion.fast),
      curve: AppMotion.standard,
      style: ticked
          ? style.copyWith(color: muted, decoration: TextDecoration.lineThrough)
          : style,
      child: child,
    );
    return MergeSemantics(
      child: Semantics(
        label: [name, buy, price, ?cheaperText].join(', '),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(8),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Checkbox(value: ticked, onChanged: (_) => onTap()),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: ExcludeSemantics(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      spacing: 2,
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: tickFade(
                                text.bodyMedium!.copyWith(
                                  fontWeight: FontWeight.w600,
                                ),
                                Text(name),
                              ),
                            ),
                            const SizedBox(width: 8),
                            tickFade(text.bodyMedium!, Text(price)),
                          ],
                        ),
                        Text(buy, style: text.bodySmall),
                        if (cheaperText != null)
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            spacing: 4,
                            children: [
                              Icon(
                                Icons.sell_outlined,
                                size: 16,
                                color: Theme.of(context).colorScheme.primary,
                              ),
                              Expanded(
                                child: Text(
                                  cheaperText,
                                  style: text.bodySmall?.copyWith(
                                    color: Theme.of(context)
                                        .colorScheme
                                        .primary,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ],
                          ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Changes what one meal out is expected to be (C1).
class _EatingOutDialog extends StatefulWidget {
  const _EatingOutDialog({required this.slot, required this.out});
  final MealSlot slot;
  final EatingOut out;

  @override
  State<_EatingOutDialog> createState() => _EatingOutDialogState();
}

class _EatingOutDialogState extends State<_EatingOutDialog> {
  late final _kcal = TextEditingController(
    text: widget.out.kcal.round().toString(),
  );
  late final _protein = TextEditingController(
    text: widget.out.proteinG.round().toString(),
  );
  late final _price = TextEditingController(
    text: widget.out.priceRm.toStringAsFixed(2),
  );

  @override
  void dispose() {
    _kcal.dispose();
    _protein.dispose();
    _price.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    Widget field(TextEditingController c, String label, {bool dec = false}) =>
        TextField(
          controller: c,
          keyboardType: TextInputType.numberWithOptions(decimal: dec),
          inputFormatters: [
            FilteringTextInputFormatter.allow(RegExp(dec ? r'[\d.]' : r'\d')),
          ],
          decoration: InputDecoration(labelText: label),
        );
    return AlertDialog(
      title: Text('${slotName(widget.slot)} Out'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          field(_kcal, 'Calories (kcal)'),
          field(_protein, 'Protein (g)'),
          field(_price, 'Price (RM)', dec: true),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: () => Navigator.of(context).pop(
            EatingOut(
              kcal: double.tryParse(_kcal.text) ?? widget.out.kcal,
              proteinG: double.tryParse(_protein.text) ?? widget.out.proteinG,
              priceRm: double.tryParse(_price.text) ?? widget.out.priceRm,
            ),
          ),
          child: const Text('Save'),
        ),
      ],
    );
  }
}
