import 'package:clock/clock.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/providers.dart';
import '../../data/adaptive_queries.dart';
import '../../data/database.dart';
import '../../data/queries.dart';
import '../../domain/adaptive.dart';
import '../../domain/progress.dart';
import '../../domain/targets.dart';
import '../../domain/training.dart';
import '../../theme/app_theme.dart';
import '../common/load_state.dart';
import '../common/widgets.dart';
import '../onboarding/goal_screen.dart';
import '../plan/plan_setup_screen.dart';
import '../progress/weight_chart.dart';
import 'check_in_history_screen.dart';

int _to10(double v) => (v / 10).round() * 10;

/// "You burn about 2,320 kcal a day (the starting guess was 2,200)."
String burnSentence(CheckInEstimate e) =>
    'You burn about ${kcal(_to10(e.burnKcal))} a day (the starting guess was '
    '${groupDigits(_to10(e.formulaBurnKcal))}).';

/// The estimate in three plain lines (D3).
List<String> burnWorking(CheckInEstimate e) {
  final perDay = _to10((e.trendKgPerWeek * kcalPerKg / 7).abs());
  final kg = e.trendKgPerWeek.abs().toStringAsFixed(2);
  return [
    'You ate about ${groupDigits(_to10(e.avgIntakeKcal))} kcal a day.',
    if (perDay == 0)
      'Your weight held steady.'
    else
      'Your weight ${e.trendKgPerWeek < 0 ? 'fell' : 'rose'} $kg kg a week, '
          'about ${groupDigits(perDay)} kcal a day.',
    if (_to10(e.measuredBurnKcal) == _to10(e.burnKcal))
      'So you burn about ${groupDigits(_to10(e.burnKcal))}.'
    else
      'That points to ${groupDigits(_to10(e.measuredBurnKcal))}. We moved '
          'part of the way there from ${groupDigits(_to10(e.previousBurnKcal))}'
          ', so one odd month can\'t swing it.',
  ];
}

/// "14 weigh-ins and 24 full days: a good estimate."
String dataQuality(CheckIn c) =>
    '${c.weighIns} weigh-ins and ${c.completeDays} full days: a '
    '${c.goodData ? 'good' : 'rough'} estimate.';

/// What a change of [kcalChange] a day costs at [per1000] ringgit for
/// 1,000 kcal; null when it's under 5 sen.
String? costSentence(int kcalChange, double per1000) {
  final change = kcalChange * per1000 / 1000;
  if (change.abs() < 0.05) return null;
  final less = change < 0;
  return '${groupDigits(kcalChange.abs())} kcal ${less ? 'less' : 'more'} is '
      'about ${rm(change.abs())} ${less ? 'less' : 'more'} a day at what '
      'your food usually costs.';
}

/// The weekly check-in (item 16): the new target, how it was worked out
/// and what it costs. With [CheckInScreen.past], one from the history.
class CheckInScreen extends ConsumerStatefulWidget {
  const CheckInScreen({super.key}) : pastId = null;
  const CheckInScreen.past(String this.pastId, {super.key});

  final String? pastId;

  @override
  ConsumerState<CheckInScreen> createState() => _CheckInScreenState();
}

class _CheckInScreenState extends ConsumerState<CheckInScreen> {
  /// Held for as long as the page is open, past midnight too.
  final _today = isoDay(clock.now());
  bool _saving = false;

  Future<void> _answer(CheckIn c, CheckInOutcome outcome) async {
    setState(() => _saving = true);
    final goal = ref.read(targetsInForceProvider(null))!.goal;
    await ref
        .read(databaseProvider)
        .recordCheckIn(c, goalId: goal.id, today: _today, outcome: outcome);
    if (!mounted) return;
    final replan =
        outcome == CheckInOutcome.accepted &&
        c.changes &&
        ref.read(followedPlanProvider).value != null &&
        await _askToReplan(c.current.kcal);
    if (!mounted) return;
    final navigator = Navigator.of(context);
    if (replan) {
      await navigator.pushReplacement(
        MaterialPageRoute<void>(builder: (_) => const PlanSetupScreen()),
      );
    } else if (ModalRoute.of(context)?.isCurrent ?? false) {
      // Not if a tapped reminder closed this screen along with the question:
      // that pop would close the app's own screen.
      navigator.pop();
    }
  }

  Future<bool> _askToReplan(int oldKcal) async =>
      await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Re-Plan Your Meals?'),
          content: Text(
            'The meal plan you follow was made for ${kcal(oldKcal)} a day.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text('Not Now'),
            ),
            FilledButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: const Text('Re-Plan'),
            ),
          ],
        ),
      ) ??
      false;

  @override
  Widget build(BuildContext context) {
    // Loaded before it's needed when the check-in is accepted.
    ref.watch(followedPlanProvider);
    final checkIns = ref.watch(checkInsProvider).value;
    final past = checkIns?.where((a) => a.id == widget.pastId).firstOrNull;
    final c = widget.pastId == null
        ? ref.watch(checkInProvider(_today))
        : past == null
        ? null
        : checkInOf(past);
    final current = ref.watch(targetsInForceProvider(null));
    final goal = past == null
        ? current?.goal
        : ref
              .watch(goalsProvider)
              .value
              ?.where((g) => g.id == past.goalId)
              .firstOrNull;
    if (c == null || goal == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Weekly Check-In')),
        body: LoadingOrFailed(
          'Your check-in',
          states: [
            ref.watch(checkInsProvider),
            ref.watch(goalsProvider),
            ref.watch(profileProvider),
            ref.watch(pausesProvider),
          ],
        ),
      );
    }

    final e = c.estimate;
    final live = past == null;
    return Scaffold(
      appBar: AppBar(title: const Text('Weekly Check-In')),
      bottomNavigationBar: live && e != null
          ? _Answers(
              checkIn: c,
              onAnswer: _saving ? null : (outcome) => _answer(c, outcome),
            )
          : null,
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: [
          if (past != null) ...[
            _PastHeader(
              past,
              onUndo: current?.adjustment?.id == past.id && c.changes
                  ? () => ref.read(databaseProvider).undoCheckIn(past.id)
                  : null,
            ),
            const SizedBox(height: 12),
          ],
          _TargetCard(checkIn: c, outcome: past?.outcome),
          const SizedBox(height: 12),
          if (e != null) ...[
            _WhyCard(
              checkIn: c,
              estimate: e,
              goal: goal,
              onChangeGoal: live ? goalEditor(context, ref) : null,
            ),
            const SizedBox(height: 12),
          ],
          _WindowCard(checkIn: c),
          if (c.changes) _CostCard(checkIn: c),
        ],
      ),
    );
  }
}

/// A saved check-in, as it was worked out.
CheckIn checkInOf(TargetAdjustment a) => CheckIn(
  windowStart: a.windowStart,
  windowEnd: a.windowEnd,
  weighIns: a.weighIns,
  completeDays: a.completeDays,
  current: oldTargetsOf(a),
  next: newTargetsOf(a),
  reason: a.reason,
  estimate: switch (a) {
    TargetAdjustment(
      :final avgIntakeKcal?,
      :final trendKgPerWeek?,
      :final trendWeightKg?,
      :final measuredBurnKcal?,
      :final previousBurnKcal?,
      :final burnKcal?,
      :final formulaBurnKcal?,
    ) =>
      CheckInEstimate(
        avgIntakeKcal: avgIntakeKcal,
        trendKgPerWeek: trendKgPerWeek,
        trendWeightKg: trendWeightKg,
        measuredBurnKcal: measuredBurnKcal,
        previousBurnKcal: previousBurnKcal,
        burnKcal: burnKcal,
        formulaBurnKcal: formulaBurnKcal,
      ),
    _ => null,
  },
);

/// The buttons under a check-in that waits for an answer.
class _Answers extends StatelessWidget {
  const _Answers({required this.checkIn, required this.onAnswer});
  final CheckIn checkIn;
  final ValueChanged<CheckInOutcome>? onAnswer;

  @override
  Widget build(BuildContext context) {
    VoidCallback? answer(CheckInOutcome o) =>
        onAnswer == null ? null : () => onAnswer!(o);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: context.colors.surface,
        border: Border(top: BorderSide(color: context.colors.border)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              FilledButton(
                onPressed: answer(CheckInOutcome.accepted),
                child: Text(checkIn.changes ? 'Use New Target' : 'Done'),
              ),
              Wrap(
                alignment: WrapAlignment.center,
                spacing: 8,
                children: [
                  if (checkIn.changes)
                    TextButton(
                      onPressed: answer(CheckInOutcome.kept),
                      child: const Text('Keep Current'),
                    ),
                  TextButton(
                    onPressed: answer(CheckInOutcome.skipped),
                    child: const Text('Skip This Week'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PastHeader extends StatelessWidget {
  const _PastHeader(this.adjustment, {required this.onUndo});
  final TargetAdjustment adjustment;

  /// Null unless its targets are the ones in use.
  final VoidCallback? onUndo;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(checkInDate(adjustment.date), style: text.titleMedium),
              Text(checkInResult(adjustment), style: text.bodySmall),
            ],
          ),
        ),
        if (onUndo != null)
          TextButton(onPressed: onUndo, child: const Text('Undo')),
      ],
    );
  }
}

/// The headline: the target and the macros that go with it.
class _TargetCard extends StatelessWidget {
  const _TargetCard({required this.checkIn, required this.outcome});
  final CheckIn checkIn;

  /// Null while it waits for an answer.
  final CheckInOutcome? outcome;

  String get _title => switch (outcome) {
    _ when checkIn.estimate == null => 'Your Target Stays',
    CheckInOutcome.kept || CheckInOutcome.skipped => 'Target Kept',
    CheckInOutcome.undone => 'Undone Target',
    _ when !checkIn.changes => 'Your Target Still Fits',
    null => 'New Daily Target',
    CheckInOutcome.accepted || CheckInOutcome.auto => 'Daily Target',
  };

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final muted = text.bodySmall?.copyWith(
      color: context.colors.onHighlightMuted,
    );
    final (now, next) = (checkIn.current, checkIn.next);

    Widget macro(String name, int g, int was) => Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(name, style: muted),
        Text(
          grams(g),
          style: text.titleMedium?.copyWith(color: context.colors.onHighlight),
        ),
        Text(g == was ? 'same' : 'was ${grams(was)}', style: muted),
      ],
    );

    return SectionCard(
      dark: true,
      gap: 14,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(_title, style: muted),
            Text(
              kcal(next.kcal),
              style: text.displaySmall?.copyWith(
                color: context.colors.onHighlight,
              ),
            ),
            if (next.kcal != now.kcal)
              Text(
                '${groupDigits((next.kcal - now.kcal).abs())} '
                '${next.kcal < now.kcal ? 'less' : 'more'} than '
                '${kcal(now.kcal)}',
                style: muted,
              ),
          ],
        ),
        Wrap(
          spacing: 28,
          runSpacing: 10,
          children: [
            macro('Protein', next.proteinG, now.proteinG),
            macro('Carbs', next.carbG, now.carbG),
            macro('Fat', next.fatG, now.fatG),
          ],
        ),
      ],
    );
  }
}

/// Why: the pace, the burn in one line, and its working on request.
class _WhyCard extends StatefulWidget {
  const _WhyCard({
    required this.checkIn,
    required this.estimate,
    required this.goal,
    required this.onChangeGoal,
  });
  final CheckIn checkIn;
  final CheckInEstimate estimate;
  final Goal goal;
  final VoidCallback? onChangeGoal;

  @override
  State<_WhyCard> createState() => _WhyCardState();
}

class _WhyCardState extends State<_WhyCard> {
  bool _open = false;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final e = widget.estimate;
    final note = switch (widget.checkIn.reason) {
      CheckInReason.stepLimit =>
        'Changes are at most $maxStepKcal kcal a week, so there may be more '
            'next time.',
      CheckInReason.calorieFloor =>
        'This is as low as Pinggan goes by itself. A slower rate would suit '
            'you better.',
      CheckInReason.oddEstimate =>
        'This is far from what\'s usual for your size. Check that your meals '
            'are all logged before you use it.',
      CheckInReason.notEnoughData || null => null,
    };
    return SectionCard(
      gap: 10,
      children: [
        const CardTitle(Icons.insights, 'Why'),
        Text(
          paceSentence(
            widget.goal.type,
            widget.goal.rateKgPerWeek,
            e.trendKgPerWeek,
          ),
          style: text.bodyMedium,
        ),
        Text(burnSentence(e), style: text.bodyMedium),
        if (note != null)
          Text(
            note,
            style: text.bodyMedium?.copyWith(color: context.colors.warning),
          ),
        if (widget.checkIn.reason == CheckInReason.calorieFloor &&
            widget.onChangeGoal != null)
          Align(
            alignment: Alignment.centerLeft,
            child: OutlinedButton(
              onPressed: widget.onChangeGoal,
              child: const Text('Change Goal'),
            ),
          ),
        if (_open)
          for (final (i, line) in burnWorking(e).indexed)
            Text('${i + 1}. $line', style: text.bodySmall),
        Align(
          alignment: Alignment.centerLeft,
          child: TextButton(
            style: TextButton.styleFrom(
              padding: EdgeInsets.zero,
              minimumSize: const Size(48, 48),
            ),
            onPressed: () => setState(() => _open = !_open),
            child: Text(_open ? 'Hide the Working' : 'How Did We Get This?'),
          ),
        ),
      ],
    );
  }
}

/// The days the check-in looked at: weigh-ins with their trend, over what
/// was eaten each day.
class _WindowCard extends ConsumerWidget {
  const _WindowCard({required this.checkIn});
  final CheckIn checkIn;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = Theme.of(context).textTheme;
    final from = checkIn.windowStart;
    // Weigh-ins run to the check-in's own day, meals to the day before.
    final to = addDays(checkIn.windowEnd, 1);
    final range = (from, to);
    final points = [
      for (final w
          in ref.watch(weightsBetweenProvider(range)).value ?? <BodyMetric>[])
        (date: w.date, kg: w.weightKg),
    ];
    final days = intakeDays(
      ref.watch(entriesBetweenProvider(range)).value ?? const [],
      ref.watch(dayMarksProvider(range)).value ?? const [],
      from: from,
      to: checkIn.windowEnd,
    );
    return SectionCard(
      gap: 10,
      children: [
        CardTitle(
          Icons.monitor_weight_outlined,
          'What We Looked At',
          trailing: Text(
            '${shortDate(from)} – ${shortDate(checkIn.windowEnd)}',
            style: text.bodySmall,
          ),
        ),
        if (points.isNotEmpty)
          Semantics(
            label:
                '${points.length} weigh-ins, from ${kgLabel(points.first.kg)} '
                'kg to ${kgLabel(points.last.kg)} kg',
            excludeSemantics: true,
            child: SizedBox(
              height: 128,
              child: WeightChart(
                points: points,
                from: from,
                to: to,
                trend: weightTrend(points),
                plan: null,
              ),
            ),
          ),
        if (days.isNotEmpty) ...[
          Semantics(
            label:
                'Calories on ${days.length} days, '
                '${days.where((d) => d.complete).length} of them full',
            excludeSemantics: true,
            child: SizedBox(
              height: 72,
              child: _IntakeBars(days: days, from: from, to: to),
            ),
          ),
          Text(
            days.any((d) => !d.complete)
                ? 'Calories a day. Faint days aren\'t full, so they\'re left '
                      'out.'
                : 'Calories a day.',
            style: text.bodySmall,
          ),
        ],
        Text(
          checkIn.estimate == null
              ? '${checkIn.weighIns} weigh-ins and ${checkIn.completeDays} '
                    'full days: too few for an estimate.'
              : dataQuality(checkIn),
          style: text.bodySmall,
        ),
      ],
    );
  }
}

class _IntakeBars extends StatelessWidget {
  const _IntakeBars({required this.days, required this.from, required this.to});
  final List<IntakeDay> days;
  final String from;
  final String to;

  @override
  Widget build(BuildContext context) {
    final color = context.colors.kcal;
    final byX = {for (final d in days) daysBetween(from, d.date): d};
    return BarChart(
      BarChartData(
        minY: 0,
        barTouchData: const BarTouchData(enabled: false),
        borderData: FlBorderData(
          show: true,
          border: Border(bottom: BorderSide(color: context.colors.inputBorder)),
        ),
        gridData: const FlGridData(show: false),
        alignment: BarChartAlignment.spaceBetween,
        titlesData: FlTitlesData(
          topTitles: const AxisTitles(),
          rightTitles: const AxisTitles(),
          bottomTitles: const AxisTitles(),
          // Empty, but as wide as the weight chart's, so the days line up.
          leftTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: chartScaled(context, 36),
              getTitlesWidget: (_, _) => const SizedBox.shrink(),
            ),
          ),
        ),
        barGroups: [
          for (var x = 0; x <= daysBetween(from, to); x++)
            BarChartGroupData(
              x: x,
              barRods: [
                BarChartRodData(
                  toY: byX[x]?.kcal ?? 0,
                  width: 6,
                  color: byX[x]?.complete ?? false
                      ? color
                      : color.withValues(alpha: 0.3),
                  borderRadius: BorderRadius.circular(2),
                ),
              ],
            ),
        ],
      ),
    );
  }
}

/// What the change does to the food bill; nothing when there are no
/// prices to go by.
class _CostCard extends ConsumerWidget {
  const _CostCard({required this.checkIn});
  final CheckIn checkIn;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final range = (checkIn.windowStart, checkIn.windowEnd);
    final entries =
        ref.watch(entriesBetweenProvider(range)).value ?? const <MealEntry>[];
    final payments =
        ref.watch(paymentsBetweenProvider(range)).value ??
        const <MealPayment>[];
    final per1000 = rmPer1000Kcal(entries, payments);
    final (now, next) = (checkIn.current, checkIn.next);
    final moreProtein = next.proteinG - now.proteinG;
    final best = moreProtein <= 0
        ? null
        : proteinPerRinggit(entries, payments, limit: 1).firstOrNull;
    final lines = [
      if (per1000 != null) ?costSentence(next.kcal - now.kcal, per1000),
      if (best != null)
        'Cheapest way to the extra ${grams(moreProtein)} of protein: '
            '${best.name}, about ${rm(moreProtein / best.gPerRm)}.',
    ];
    if (lines.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: SectionCard(
        gap: 8,
        children: [
          const CardTitle(Icons.payments_outlined, 'What It Costs'),
          for (final l in lines)
            Text(l, style: Theme.of(context).textTheme.bodyMedium),
        ],
      ),
    );
  }
}
