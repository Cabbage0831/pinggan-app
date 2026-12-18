import 'package:clock/clock.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/providers.dart';
import '../../data/database.dart';
import '../../data/progress_queries.dart';
import '../../data/queries.dart';
import '../../domain/pricing.dart';
import '../../domain/progress.dart';
import '../../domain/splits.dart';
import '../../domain/targets.dart';
import '../../domain/training.dart';
import '../../theme/app_theme.dart';
import '../common/widgets.dart';
import '../plan/plan_setup_screen.dart';
import '../shell/home_shell.dart';
import 'weigh_ins_screen.dart';
import 'workout_history_screen.dart';

/// The lift picked on the strength card; null = the one trained most.
class _PickedLift extends Notifier<String?> {
  @override
  String? build() => null;

  void pick(String id) => state = id;
}

final _pickedLiftProvider = NotifierProvider<_PickedLift, String?>(
  _PickedLift.new,
);

/// The nutrient on the weekly intake chart; stays put while weeks change.
class _PickedNutrient extends Notifier<Nutrient> {
  @override
  Nutrient build() => Nutrient.kcal;

  void pick(Nutrient n) => state = n;
}

final _nutrientProvider = NotifierProvider<_PickedNutrient, Nutrient>(
  _PickedNutrient.new,
);

/// The week shown on the weekly cards: 0 = this week, -1 = last week, …
class _WeekOffset extends Notifier<int> {
  @override
  int build() => 0;

  void back() => state--;
  void forward() => state = state < 0 ? state + 1 : 0;
}

final _weekOffsetProvider = NotifierProvider<_WeekOffset, int>(_WeekOffset.new);

/// "24–30 Nov", or "27 Oct – 2 Nov" across a month.
String _weekRange(DateTime monday) {
  final sunday = DateTime(monday.year, monday.month, monday.day + 6);
  if (monday.month == sunday.month) {
    return '${monday.day}–${DateFormat('d MMM').format(sunday)}';
  }
  final f = DateFormat('d MMM');
  return '${f.format(monday)} – ${f.format(sunday)}';
}

/// Progress (FR-DASH-2, 3): body weight over 4 weeks, calories this week,
/// food spend and the cheapest protein, and a lift's estimated 1RM.
class ProgressScreen extends ConsumerWidget {
  const ProgressScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = Theme.of(context).textTheme;
    final now = clock.now();
    final today = isoDay(now);
    final offset = ref.watch(_weekOffsetProvider);
    final thisWeek = offset == 0;
    final thisMonday = mondayOf(now);
    final monday = DateTime(
      thisMonday.year,
      thisMonday.month,
      thisMonday.day + 7 * offset,
    );
    final week = (isoDay(monday), isoDay(monday.add(const Duration(days: 6))));
    final window = (
      isoDay(DateTime(now.year, now.month, now.day - progressWindowDays + 1)),
      today,
    );
    final strengthFrom = isoDay(
      DateTime(now.year, now.month, now.day - strengthWindowDays + 1),
    );

    final goal = ref.watch(activeGoalProvider).value;
    final profile = ref.watch(profileProvider).value;
    final weights =
        ref.watch(weightsBetweenProvider(window)).value ?? const <BodyMetric>[];
    final latest = ref.watch(latestWeightProvider).value;
    final weekEntries =
        ref.watch(entriesBetweenProvider(week)).value ?? const <MealEntry>[];
    final weekPayments =
        ref.watch(paymentsBetweenProvider(week)).value ?? const <MealPayment>[];
    final windowEntries =
        ref.watch(entriesBetweenProvider(window)).value ?? const <MealEntry>[];
    final windowPayments =
        ref.watch(paymentsBetweenProvider(window)).value ??
        const <MealPayment>[];
    final sets =
        ref.watch(setsSinceProvider(strengthFrom)).value ?? const <DatedSet>[];
    final exercises =
        ref.watch(exercisesProvider).value ?? const <String, Exercise>{};
    final workouts =
        ref.watch(workoutHistoryProvider).value ?? const <SessionLog>[];
    final picked = ref.watch(_pickedLiftProvider);
    if (goal == null) return const Center(child: CircularProgressIndicator());

    final history = oneRmHistory(sets);
    final lift = history.containsKey(picked) ? picked : mainLift(history);

    return TabPage(
      shown: ref.watch(homeTabProvider) == HomeShell.progressTab,
      header: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // As on Workout: the plan is the title ("Cut"), shrunk
                // if the week switcher leaves too little room, and the
                // week of it goes under.
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(_goalName(goal.type), style: text.headlineLarge),
                ),
                const SizedBox(height: 2),
                Text(
                  'Week ${goalWeek(goal.startDate, today)}',
                  style: text.titleMedium,
                ),
              ],
            ),
          ),
          _WeekSwitcher(
            label: _weekRange(monday),
            onBack: ref.read(_weekOffsetProvider.notifier).back,
            onForward: thisWeek
                ? null
                : ref.read(_weekOffsetProvider.notifier).forward,
          ),
        ],
      ),
      children: [
        _WeightCard(
          points: [for (final w in weights) (date: w.date, kg: w.weightKg)],
          from: window.$1,
          to: today,
          goal: goal,
          onLog: () => _logWeight(context, ref, today, latest?.weightKg),
        ),
        const SizedBox(height: 12),
        _IntakeCard(
          week: weekIntake(monday, weekEntries),
          today: today,
          goal: goal,
          // With "More on Training Days", the line is the week's average.
          cycling: ref.watch(dayTargetsProvider(1))?.kind != DayKind.flat,
          thisWeek: thisWeek,
          nutrient: ref.watch(_nutrientProvider),
          onPick: ref.read(_nutrientProvider.notifier).pick,
        ),
        const SizedBox(height: 12),
        _SpendCard(
          thisWeek: thisWeek,
          spent: spendOf(weekEntries, weekPayments).rm,
          pace: spendPace(spendOf(weekEntries, weekPayments).rm, monday, now),
          budgetRm: profile?.weeklyBudgetRm,
          cheapest: cheapestProtein(windowEntries, windowPayments),
          onPlan: () => openMealPlans(context, ref),
        ),
        const SizedBox(height: 12),
        _WorkoutsCard(
          thisWeek: thisWeek,
          logs: [
            for (final l in workouts)
              if (l.session.date.compareTo(week.$1) >= 0 &&
                  l.session.date.compareTo(week.$2) <= 0)
                l,
          ],
          library: exercises,
        ),
        const SizedBox(height: 12),
        _StrengthCard(
          lift: lift,
          history: history,
          exercises: exercises,
          onPick: ref.read(_pickedLiftProvider.notifier).pick,
        ),
        const SizedBox(height: 4),
        Align(
          alignment: Alignment.centerLeft,
          child: TextButton(
            onPressed: () =>
                ref.read(homeTabProvider.notifier).show(HomeShell.workoutTab),
            child: const Text('Weekly Sets per Muscle'),
          ),
        ),
      ],
    );
  }

  static String _goalName(GoalType t) => switch (t) {
    GoalType.bulk => 'Bulk',
    GoalType.cut => 'Cut',
    GoalType.maintain => 'Maintain',
    GoalType.recomp => 'Recomp',
  };

  Future<void> _logWeight(
    BuildContext context,
    WidgetRef ref,
    String today,
    double? current,
  ) async {
    final kg = await showDialog<double>(
      context: context,
      builder: (_) => _WeightDialog(current: current),
    );
    if (kg == null) return;
    await ref.read(databaseProvider).saveWeight(date: today, kg: kg);
  }
}

TextStyle? _bigFigure(TextTheme text, {double size = 26}) =>
    text.titleLarge?.copyWith(
      fontFamily: AppFonts.display,
      fontSize: size,
      fontWeight: FontWeight.w600,
    );

TextStyle _axisStyle(BuildContext context) => TextStyle(
  fontFamily: AppFonts.body,
  fontSize: 12,
  color: context.colors.textMuted,
);

/// Body weight, last 4 weeks (FR-DASH-2), with a way to weigh in
/// (FR-ACC-8).
class _WeightCard extends StatelessWidget {
  const _WeightCard({
    required this.points,
    required this.from,
    required this.to,
    required this.goal,
    required this.onLog,
  });
  final List<WeightPoint> points;
  final String from;
  final String to;
  final Goal goal;
  final VoidCallback onLog;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final rate = kgPerWeek(points);
    final pace = rate == null
        ? null
        : paceFor(goal.type, goal.rateKgPerWeek, rate);
    final loggedToday = points.isNotEmpty && points.last.date == to;
    return SectionCard(
      gap: 10,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const CardTitle(
                    Icons.monitor_weight_outlined,
                    'Body Weight · Last 4 Weeks',
                  ),
                  const SizedBox(height: 2),
                  Text(
                    points.isEmpty ? '–' : '${kgLabel(points.last.kg)} kg',
                    style: _bigFigure(text),
                  ),
                ],
              ),
            ),
            if (pace != null) _PacePill(pace),
          ],
        ),
        if (points.isNotEmpty)
          Semantics(
            label: points.length == 1
                ? 'One weigh-in: ${kgLabel(points.first.kg)} kg'
                : 'Weight went from ${kgLabel(points.first.kg)} kg to '
                      '${kgLabel(points.last.kg)} kg',
            excludeSemantics: true,
            child: SizedBox(
              height: 128,
              child: _WeightChart(points: points, from: from, to: to),
            ),
          ),
        Text(switch (rate) {
          null when points.isEmpty => 'No weigh-ins in the last 4 weeks.',
          null => 'Weigh in over a week or more to see your trend.',
          final r => paceSentence(goal.type, goal.rateKgPerWeek, r),
        }, style: text.bodySmall),
        Wrap(
          spacing: 8,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            OutlinedButton(
              onPressed: onLog,
              child: Text(
                loggedToday ? 'Change Today\'s Weight' : 'Log Weight',
              ),
            ),
            // Every weigh-in, to fix or delete one.
            TextButton(
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute<void>(builder: (_) => const WeighInsScreen()),
              ),
              child: const Text('All Weigh-Ins'),
            ),
          ],
        ),
      ],
    );
  }
}

class _PacePill extends StatelessWidget {
  const _PacePill(this.pace);
  final Pace pace;

  @override
  Widget build(BuildContext context) {
    final onTrack = pace == Pace.onTrack;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: onTrack
            ? Theme.of(context).colorScheme.primaryContainer
            : context.colors.userPriceBg,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        switch (pace) {
          Pace.onTrack => 'On track',
          Pace.tooSlow => 'Slower than planned',
          Pace.tooFast => 'Faster than planned',
        },
        style: Theme.of(context).textTheme.labelMedium?.copyWith(
          fontSize: 12,
          color: onTrack
              ? Theme.of(context).colorScheme.primary
              : context.colors.userPriceText,
        ),
      ),
    );
  }
}

class _WeightChart extends StatelessWidget {
  const _WeightChart({
    required this.points,
    required this.from,
    required this.to,
  });
  final List<WeightPoint> points;
  final String from;
  final String to;

  @override
  Widget build(BuildContext context) {
    final kgs = points.map((p) => p.kg);
    final lo = (kgs.reduce((a, b) => a < b ? a : b) - 0.5).floorToDouble();
    var hi = (kgs.reduce((a, b) => a > b ? a : b) + 0.5).ceilToDouble();
    if (hi - lo < 2) hi = lo + 2;
    final step = ((hi - lo) / 2).ceilToDouble();
    hi = lo + step * 2;
    final lastX = daysBetween(from, to).toDouble();
    final spots = [
      for (final p in points)
        FlSpot(daysBetween(from, p.date).toDouble(), p.kg),
    ];
    return LineChart(
      LineChartData(
        minX: 0,
        maxX: lastX,
        minY: lo,
        maxY: hi,
        lineTouchData: const LineTouchData(enabled: false),
        borderData: FlBorderData(show: false),
        gridData: FlGridData(
          drawVerticalLine: false,
          horizontalInterval: step,
          getDrawingHorizontalLine: (_) =>
              FlLine(color: context.colors.divider, strokeWidth: 1),
        ),
        titlesData: FlTitlesData(
          topTitles: const AxisTitles(),
          rightTitles: const AxisTitles(),
          leftTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 28,
              interval: step,
              getTitlesWidget: (v, meta) => SideTitleWidget(
                meta: meta,
                child: Text(kgLabel(v), style: _axisStyle(context)),
              ),
            ),
          ),
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 22,
              interval: lastX,
              getTitlesWidget: (v, meta) => SideTitleWidget(
                meta: meta,
                fitInside: SideTitleFitInsideData.fromTitleMeta(meta),
                child: Text(
                  shortDate(v == 0 ? from : to),
                  style: _axisStyle(context),
                ),
              ),
            ),
          ),
        ),
        lineBarsData: [
          LineChartBarData(
            spots: spots,
            color: Theme.of(context).colorScheme.primary,
            barWidth: 2.5,
            isStrokeCapRound: true,
            isStrokeJoinRound: true,
            dotData: FlDotData(
              checkToShowDot: (spot, bar) => spot == bar.spots.last,
              getDotPainter: (_, _, _, _) => FlDotCirclePainter(
                radius: 4.5,
                color: Theme.of(context).colorScheme.primary,
                strokeWidth: 0,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// "‹ 24–30 Nov ›": steps the weekly cards back and forth. [onForward] is
/// null on the current week, as there's nothing after it.
class _WeekSwitcher extends StatelessWidget {
  const _WeekSwitcher({
    required this.label,
    required this.onBack,
    required this.onForward,
  });
  final String label;
  final VoidCallback onBack;
  final VoidCallback? onForward;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        IconButton(
          tooltip: 'Previous week',
          iconSize: 30,
          icon: const Icon(Icons.chevron_left),
          onPressed: onBack,
        ),
        Text(label, style: text.titleMedium),
        IconButton(
          tooltip: 'Next week',
          iconSize: 30,
          icon: const Icon(Icons.chevron_right),
          onPressed: onForward,
        ),
      ],
    );
  }
}

/// Calories, protein, carbs or fat, Monday to Sunday, against the day's
/// target (FR-DASH-2). The calories view also shows the protein average.
class _IntakeCard extends StatelessWidget {
  const _IntakeCard({
    required this.week,
    required this.today,
    required this.goal,
    required this.cycling,
    required this.thisWeek,
    required this.nutrient,
    required this.onPick,
  });
  final List<DayIntake> week;
  final String today;
  final Goal goal;

  /// Calories and carbs change by training day, so their line is the
  /// week's average target.
  final bool cycling;
  final bool thisWeek;
  final Nutrient nutrient;
  final ValueChanged<Nutrient> onPick;

  static const _days = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];

  static String _name(Nutrient n) => switch (n) {
    Nutrient.kcal => 'Calories',
    Nutrient.protein => 'Protein',
    Nutrient.carbs => 'Carbs',
    Nutrient.fat => 'Fat',
  };

  /// Protein shares the brand green with calories (as on Home).
  static Color _color(PingganColors c, Nutrient n) => switch (n) {
    Nutrient.kcal => c.kcal,
    Nutrient.protein => c.protein,
    Nutrient.carbs => c.carbs,
    Nutrient.fat => c.fat,
  };

  /// Today's bar is lighter: the day is still filling up.
  static Color _todayColor(PingganColors c, Nutrient n) => switch (n) {
    Nutrient.kcal || Nutrient.protein => c.brandLight,
    _ => _color(c, n).withValues(alpha: 0.4),
  };

  String _amount(num v) => nutrient == Nutrient.kcal ? kcal(v) : grams(v);

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final n = nutrient;
    final avg = weekAverage(week, today, n);
    final target = n.targetOf(goal).toDouble();
    final top = week.fold(target, (a, d) => n.of(d) > a ? n.of(d) : a) * 1.15;
    final proteinAvg = n == Nutrient.kcal
        ? weekAverage(week, today, Nutrient.protein)
        : null;
    return SectionCard(
      gap: 10,
      children: [
        CardTitle(
          Icons.bar_chart,
          thisWeek ? '${_name(n)} This Week' : _name(n),
          trailing: avg == null
              ? null
              : Text('avg ${_amount(avg)}', style: text.bodySmall),
        ),
        Wrap(
          spacing: 6,
          runSpacing: 6,
          children: [
            for (final m in Nutrient.values)
              ChoiceChip(
                label: Text(_name(m)),
                selected: m == n,
                showCheckmark: false,
                visualDensity: VisualDensity.compact,
                onSelected: (_) => onPick(m),
              ),
          ],
        ),
        Semantics(
          label:
              [
                    for (final (i, d) in week.indexed)
                      if (d.logged) '${_dayNames[i]} ${_amount(n.of(d))}',
                  ]
                  .join(', ')
                  .ifEmpty(
                    thisWeek ? 'Nothing logged this week' : 'Nothing logged',
                  ),
          excludeSemantics: true,
          child: SizedBox(
            height: 132,
            // The bars grow from zero when the chart appears (t: 0 → 1);
            // after that fl_chart glides them to new values (nutrient,
            // week) with the same timing as every other bar.
            child: AnimatedFill(
              value: 1,
              builder: (context, t) => BarChart(
                duration: t < 1 ? Duration.zero : fillDuration,
                curve: fillCurve,
                BarChartData(
                  maxY: top,
                  minY: 0,
                  barTouchData: const BarTouchData(enabled: false),
                  borderData: FlBorderData(
                    show: true,
                    border: Border(
                      bottom: BorderSide(color: context.colors.inputBorder),
                    ),
                  ),
                  gridData: const FlGridData(show: false),
                  alignment: BarChartAlignment.spaceAround,
                  extraLinesData: ExtraLinesData(
                    horizontalLines: [
                      HorizontalLine(
                        y: target,
                        color: context.colors.text,
                        strokeWidth: 1.25,
                        dashArray: const [4, 4],
                        label: HorizontalLineLabel(
                          show: true,
                          alignment: Alignment.topRight,
                          padding: const EdgeInsets.only(bottom: 4),
                          style: _axisStyle(context)
                              .copyWith(color: context.colors.text),
                          labelResolver: (_) {
                            final word =
                                cycling &&
                                    (n == Nutrient.kcal || n == Nutrient.carbs)
                                ? 'avg target'
                                : 'target';
                            return n == Nutrient.kcal
                                ? '$word ${groupDigits(goal.kcalTarget)}'
                                : '$word ${grams(n.targetOf(goal))}';
                          },
                        ),
                      ),
                    ],
                  ),
                  titlesData: FlTitlesData(
                    topTitles: const AxisTitles(),
                    rightTitles: const AxisTitles(),
                    leftTitles: const AxisTitles(),
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        reservedSize: 22,
                        getTitlesWidget: (v, meta) {
                          final i = v.toInt();
                          final isToday = week[i].date == today;
                          return SideTitleWidget(
                            meta: meta,
                            child: Text(
                              _days[i],
                              style: isToday
                                  ? _axisStyle(context).copyWith(
                                      color: context.colors.text,
                                      fontWeight: FontWeight.w600,
                                    )
                                  : _axisStyle(context),
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                  barGroups: [
                    for (final (i, d) in week.indexed)
                      BarChartGroupData(
                        x: i,
                        barRods: [
                          if (d.logged)
                            BarChartRodData(
                              toY: n.of(d) * t,
                              width: 28,
                              // Today is still filling up: a light fill
                              // with an edge in the full colour, so the
                              // bar still reads at 3:1.
                              color: d.date == today
                                  ? _todayColor(context.colors, n)
                                  : _color(context.colors, n),
                              borderSide: d.date == today
                                  ? BorderSide(
                                      color: _color(context.colors, n),
                                      width: 2,
                                    )
                                  : const BorderSide(
                                      color: Colors.transparent,
                                      width: 0,
                                    ),
                              borderRadius: BorderRadius.circular(5),
                            ),
                        ],
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
        if (proteinAvg != null)
          Text(
            'Protein avg ${grams(proteinAvg)} of ${goal.proteinG} g',
            style: text.bodySmall,
          ),
      ],
    );
  }

  static const _dayNames = [
    'Monday',
    'Tuesday',
    'Wednesday',
    'Thursday',
    'Friday',
    'Saturday',
    'Sunday',
  ];
}

extension on String {
  String ifEmpty(String other) => isEmpty ? other : this;
}

/// Food spend this week against the budget, and the cheapest protein of
/// the last 4 weeks (FR-DASH-2, FR-COST-10, 12).
class _SpendCard extends StatelessWidget {
  const _SpendCard({
    required this.thisWeek,
    required this.spent,
    required this.pace,
    required this.budgetRm,
    required this.cheapest,
    required this.onPlan,
  });
  final VoidCallback onPlan;
  final bool thisWeek;
  final double spent;
  final double pace;
  final double? budgetRm;
  final List<ProteinCost> cheapest;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final budget = budgetRm != null && budgetRm! > 0 ? budgetRm : null;
    return SectionCard(
      gap: 12,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CardTitle(
                    Icons.payments_outlined,
                    thisWeek ? 'Food Spend This Week' : 'Food Spend',
                  ),
                  const SizedBox(height: 2),
                  Text(rm(spent), style: _bigFigure(text)),
                ],
              ),
            ),
            Text(
              [
                if (budget != null) 'Budget ${rm(budget)}',
                if (thisWeek && spent > 0) 'on pace for ${rm(pace)}',
              ].join('\n'),
              textAlign: TextAlign.right,
              style: text.bodySmall,
            ),
          ],
        ),
        if (budget != null)
          FillBar(
            value: spent / budget,
            color: spent >= budget
                ? context.colors.danger
                : thisWeek && pace > budget
                ? context.colors.warning
                : context.colors.text,
          ),
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: context.colors.background,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 6,
            children: [
              Text(
                'Cheapest Protein You Logged · 4 Weeks',
                style: text.labelMedium,
              ),
              if (cheapest.isEmpty)
                Text(
                  'Log foods with a price to compare what 10 g of protein '
                  'costs.',
                  style: text.bodySmall,
                ),
              for (final c in cheapest)
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        c.eatenOut ? '${c.name}, eaten out' : c.name,
                        overflow: TextOverflow.ellipsis,
                        style: text.bodyMedium,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      '${rm(c.per10gRm)} per 10 g',
                      style: text.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
            ],
          ),
        ),
        // The cheapest week that meets the targets (item 14).
        OutlinedButton.icon(
          onPressed: onPlan,
          icon: const Icon(Icons.event_note_outlined),
          label: const Text('Plan My Week'),
        ),
      ],
    );
  }
}

/// The selected week's finished workouts, each with its exercises and top
/// sets, and a way into the full history.
class _WorkoutsCard extends StatelessWidget {
  const _WorkoutsCard({
    required this.thisWeek,
    required this.logs,
    required this.library,
  });
  final bool thisWeek;
  final List<SessionLog> logs;
  final Map<String, Exercise> library;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return SectionCard(
      gap: 4,
      children: [
        CardTitle(
          Icons.fitness_center,
          thisWeek ? 'Workouts This Week' : 'Workouts',
          trailing: logs.isEmpty
              ? null
              : Text(
                  '${logs.length} session${logs.length == 1 ? '' : 's'}',
                  style: text.bodySmall,
                ),
        ),
        if (logs.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Text(
              thisWeek
                  ? 'No workouts finished this week yet.'
                  : 'No workouts that week.',
              style: text.bodySmall,
            ),
          ),
        for (final (i, l) in logs.indexed) ...[
          if (i > 0) const Divider(),
          SessionTile(log: l, library: library, maxExercises: 3),
        ],
        Align(
          alignment: Alignment.centerLeft,
          child: TextButton(
            style: TextButton.styleFrom(
              padding: EdgeInsets.zero,
              minimumSize: const Size(0, 44),
            ),
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => const WorkoutHistoryScreen(),
              ),
            ),
            child: const Text('All Workouts'),
          ),
        ),
      ],
    );
  }
}

/// A lift's estimated 1RM over the last 12 weeks (FR-DASH-3).
class _StrengthCard extends StatelessWidget {
  const _StrengthCard({
    required this.lift,
    required this.history,
    required this.exercises,
    required this.onPick,
  });
  final String? lift;
  final Map<String, List<OneRmPoint>> history;
  final Map<String, Exercise> exercises;
  final ValueChanged<String> onPick;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final id = lift;
    if (id == null) {
      return SectionCard(
        gap: 4,
        children: [
          const CardTitle(Icons.trending_up, 'Strength · Est. 1RM'),
          Text(
            'Finish a workout session with weights to see your strength '
            'trend.',
            style: text.bodySmall,
          ),
        ],
      );
    }
    String name(String id) => exercises[id]?.name ?? 'Exercise';
    final points = history[id]!;
    final change = oneRmChange(points);
    final ids = history.keys.toList()
      ..sort((a, b) => name(a).compareTo(name(b)));
    return SectionCard(
      gap: 4,
      children: [
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CardTitle(Icons.trending_up, '${name(id)} · Est. 1RM'),
                  const SizedBox(height: 2),
                  Text(
                    '${kgLabel((points.last.kg * 10).round() / 10)} kg',
                    style: _bigFigure(text, size: 24),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    change ?? 'First logged ${shortDate(points.first.date)}',
                    style: text.bodySmall?.copyWith(
                      color: change != null && change.startsWith('Up')
                          ? Theme.of(context).colorScheme.primary
                          : context.colors.textMuted,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
            if (points.length >= 2)
              Semantics(
                label:
                    'Estimated 1RM from ${kgLabel(points.first.kg.roundToDouble())} '
                    'to ${kgLabel(points.last.kg.roundToDouble())} kg',
                excludeSemantics: true,
                child: SizedBox(
                  width: 120,
                  height: 40,
                  child: _Sparkline(points),
                ),
              ),
          ],
        ),
        if (ids.length > 1)
          Align(
            alignment: Alignment.centerLeft,
            child: PopupMenuButton<String>(
              tooltip: 'Show another lift',
              onSelected: onPick,
              itemBuilder: (_) => [
                for (final i in ids)
                  PopupMenuItem(value: i, child: Text(name(i))),
              ],
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 44),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'Show Another Lift',
                      style: text.labelLarge?.copyWith(
                        color: Theme.of(context).colorScheme.primary,
                      ),
                    ),
                    Icon(
                      Icons.arrow_drop_down,
                      color: Theme.of(context).colorScheme.primary,
                    ),
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class _Sparkline extends StatelessWidget {
  const _Sparkline(this.points);
  final List<OneRmPoint> points;

  @override
  Widget build(BuildContext context) {
    final first = points.first.date;
    final kgs = points.map((p) => p.kg);
    final lo = kgs.reduce((a, b) => a < b ? a : b);
    final hi = kgs.reduce((a, b) => a > b ? a : b);
    final pad = hi - lo < 1 ? 1.0 : (hi - lo) * 0.2;
    return LineChart(
      LineChartData(
        minY: lo - pad,
        maxY: hi + pad,
        lineTouchData: const LineTouchData(enabled: false),
        borderData: FlBorderData(show: false),
        gridData: const FlGridData(show: false),
        titlesData: const FlTitlesData(show: false),
        lineBarsData: [
          LineChartBarData(
            spots: [
              for (final p in points)
                FlSpot(daysBetween(first, p.date).toDouble(), p.kg),
            ],
            color: Theme.of(context).colorScheme.primary,
            barWidth: 2.5,
            isStrokeCapRound: true,
            isStrokeJoinRound: true,
            dotData: FlDotData(
              checkToShowDot: (spot, bar) => spot == bar.spots.last,
              getDotPainter: (_, _, _, _) => FlDotCirclePainter(
                radius: 4,
                color: Theme.of(context).colorScheme.primary,
                strokeWidth: 0,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Asks for today's weight in kg. Returns null if cancelled.
class _WeightDialog extends StatefulWidget {
  const _WeightDialog({required this.current});
  final double? current;

  @override
  State<_WeightDialog> createState() => _WeightDialogState();
}

class _WeightDialogState extends State<_WeightDialog> {
  // Disposed in dispose(), after the closing animation (see price_dialogs).
  late final _kg = TextEditingController(
    text: widget.current == null ? '' : kgLabel(widget.current!),
  );

  @override
  void dispose() {
    _kg.dispose();
    super.dispose();
  }

  double? get _value {
    final v = double.tryParse(_kg.text.trim());
    // The database accepts 20–400 kg (BodyMetrics).
    return v != null && v >= 20 && v <= 400 ? v : null;
  }

  @override
  Widget build(BuildContext context) {
    final v = _value;
    return AlertDialog(
      title: const Text('Today\'s Weight'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 12,
        children: [
          const Text(
            'Weigh in at the same time each day, e.g. after waking. '
            'One weight a day: saving again replaces it.',
          ),
          TextField(
            controller: _kg,
            autofocus: true,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            inputFormatters: [
              FilteringTextInputFormatter.allow(RegExp(r'[0-9.]')),
            ],
            decoration: InputDecoration(
              labelText: 'Weight',
              suffixText: 'kg',
              errorText: _kg.text.isNotEmpty && v == null
                  ? 'Between 20 and 400 kg'
                  : null,
            ),
            onChanged: (_) => setState(() {}),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: v == null ? null : () => Navigator.of(context).pop(v),
          child: const Text('Save'),
        ),
      ],
    );
  }
}
