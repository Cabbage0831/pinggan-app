import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/providers.dart';
import '../../data/database.dart';
import '../../data/progress_queries.dart';
import '../../data/queries.dart';
import '../../domain/pricing.dart';
import '../../domain/progress.dart';
import '../../domain/splits.dart';
import '../../domain/training.dart';
import '../../theme/app_theme.dart';
import '../common/widgets.dart';
import '../shell/home_shell.dart';

/// The lift picked on the strength card; null = the one trained most.
class _PickedLift extends Notifier<String?> {
  @override
  String? build() => null;

  void pick(String id) => state = id;
}

final _pickedLiftProvider = NotifierProvider<_PickedLift, String?>(
  _PickedLift.new,
);

/// Progress (FR-DASH-2, 3): body weight over 4 weeks, calories this week,
/// food spend and the cheapest protein, and a lift's estimated 1RM.
class ProgressScreen extends ConsumerWidget {
  const ProgressScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = Theme.of(context).textTheme;
    final now = DateTime.now();
    final today = isoDay(now);
    final monday = mondayOf(now);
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
    final picked = ref.watch(_pickedLiftProvider);
    if (goal == null) return const Center(child: CircularProgressIndicator());

    final history = oneRmHistory(sets);
    final lift = history.containsKey(picked) ? picked : mainLift(history);

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 24, 16, 24),
        children: [
          Text(
            '${_goalName(goal.type)} · week ${goalWeek(goal.startDate, today)}',
            style: text.bodySmall,
          ),
          const SizedBox(height: 2),
          Text('Progress', style: text.headlineLarge),
          const SizedBox(height: 14),
          _WeightCard(
            points: [for (final w in weights) (date: w.date, kg: w.weightKg)],
            from: window.$1,
            to: today,
            goal: goal,
            onLog: () => _logWeight(context, ref, today, latest?.weightKg),
          ),
          const SizedBox(height: 12),
          _CaloriesCard(
            week: weekIntake(monday, weekEntries),
            today: today,
            goal: goal,
          ),
          const SizedBox(height: 12),
          _SpendCard(
            spent: spendOf(weekEntries, weekPayments).rm,
            pace: spendPace(spendOf(weekEntries, weekPayments).rm, monday, now),
            budgetRm: profile?.weeklyBudgetRm,
            cheapest: cheapestProtein(windowEntries, windowPayments),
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
              child: const Text('Weekly sets per muscle'),
            ),
          ),
        ],
      ),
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

TextStyle? _cardLabel(TextTheme text) =>
    text.labelMedium?.copyWith(color: AppColors.textMuted);

TextStyle? _bigFigure(TextTheme text, {double size = 26}) =>
    text.titleLarge?.copyWith(
      fontFamily: AppFonts.display,
      fontSize: size,
      fontWeight: FontWeight.w600,
    );

const _axisStyle = TextStyle(
  fontFamily: AppFonts.body,
  fontSize: 11,
  color: AppColors.textMuted,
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
                  Text('Body weight · last 4 weeks', style: _cardLabel(text)),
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
        Align(
          alignment: Alignment.centerLeft,
          child: OutlinedButton(
            onPressed: onLog,
            style: OutlinedButton.styleFrom(minimumSize: const Size(44, 44)),
            child: Text(loggedToday ? 'Change today\'s weight' : 'Log weight'),
          ),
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
        color: onTrack ? AppColors.primarySoft : AppColors.userPriceBg,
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
          color: onTrack ? AppColors.primary : AppColors.userPriceText,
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
    var lo = (kgs.reduce((a, b) => a < b ? a : b) - 0.5).floorToDouble();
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
              const FlLine(color: AppColors.divider, strokeWidth: 1),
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
                child: Text(kgLabel(v), style: _axisStyle),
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
                child: Text(shortDate(v == 0 ? from : to), style: _axisStyle),
              ),
            ),
          ),
        ),
        lineBarsData: [
          LineChartBarData(
            spots: spots,
            color: AppColors.primary,
            barWidth: 2.5,
            isStrokeCapRound: true,
            isStrokeJoinRound: true,
            dotData: FlDotData(
              checkToShowDot: (spot, bar) => spot == bar.spots.last,
              getDotPainter: (_, _, _, _) => FlDotCirclePainter(
                radius: 4.5,
                color: AppColors.primary,
                strokeWidth: 0,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Calories Monday to Sunday against the target (FR-DASH-2), with the
/// week's protein average.
class _CaloriesCard extends StatelessWidget {
  const _CaloriesCard({
    required this.week,
    required this.today,
    required this.goal,
  });
  final List<DayIntake> week;
  final String today;
  final Goal goal;

  static const _days = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final avg = weekAverage(week, today);
    final target = goal.kcalTarget.toDouble();
    final top = week.fold(target, (a, d) => d.kcal > a ? d.kcal : a) * 1.15;
    return SectionCard(
      gap: 10,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.baseline,
          textBaseline: TextBaseline.alphabetic,
          children: [
            Expanded(
              child: Text('Calories this week', style: text.titleMedium),
            ),
            if (avg != null)
              Text('avg ${kcal(avg.kcal)}', style: text.bodySmall),
          ],
        ),
        Semantics(
          label: [
            for (final (i, d) in week.indexed)
              if (d.logged) '${_dayNames[i]} ${kcal(d.kcal)}',
          ].join(', ').ifEmpty('Nothing logged this week'),
          excludeSemantics: true,
          child: SizedBox(
            height: 132,
            child: BarChart(
              BarChartData(
                maxY: top,
                minY: 0,
                barTouchData: BarTouchData(enabled: false),
                borderData: FlBorderData(
                  show: true,
                  border: const Border(
                    bottom: BorderSide(color: AppColors.inputBorder),
                  ),
                ),
                gridData: const FlGridData(show: false),
                alignment: BarChartAlignment.spaceAround,
                extraLinesData: ExtraLinesData(
                  horizontalLines: [
                    HorizontalLine(
                      y: target,
                      color: AppColors.text,
                      strokeWidth: 1.25,
                      dashArray: const [4, 4],
                      label: HorizontalLineLabel(
                        show: true,
                        alignment: Alignment.topRight,
                        padding: const EdgeInsets.only(bottom: 4),
                        style: _axisStyle.copyWith(color: AppColors.text),
                        labelResolver: (_) =>
                            'target ${groupDigits(goal.kcalTarget)}',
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
                                ? _axisStyle.copyWith(
                                    color: AppColors.text,
                                    fontWeight: FontWeight.w600,
                                  )
                                : _axisStyle,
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
                            toY: d.kcal,
                            width: 28,
                            color: d.date == today
                                ? AppColors.primaryLight
                                : AppColors.primary,
                            borderRadius: BorderRadius.circular(5),
                          ),
                      ],
                    ),
                ],
              ),
            ),
          ),
        ),
        if (avg != null)
          Text(
            'Protein avg ${grams(avg.proteinG)} of ${goal.proteinG} g',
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
    required this.spent,
    required this.pace,
    required this.budgetRm,
    required this.cheapest,
  });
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
                  Text('Food spend this week', style: _cardLabel(text)),
                  const SizedBox(height: 2),
                  Text(rm(spent), style: _bigFigure(text)),
                ],
              ),
            ),
            Text(
              [
                if (budget != null) 'Budget ${rm(budget)}',
                if (spent > 0) 'on pace for ${rm(pace)}',
              ].join('\n'),
              textAlign: TextAlign.right,
              style: text.bodySmall,
            ),
          ],
        ),
        if (budget != null)
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: (spent / budget).clamp(0, 1).toDouble(),
              minHeight: 8,
              color: spent >= budget
                  ? AppColors.danger
                  : pace > budget
                  ? AppColors.fat
                  : AppColors.text,
              backgroundColor: AppColors.barTrack,
            ),
          ),
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: AppColors.background,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 6,
            children: [
              Text(
                'Cheapest protein you logged · 4 weeks',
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
          Text('Strength · est. 1RM', style: _cardLabel(text)),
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
                  Text('${name(id)} · est. 1RM', style: _cardLabel(text)),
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
                          ? AppColors.primary
                          : AppColors.textMuted,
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
                      'Show another lift',
                      style: text.labelLarge?.copyWith(
                        color: AppColors.primary,
                      ),
                    ),
                    const Icon(Icons.arrow_drop_down, color: AppColors.primary),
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
            color: AppColors.primary,
            barWidth: 2.5,
            isStrokeCapRound: true,
            isStrokeJoinRound: true,
            dotData: FlDotData(
              checkToShowDot: (spot, bar) => spot == bar.spots.last,
              getDotPainter: (_, _, _, _) => FlDotCirclePainter(
                radius: 4,
                color: AppColors.primary,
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
      title: const Text('Today\'s weight'),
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
