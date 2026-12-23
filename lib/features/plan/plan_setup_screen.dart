import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/providers.dart';
import '../../data/database.dart';
import '../../data/food_queries.dart';
import '../../data/plan_queries.dart';
import '../../domain/food_name.dart';
import '../../domain/leave_out.dart';
import '../../domain/meal_planner.dart';
import '../../domain/splits.dart';
import '../../domain/targets.dart';
import '../../theme/app_theme.dart';
import '../common/load_state.dart';
import '../common/widgets.dart';
import 'meal_plan_screen.dart';

/// Opens the meal plans: the list when there are some, otherwise straight
/// to "Plan My Week".
Future<void> openMealPlans(BuildContext context, WidgetRef ref) async {
  final plans = await ref.read(databaseProvider).watchPlans().first;
  if (!context.mounted) return;
  await Navigator.of(context).push(
    MaterialPageRoute<void>(
      builder: (_) =>
          plans.isEmpty ? const PlanSetupScreen() : const MealPlansScreen(),
    ),
  );
}

/// "Plan My Week" (roadmap item 14): which meals are eaten out, what they
/// usually are, which foods to leave out, then the cheapest plan.
class PlanSetupScreen extends ConsumerStatefulWidget {
  const PlanSetupScreen({super.key});

  @override
  ConsumerState<PlanSetupScreen> createState() => _PlanSetupScreenState();
}

class _PlanSetupScreenState extends ConsumerState<PlanSetupScreen> {
  bool _snack = true;

  /// Meals eaten out, as (weekday, slot).
  final _out = <(int, MealSlot)>{};
  EatingOut? _eatingOut;
  bool _fromAverage = false;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    final db = ref.read(databaseProvider);
    db.eatingOutAverage().then((e) {
      if (!mounted) return;
      setState(() {
        _eatingOut = e;
        _fromAverage = !identical(e, EatingOut.placeholder);
      });
    });
  }

  List<MealSlot> get _slots => [
    MealSlot.breakfast,
    MealSlot.lunch,
    MealSlot.dinner,
    if (_snack) MealSlot.snack,
  ];

  Future<void> _make() async {
    setState(() => _busy = true);
    try {
      final foods = await ref.read(planFoodsProvider.future);
      final leaveOut = await ref.read(databaseProvider).readPlanLeaveOut();
      final out = _eatingOut ?? EatingOut.placeholder;
      final days = [
        for (var w = 1; w <= 7; w++)
          DayRequest(
            weekday: w,
            targets: ref.read(dayTargetsProvider(w))!,
            cooking: {
              for (final s in _slots)
                if (!_out.contains((w, s))) s,
            },
            eatingOut: {
              for (final s in _slots)
                if (_out.contains((w, s))) s: out,
            },
          ),
      ];
      final plan = planWeek(days, foods, leaveOut: leaveOut);
      if (!mounted) return;
      await Navigator.of(context).pushReplacement(
        MaterialPageRoute<void>(builder: (_) => MealPlanScreen(draft: plan)),
      );
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final profile = ref.watch(profileProvider).value;
    final training = ref.watch(trainingWeekdaysProvider);
    final leaveOut = ref.watch(planLeaveOutProvider).value ?? const {};
    final foodsState = ref.watch(planFoodsProvider);
    final foods = foodsState.value;
    // Watched too: while prices retry, the foods only show as loading.
    final pricesFailed = ref.watch(priceBookProvider).hasError;
    final monday = ref.watch(dayTargetsProvider(1));
    final out = _eatingOut;
    final more = profile?.moreOnTrainingDays ?? false;

    final trainingT = [
      for (var w = 1; w <= 7; w++) ref.watch(dayTargetsProvider(w)),
    ];
    final t = trainingT.whereType<DayTargets>().toList();
    final up = t.where((d) => d.kind == DayKind.training).firstOrNull;
    final down = t.where((d) => d.kind == DayKind.rest).firstOrNull;

    return Scaffold(
      appBar: AppBar(title: const Text('Plan My Week')),
      bottomNavigationBar: BottomAction(
        label: _busy ? 'Planning…' : 'Make My Plan',
        onPressed: _busy || monday == null || foods == null ? null : _make,
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: [
          Text(
            'The cheapest week of meals that meets your calorie and protein '
            'targets, from your shop\'s prices and your own.',
            style: text.bodyMedium,
          ),
          // Says why Make My Plan stays off.
          if (foods == null && (foodsState.hasError || pricesFailed)) ...[
            const SizedBox(height: 12),
            const LoadFailed('Foods and prices'),
          ],
          const SizedBox(height: 12),
          SectionCard(
            gap: 8,
            children: [
              const CardTitle(Icons.flag_outlined, 'Targets'),
              if (monday != null)
                Text(
                  up != null && down != null
                      ? 'Training days ${kcal(up.kcal)}, other days '
                            '${kcal(down.kcal)} · ${monday.proteinG} g protein'
                      : '${kcal(monday.kcal)} · ${monday.proteinG} g protein '
                            'a day',
                  style: text.bodyMedium,
                ),
              SwitchRow(
                title: 'More on Training Days',
                subtitle: training.isEmpty
                    ? 'Give your split\'s days a weekday to use this.'
                    : '${(trainingDayBoost * 100).round()}% more on '
                          '${training.map(weekdayShort).join(', ')}, less on '
                          'the other days. Today uses it too.',
                value: more,
                onChanged: profile == null
                    ? null
                    : (v) =>
                          ref.read(databaseProvider).setMoreOnTrainingDays(v),
              ),
            ],
          ),
          const SizedBox(height: 12),
          SectionCard(
            gap: 8,
            children: [
              const CardTitle(Icons.storefront_outlined, 'Eating Out'),
              Text(
                'Tap the meals you won\'t cook. They\'re left for eating '
                'out, with their calories and price set aside.',
                style: text.bodySmall,
              ),
              _OutGrid(
                slots: _slots,
                out: _out,
                onToggle: (k) => setState(
                  () => _out.contains(k) ? _out.remove(k) : _out.add(k),
                ),
              ),
              SwitchRow(
                title: 'Plan a Snack',
                value: _snack,
                onChanged: (v) => setState(() {
                  _snack = v;
                  _out.removeWhere((k) => k.$2 == MealSlot.snack);
                }),
              ),
              if (out != null) ...[
                Text('Each meal out', style: text.labelMedium),
                Row(
                  spacing: 8,
                  children: [
                    _NumberField(
                      label: 'kcal',
                      value: out.kcal,
                      onChanged: (v) =>
                          setState(() => _eatingOut = out.copyWith(kcal: v)),
                    ),
                    _NumberField(
                      label: 'Protein g',
                      value: out.proteinG,
                      onChanged: (v) => setState(
                        () => _eatingOut = out.copyWith(proteinG: v),
                      ),
                    ),
                    _NumberField(
                      label: 'RM',
                      value: out.priceRm,
                      decimals: true,
                      onChanged: (v) =>
                          setState(() => _eatingOut = out.copyWith(priceRm: v)),
                    ),
                  ],
                ),
                Text(
                  _fromAverage
                      ? 'The average of your Ate Out meals in the last 4 '
                            'weeks. Change any meal later in the plan.'
                      : 'A typical plate until you\'ve logged '
                            '$eatingOutMinMeals Ate Out meals. Change any '
                            'meal later in the plan.',
                  style: text.bodySmall,
                ),
              ],
            ],
          ),
          const SizedBox(height: 12),
          SectionCard(
            gap: 8,
            children: [
              CardTitle(
                Icons.block,
                'Leave Out',
                trailing: TextButton(
                  onPressed: foods == null
                      ? null
                      : () => _pickLeaveOut(context, ref, foods, leaveOut),
                  child: const Text('Choose'),
                ),
              ),
              if (leaveOut.isEmpty)
                Text(
                  'Foods you don\'t eat or can\'t cook. None yet.',
                  style: text.bodySmall,
                )
              else
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    for (final f in foods ?? const <PlanFood>[])
                      if (leaveOut.contains(f.id))
                        InputChip(
                          label: Text(shortFoodName(f.food.name)),
                          onDeleted: () => ref
                              .read(databaseProvider)
                              .setPlanLeaveOut({...leaveOut}..remove(f.id)),
                        ),
                  ],
                ),
              if (foods != null)
                Text(
                  '${foods.length} foods have a price to plan with.',
                  style: text.bodySmall?.copyWith(
                    color: context.colors.textMuted,
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

Future<void> _pickLeaveOut(
  BuildContext context,
  WidgetRef ref,
  List<PlanFood> foods,
  Set<String> current,
) async {
  final picked = await showModalBottomSheet<Set<String>>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (_) => _LeaveOutSheet(foods: foods, initial: current),
  );
  if (picked != null) {
    await ref.read(databaseProvider).setPlanLeaveOut(picked);
  }
}

class _LeaveOutSheet extends StatefulWidget {
  const _LeaveOutSheet({required this.foods, required this.initial});
  final List<PlanFood> foods;
  final Set<String> initial;

  @override
  State<_LeaveOutSheet> createState() => _LeaveOutSheetState();
}

class _LeaveOutSheetState extends State<_LeaveOutSheet> {
  late final _picked = {...widget.initial};
  final _search = TextEditingController();

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final query = _search.text;
    final shown = leaveOutOrder(
      widget.foods,
      query: query,
      // Pinned from when the sheet opened, so a ticked food stays put.
      pinned: (f) => widget.initial.contains(f.id),
      text: (f) => searchableFood(f.food),
    );
    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.85,
      maxChildSize: 0.95,
      builder: (context, scroll) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // The drag handle sits above; this is the sheet's header.
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.lg,
              AppSpacing.xs,
              AppSpacing.lg,
              AppSpacing.md,
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Leave Out', style: text.titleLarge),
                      Text(
                        _picked.isEmpty
                            ? 'Tick foods the plan should never use.'
                            : '${_picked.length} '
                                  '${_picked.length == 1 ? 'food' : 'foods'} '
                                  'left out',
                        style: text.bodySmall,
                      ),
                    ],
                  ),
                ),
                FilledButton(
                  // The theme makes filled buttons full width, which a Row
                  // can't lay out.
                  style: FilledButton.styleFrom(
                    minimumSize: const Size(64, 44),
                  ),
                  onPressed: () => Navigator.of(context).pop(_picked),
                  child: const Text('Done'),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.lg,
              0,
              AppSpacing.lg,
              AppSpacing.sm,
            ),
            child: TextField(
              controller: _search,
              onChanged: (_) => setState(() {}),
              textInputAction: TextInputAction.search,
              decoration: InputDecoration(
                hintText: 'Search Foods',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: query.isEmpty
                    ? null
                    : IconButton(
                        tooltip: 'Clear Search',
                        icon: const Icon(Icons.close),
                        onPressed: () => setState(_search.clear),
                      ),
              ),
            ),
          ),
          const Divider(),
          Expanded(
            child: shown.isEmpty
                ? ListView(
                    controller: scroll,
                    padding: const EdgeInsets.all(AppSpacing.xl),
                    children: [
                      Text(
                        'No foods match "${query.trim()}".',
                        textAlign: TextAlign.center,
                        style: text.bodyMedium?.copyWith(
                          color: context.colors.textMuted,
                        ),
                      ),
                    ],
                  )
                : ListView.builder(
                    controller: scroll,
                    itemCount: shown.length,
                    itemBuilder: (context, i) {
                      final f = shown[i];
                      return CheckboxListTile(
                        key: ValueKey(f.id),
                        title: Text(f.food.name),
                        value: _picked.contains(f.id),
                        onChanged: (v) => setState(
                          () => v == true
                              ? _picked.add(f.id)
                              : _picked.remove(f.id),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

/// Weekdays across, meals down: tap a cell to mark the meal eaten out.
class _OutGrid extends StatelessWidget {
  const _OutGrid({
    required this.slots,
    required this.out,
    required this.onToggle,
  });
  final List<MealSlot> slots;
  final Set<(int, MealSlot)> out;
  final void Function((int, MealSlot)) onToggle;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    return Column(
      spacing: 4,
      children: [
        Row(
          children: [
            const SizedBox(width: 76),
            for (var w = 1; w <= 7; w++)
              Expanded(
                child: Text(
                  weekdayShort(w),
                  textAlign: TextAlign.center,
                  style: text.labelSmall,
                ),
              ),
          ],
        ),
        for (final s in slots)
          Row(
            children: [
              SizedBox(
                width: 76,
                child: Text(slotName(s), style: text.bodySmall),
              ),
              for (var w = 1; w <= 7; w++)
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.all(2),
                    child: Semantics(
                      label:
                          '${weekdayName(w)} ${slotName(s)}, '
                          '${out.contains((w, s)) ? 'eating out' : 'cooking'}',
                      button: true,
                      selected: out.contains((w, s)),
                      excludeSemantics: true,
                      child: InkWell(
                        borderRadius: BorderRadius.circular(8),
                        onTap: () => onToggle((w, s)),
                        child: Container(
                          height: 44,
                          decoration: BoxDecoration(
                            color: out.contains((w, s))
                                ? scheme.primary
                                : context.colors.background,
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: context.colors.border),
                          ),
                          child: out.contains((w, s))
                              ? Icon(
                                  Icons.storefront,
                                  size: 16,
                                  color: scheme.onPrimary,
                                )
                              : null,
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
      ],
    );
  }
}

class _NumberField extends StatelessWidget {
  const _NumberField({
    required this.label,
    required this.value,
    required this.onChanged,
    this.decimals = false,
  });
  final String label;
  final double value;
  final ValueChanged<double> onChanged;
  final bool decimals;

  @override
  Widget build(BuildContext context) => Expanded(
    child: TextFormField(
      initialValue: decimals
          ? value.toStringAsFixed(2)
          : value.round().toString(),
      keyboardType: TextInputType.numberWithOptions(decimal: decimals),
      inputFormatters: [
        FilteringTextInputFormatter.allow(RegExp(decimals ? r'[\d.]' : r'\d')),
      ],
      decoration: InputDecoration(labelText: label, isDense: true),
      onChanged: (s) {
        final v = double.tryParse(s);
        if (v != null && v >= 0) onChanged(v);
      },
    ),
  );
}
