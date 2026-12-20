import '../../domain/food_name.dart';

import 'package:clock/clock.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/providers.dart';
import '../../data/database.dart';
import '../../data/plan_queries.dart';
import '../../domain/meal_planner.dart';
import '../../domain/places.dart';
import '../../domain/pricing.dart';
import '../../domain/splits.dart';
import '../../domain/targets.dart';
import '../../theme/app_theme.dart';
import '../common/widgets.dart';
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

/// One plan (title "Meal Plan"): what it costs against the budget, each
/// day's meals with swaps, and the shopping list. Either a fresh [draft]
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

  bool get _saved => _planId != null;

  Future<void> _update(WeekPlan plan) async {
    if (_saved) {
      await ref.read(databaseProvider).replacePlanItems(_planId!, plan);
    } else {
      setState(() => _draft = plan);
    }
  }

  WeekPlan _withDay(WeekPlan plan, PlanDay day) =>
      WeekPlan([for (final d in plan.days) d.weekday == day.weekday ? day : d]);

  Future<void> _save(WeekPlan plan) async {
    final name = await _askName(
      context,
      'Save Plan',
      'Week of ${DateFormat('d MMM').format(_nextMonday())}',
    );
    if (name == null || !mounted) return;
    final id = await ref
        .read(databaseProvider)
        .savePlan(name, plan, follow: true);
    if (!mounted) return;
    setState(() {
      _planId = id;
      _draft = null;
    });
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Saved. Today now shows this plan.')),
    );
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
    final book = ref.watch(priceBookProvider).value;
    final leaveOut = ref.watch(planLeaveOutProvider).value ?? const {};

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: Text(saved?.name ?? 'Meal Plan'),
          actions: [
            if (saved != null)
              PopupMenuButton<String>(
                onSelected: (v) async {
                  final db = ref.read(databaseProvider);
                  switch (v) {
                    case 'follow':
                      await db.followPlan(saved.followed ? null : saved.id);
                    case 'rename':
                      final name = await _askName(
                        context,
                        'Rename',
                        saved.name,
                      );
                      if (name != null) await db.renamePlan(saved.id, name);
                    case 'delete':
                      if (!context.mounted) return;
                      if (await confirmDanger(
                        context,
                        title: 'Delete this plan?',
                        body: 'Meals you logged from it stay logged.',
                      )) {
                        await db.deletePlan(saved.id);
                        if (context.mounted) Navigator.of(context).pop();
                      }
                  }
                },
                itemBuilder: (_) => [
                  PopupMenuItem(
                    value: 'follow',
                    child: Text(saved.followed ? 'Stop Following' : 'Follow'),
                  ),
                  const PopupMenuItem(value: 'rename', child: Text('Rename')),
                  const PopupMenuItem(value: 'delete', child: Text('Delete')),
                ],
              ),
          ],
          bottom: const TabBar(
            tabs: [
              Tab(text: 'Meals'),
              Tab(text: 'Shopping List'),
            ],
          ),
        ),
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
        body: plan == null
            ? const Center(child: CircularProgressIndicator())
            : TabBarView(
                children: [
                  ListView(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
                    children: [
                      _CostCard(plan: plan, budgetRm: budget),
                      const SizedBox(height: 12),
                      _DayPicker(
                        weekday: _weekday,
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
                        onEditOut: (slot, out) =>
                            _editOut(plan, plan.days[_weekday - 1], slot, out),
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
                  _ShoppingTab(plan: plan, book: book),
                ],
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

String _valueLine(PlanFood f) {
  final p = rmPer10gProtein(f);
  return p != null
      ? '${rm(p)} per 10 g protein'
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

/// What the week costs, groceries and eating out, against the budget (B4).
class _CostCard extends StatelessWidget {
  const _CostCard({required this.plan, required this.budgetRm});
  final WeekPlan plan;
  final double? budgetRm;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final total = plan.totalRm;
    final budget = budgetRm != null && budgetRm! > 0 ? budgetRm : null;
    final diff = budget == null ? null : budget - total;
    return SectionCard(
      accent: true,
      gap: 6,
      children: [
        Text(
          '${rm(total)} for 7 days',
          style: text.headlineSmall?.copyWith(color: Colors.white),
        ),
        Text(
          [
            '${rm(total / 7)} a day',
            if (plan.eatingOutRm > 0)
              '${rm(plan.groceriesRm)} groceries + '
                  '${rm(plan.eatingOutRm)} eating out',
          ].join(' · '),
          style: text.bodyMedium?.copyWith(color: Colors.white),
        ),
        if (diff != null)
          Text(
            diff >= 0
                ? '${rm(diff)} under your ${rm(budget!)} budget'
                : '${rm(-diff)} over your ${rm(budget!)} budget. Eating out '
                      'less or leaving out pricier foods brings it down.',
            style: text.bodyMedium?.copyWith(
              color: Colors.white,
              fontWeight: FontWeight.w600,
            ),
          )
        else
          Text(
            'Set a weekly food budget in Settings to compare.',
            style: text.bodySmall?.copyWith(color: Colors.white),
          ),
      ],
    );
  }
}

class _DayPicker extends StatelessWidget {
  const _DayPicker({
    required this.weekday,
    required this.plan,
    required this.onPick,
  });
  final int weekday;
  final WeekPlan plan;
  final ValueChanged<int> onPick;

  @override
  Widget build(BuildContext context) => Row(
    spacing: AppSpacing.xs,
    children: [
      for (final d in plan.days)
        Expanded(
          child: _DayTile(
            day: d,
            selected: d.weekday == weekday,
            onTap: () => onPick(d.weekday),
          ),
        ),
    ],
  );
}

/// One day of the picker: its short name over what it costs, so the
/// dearer days stand out before you open them. Every tile is the same
/// width; the picked one is filled in the accent colour.
class _DayTile extends StatelessWidget {
  const _DayTile({
    required this.day,
    required this.selected,
    required this.onTap,
  });
  final PlanDay day;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    final cost = day.groceryRm + day.eatingOutRm;
    final fg = selected ? scheme.onPrimary : context.colors.text;
    return Semantics(
      button: true,
      selected: selected,
      label: '${weekdayName(day.weekday)}, ${rm(cost)}',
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
          child: SizedBox(
            height: 56,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              spacing: 2,
              children: [
                Text(
                  weekdayShort(day.weekday),
                  maxLines: 1,
                  style: text.labelMedium?.copyWith(color: fg),
                ),
                // Ringgit only: "RM" on all seven would crowd the tiles.
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    cost.toStringAsFixed(2),
                    maxLines: 1,
                    style: text.bodySmall?.copyWith(
                      color: selected
                          ? scheme.onPrimary
                          : context.colors.textMuted,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// One day: its targets and totals, then each meal with its foods.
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
      DayKind.training => 'Training day',
      DayKind.rest => 'Lighter day',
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
          if (items.isEmpty) Text('Nothing planned', style: text.bodySmall),
          for (final i in items)
            InkWell(
              onTap: i.isEatingOut
                  ? () => onEditOut(slot, i.eatingOut!)
                  : () => onSwap(i),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            i.isEatingOut
                                ? 'Eating out'
                                : shortFoodName(i.name),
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
                      size: 18,
                      color: context.colors.textMuted,
                      semanticLabel: i.isEatingOut ? 'Edit' : 'Swap',
                    ),
                  ],
                ),
              ),
            ),
        ],
      ],
    );
  }
}

/// The week's foods to buy (B1, B6, B7), and why they were picked.
class _ShoppingTab extends StatelessWidget {
  const _ShoppingTab({required this.plan, required this.book});
  final WeekPlan plan;
  final PriceBook? book;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final b = book;
    if (b == null) return const Center(child: CircularProgressIndicator());
    final lines = shoppingList(plan, b);
    final why = [
      for (final l in lines)
        if (rmPer10gProtein(l.food) case final p?) (l.food, p),
    ]..sort((x, y) => x.$2.compareTo(y.$2));
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
      children: [
        SectionCard(
          gap: 12,
          children: [
            CardTitle(
              Icons.shopping_basket_outlined,
              'To Buy',
              trailing: Text(rm(plan.groceriesRm), style: text.bodySmall),
            ),
            if (lines.isEmpty)
              Text(
                'Nothing to buy: every meal is eaten out.',
                style: text.bodySmall,
              ),
            for (final l in lines) _ShoppingRow(line: l),
            Text(
              'Costs count what the week uses, so a big pack shows only '
              'its share.',
              style: text.bodySmall?.copyWith(color: context.colors.textMuted),
            ),
          ],
        ),
        if (why.isNotEmpty) ...[
          const SizedBox(height: 12),
          SectionCard(
            gap: 8,
            children: [
              const CardTitle(Icons.lightbulb_outline, 'Why These Foods'),
              Text(
                'What 10 g of protein costs from each, cheapest first.',
                style: text.bodySmall,
              ),
              for (final (f, p) in why)
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        shortFoodName(f.food.name),
                        style: text.bodyMedium,
                      ),
                    ),
                    Text(rm(p), style: text.bodyMedium),
                  ],
                ),
            ],
          ),
        ],
      ],
    );
  }
}

class _ShoppingRow extends StatelessWidget {
  const _ShoppingRow({required this.line});
  final ShoppingLine line;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final q = line.food.quote;
    final weeks = line.weeksPerPack;
    final buy = q.level == PriceLevel.personal
        ? null
        : 'Buy ${line.packsToBuy} × ${q.unitLabel} at ${rm(q.rm)}'
              '${weeks != null ? ', lasts $weeks weeks' : ''}';
    final cheaper = line.cheaper;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 2,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                shortFoodName(line.food.food.name),
                style: text.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
              ),
            ),
            Text(rm(line.rm), style: text.bodyMedium),
          ],
        ),
        Text(
          ['${groupDigits(line.grams.round())} g this week', ?buy].join(' · '),
          style: text.bodySmall,
        ),
        Text(
          priceLevelName(q.level, area: q.area),
          style: text.bodySmall?.copyWith(color: context.colors.textMuted),
        ),
        if (cheaper != null)
          Text(
            'Cheaper at ${cheaper.shop}'
            '${cheaper.km == null ? '' : ' (${distanceLabel(cheaper.km!)} away)'}'
            ': ${rm(cheaper.rm)} (${(cheaper.share * 100).round()}% less)',
            style: text.bodySmall?.copyWith(
              color: Theme.of(context).colorScheme.primary,
              fontWeight: FontWeight.w600,
            ),
          ),
      ],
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
