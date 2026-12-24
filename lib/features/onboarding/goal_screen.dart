import 'package:clock/clock.dart';
import 'package:drift/drift.dart' show Value;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/providers.dart';
import '../../data/database.dart';
import '../../data/queries.dart';
import '../../data/settings_queries.dart';
import '../../domain/targets.dart';
import '../../theme/app_theme.dart';
import '../common/count_up.dart';
import '../common/widgets.dart';
import 'step_header.dart';

/// Opens [GoalScreen] on the current goal. Null (nothing to open) until
/// the profile and a weight are loaded.
VoidCallback? goalEditor(BuildContext context, WidgetRef ref) {
  final profile = ref.watch(profileProvider).value;
  final weight = ref.watch(latestWeightProvider).value;
  if (profile == null || weight == null) return null;
  return () => Navigator.of(context).push(
    MaterialPageRoute<void>(
      builder: (_) => GoalScreen(
        body: BodyInput(
          sex: profile.sex,
          age: clock.now().year - profile.birthYear,
          heightCm: profile.heightCm,
          weightKg: weight.weightKg,
          activity: profile.activityLevel,
          trainingDays: profile.trainingDaysPerWeek,
        ),
        state: profile.state,
        district: profile.district,
        editing: true,
      ),
    ),
  );
}

/// Onboarding step 3 (FR-ACC-4, 5, 6, 11, 12). Settings opens it with
/// [editing] to change the goal.
class GoalScreen extends ConsumerStatefulWidget {
  const GoalScreen({
    super.key,
    required this.body,
    required this.state,
    required this.district,
    this.budgetRm,
    this.editing = false,
  });
  final BodyInput body;
  final String state;
  final String district;

  /// The weekly food budget from step 2; null for none. Not used when
  /// [editing] (Settings changes the budget on its own).
  final double? budgetRm;

  /// Opened from Settings: starts from the current goal and saves a new
  /// one instead of finishing onboarding.
  final bool editing;

  @override
  ConsumerState<GoalScreen> createState() => _GoalScreenState();
}

class _GoalScreenState extends ConsumerState<GoalScreen> {
  GoalType _type = GoalType.cut;
  double _rate = 0.5;
  bool _custom = false;
  bool _overrideAck = false;
  bool _saving = false;
  final _customRate = TextEditingController();

  static const _presetRates = [0.25, 0.5, 0.75];

  static const _goals = [
    (type: GoalType.bulk, name: 'Bulk', blurb: 'Gain muscle and weight'),
    (type: GoalType.cut, name: 'Cut', blurb: 'Lose fat, keep muscle'),
    (type: GoalType.maintain, name: 'Maintain', blurb: 'Hold your weight'),
    (
      type: GoalType.recomp,
      name: 'Recomp',
      blurb: 'Slow fat loss, build muscle',
    ),
  ];

  @override
  void initState() {
    super.initState();
    final g = widget.editing ? ref.read(activeGoalProvider).value : null;
    if (g != null) {
      _type = g.type;
      _overrideAck = g.limitOverrideAck;
      if (g.type != GoalType.maintain) {
        _rate = g.rateKgPerWeek;
        _custom = !_presetRates.contains(g.rateKgPerWeek);
        if (_custom) _customRate.text = '${g.rateKgPerWeek}';
      }
    }
  }

  @override
  void dispose() {
    _customRate.dispose();
    super.dispose();
  }

  /// The burn learned by the weekly check-ins, which a new goal keeps
  /// (item 16, A12); null in onboarding and with adaptive targets off.
  double? get _learnedBurn => widget.editing
      ? ref.read(learnedBurnProvider(isoDay(clock.now())))
      : null;

  Targets get _targets => computeTargets(
    widget.body,
    GoalInput(type: _type, rateKgPerWeek: _rate, overrideAck: _overrideAck),
    tdeeOverride: _learnedBurn,
  );

  void _pickGoal(GoalType type) => setState(() {
    _type = type;
    _overrideAck = false;
    if (!_custom) {
      _rate = type == GoalType.recomp || type == GoalType.bulk ? 0.25 : 0.5;
    }
  });

  Future<void> _save() async {
    setState(() => _saving = true);
    final t = _targets;
    final today = isoDay(clock.now());
    final db = ref.read(databaseProvider);
    if (widget.editing) {
      await db.saveProfileAndGoal(
        profile: ProfilesCompanion(
          sex: Value(widget.body.sex),
          birthYear: Value(clock.now().year - widget.body.age),
          heightCm: Value(widget.body.heightCm),
          activityLevel: Value(widget.body.activity),
          trainingDaysPerWeek: Value(widget.body.trainingDays),
          state: Value(widget.state),
          district: Value(widget.district),
        ),
        goal: GoalsCompanion.insert(
          type: _type,
          rateKgPerWeek: t.rateKgPerWeek,
          kcalTarget: t.kcal,
          proteinG: t.proteinG,
          carbG: t.carbG,
          fatG: t.fatG,
          startDate: today,
          limitOverrideAck: Value(_overrideAck && t.warnings.isNotEmpty),
        ),
        weightKg: widget.body.weightKg,
      );
      if (mounted) Navigator.of(context).popUntil((r) => r.isFirst);
      return;
    }
    await db.saveOnboarding(
      profile: ProfilesCompanion.insert(
        sex: widget.body.sex,
        birthYear: clock.now().year - widget.body.age,
        heightCm: widget.body.heightCm,
        activityLevel: widget.body.activity,
        trainingDaysPerWeek: widget.body.trainingDays,
        state: widget.state,
        district: widget.district,
        weeklyBudgetRm: Value(widget.budgetRm),
      ),
      goal: GoalsCompanion.insert(
        type: _type,
        rateKgPerWeek: t.rateKgPerWeek,
        kcalTarget: t.kcal,
        proteinG: t.proteinG,
        carbG: t.carbG,
        fatG: t.fatG,
        startDate: today,
        limitOverrideAck: Value(_overrideAck && t.warnings.isNotEmpty),
      ),
      weight: BodyMetricsCompanion.insert(
        date: today,
        weightKg: widget.body.weightKg,
      ),
      gettingStarted: true,
    );
    // The start gate now shows the app; drop the onboarding pages under it.
    if (mounted) Navigator.of(context).popUntil((r) => r.isFirst);
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    // Rebuilds once it has loaded; [_targets] reads it.
    ref.watch(learnedBurnProvider(isoDay(clock.now())));
    final t = _targets;
    final losing = _type == GoalType.cut || _type == GoalType.recomp;

    return Scaffold(
      appBar: AppBar(title: widget.editing ? const Text('Your Goal') : null),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
          children: [
            if (!widget.editing) ...[
              const StepHeader(step: 3, title: 'Your Goal'),
              const SizedBox(height: 16),
            ],
            SectionCard(
              children: [
                // Two cards a row. Each row grows to fit its blurbs (a
                // fixed grid ratio overflowed when they wrapped to two
                // lines on a narrow phone or with larger text), and both
                // cards in a row stay the same height.
                Column(
                  spacing: 8,
                  children: [
                    for (var i = 0; i < _goals.length; i += 2)
                      IntrinsicHeight(
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          spacing: 8,
                          children: [
                            for (final g in _goals.skip(i).take(2))
                              Expanded(
                                child: _GoalCard(
                                  name: g.name,
                                  blurb: g.blurb,
                                  selected: _type == g.type,
                                  onTap: () => _pickGoal(g.type),
                                ),
                              ),
                          ],
                        ),
                      ),
                  ],
                ),
                if (_type != GoalType.maintain) ...[
                  Text('How fast?', style: text.labelMedium),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: [
                      for (final r in _presetRates)
                        ChoiceChip(
                          label: Text('$r kg'),
                          selected: !_custom && _rate == r,
                          showCheckmark: false,
                          onSelected: (_) => setState(() {
                            _custom = false;
                            _rate = r;
                            _overrideAck = false;
                          }),
                        ),
                      ChoiceChip(
                        label: const Text('Custom'),
                        selected: _custom,
                        showCheckmark: false,
                        onSelected: (_) => setState(() => _custom = true),
                      ),
                    ],
                  ),
                  if (_custom)
                    TextField(
                      controller: _customRate,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      decoration: const InputDecoration(
                        suffixText: 'kg per week',
                      ),
                      onChanged: (v) => setState(() {
                        _rate = double.tryParse(v) ?? 0;
                        _overrideAck = false;
                      }),
                    ),
                  Text(
                    losing
                        ? 'Per week. Faster than ${_fmt(maxLossRate(widget.body.weightKg))} kg '
                              '(1% of your weight) needs you to confirm a warning, because it risks losing muscle.'
                        : 'Per week. Above ${_fmt(maxGainRate(widget.body.weightKg))} kg '
                              '(0.5% of your weight) mostly adds fat.',
                    style: text.bodySmall,
                  ),
                ],
              ],
            ),
            if (t.warnings.isNotEmpty) ...[
              const SizedBox(height: 14),
              _Warnings(
                warnings: t.warnings,
                body: widget.body,
                confirmed: _overrideAck,
                onConfirm: (v) => setState(() => _overrideAck = v),
              ),
            ],
            const SizedBox(height: 14),
            _TargetsCard(
              targets: t,
              body: widget.body,
              type: _type,
              learned: _learnedBurn != null,
            ),
          ],
        ),
      ),
      bottomNavigationBar: BottomAction(
        label: widget.editing ? 'Save Goal' : 'Start Tracking',
        onPressed: _saving ? null : _save,
      ),
    );
  }
}

String _fmt(double v) => v.toStringAsFixed(v * 100 % 10 == 0 ? 1 : 2);

class _GoalCard extends StatelessWidget {
  const _GoalCard({
    required this.name,
    required this.blurb,
    required this.selected,
    required this.onTap,
  });
  final String name;
  final String blurb;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Semantics(
      button: true,
      selected: selected,
      child: Material(
        color: selected ? context.colors.brandSoft : context.colors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(
            color: selected ? context.colors.brand : context.colors.inputBorder,
            width: selected ? 2 : 1,
          ),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  name,
                  style: text.titleSmall?.copyWith(
                    color: selected ? context.colors.brand : null,
                  ),
                ),
                Text(
                  blurb,
                  style: text.labelSmall?.copyWith(
                    fontSize: 12,
                    color: selected
                        ? context.colors.brandSoftText
                        : context.colors.textMuted,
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

class _Warnings extends StatelessWidget {
  const _Warnings({
    required this.warnings,
    required this.body,
    required this.confirmed,
    required this.onConfirm,
  });
  final Set<TargetWarning> warnings;
  final BodyInput body;
  final bool confirmed;
  final ValueChanged<bool> onConfirm;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final floor = groupDigits(calorieFloor(body.sex));
    final lines = [
      if (warnings.contains(TargetWarning.lossRateTooFast))
        'Losing more than ${_fmt(maxLossRate(body.weightKg))} kg a week risks losing muscle. '
            '${confirmed ? 'Using your pace.' : 'Your target uses that limit instead.'}',
      if (warnings.contains(TargetWarning.belowCalorieFloor))
        'Eating under $floor kcal a day is hard to do safely without supervision. '
            '${confirmed ? 'Using your target.' : 'Your target is held at $floor kcal.'}',
      if (warnings.contains(TargetWarning.gainRateTooFast))
        'Gaining more than ${_fmt(maxGainRate(body.weightKg))} kg a week mostly adds fat.',
    ];
    final canOverride =
        warnings.contains(TargetWarning.lossRateTooFast) ||
        warnings.contains(TargetWarning.belowCalorieFloor);

    // Material, not a plain box, so the checkbox row's ripple shows.
    return Material(
      color: context.colors.userPriceBg,
      borderRadius: BorderRadius.circular(AppRadii.card),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 6,
          children: [
            for (final l in lines)
              Text(
                l,
                style: text.bodyMedium?.copyWith(
                  color: context.colors.userPriceText,
                ),
              ),
            if (canOverride)
              CheckboxListTile(
                value: confirmed,
                onChanged: (v) => onConfirm(v ?? false),
                contentPadding: EdgeInsets.zero,
                controlAffinity: ListTileControlAffinity.leading,
                title: Text(
                  'I understand the risk. Use my choice anyway.',
                  style: text.bodyMedium,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _TargetsCard extends StatelessWidget {
  const _TargetsCard({
    required this.targets,
    required this.body,
    required this.type,
    required this.learned,
  });
  final Targets targets;
  final BodyInput body;
  final GoalType type;

  /// The burn comes from the user's check-ins, not the formula.
  final bool learned;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final onDark = TextStyle(
      color: context.colors.onHighlightMuted,
      fontSize: 12,
    );
    final burn = (targets.tdee / 10).round() * 10;
    final diff = targets.kcal - burn;
    final diffText = diff == 0
        ? 'the same'
        : '${groupDigits(diff.abs())} ${diff < 0 ? 'below' : 'above'} that';

    Widget macro(String name, int grams, String note) => Expanded(
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: context.colors.highlightRaised,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(name, style: onDark),
            Text(
              '$grams g',
              style: text.titleMedium?.copyWith(
                color: context.colors.onHighlight,
                fontSize: 18,
              ),
            ),
            Text(note, style: onDark.copyWith(fontSize: 12)),
          ],
        ),
      ),
    );

    String perKg(int grams) =>
        '${(grams / body.weightKg).toStringAsFixed(1)} g per kg';

    return SectionCard(
      dark: true,
      gap: 14,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Daily Target',
                    style: TextStyle(
                      color: context.colors.onHighlightMuted,
                      fontSize: 13,
                    ),
                  ),
                  // Counts to the new target as the goal or pace changes.
                  CountUp(
                    value: targets.kcal.toDouble(),
                    format: (v) => '${groupDigits(v.round())} kcal',
                    style: text.displaySmall?.copyWith(
                      color: context.colors.onHighlight,
                    ),
                  ),
                ],
              ),
            ),
            Text(
              'You burn about ${groupDigits(burn)}\n$diffText',
              textAlign: TextAlign.right,
              style: onDark,
            ),
          ],
        ),
        Row(
          spacing: 8,
          children: [
            macro('Protein', targets.proteinG, perKg(targets.proteinG)),
            macro('Carbs', targets.carbG, 'the rest'),
            macro('Fat', targets.fatG, perKg(targets.fatG)),
          ],
        ),
        Text(
          learned
              ? 'What you burn comes from your weekly check-ins.'
              : 'Estimates to start from. You can change them later in '
                    'Settings.',
          style: onDark,
        ),
      ],
    );
  }
}
