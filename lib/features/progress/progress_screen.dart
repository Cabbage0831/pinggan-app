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
import '../common/load_state.dart';
import '../common/chart_tip.dart';
import '../common/empty_state.dart';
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

/// "This Week", "Last Week", "3 Weeks Ago": the week the weekly cards show.
String _weekTitle(int offset) => switch (offset) {
  0 => 'This Week',
  -1 => 'Last Week',
  _ => '${-offset} Weeks Ago',
};

/// "12 Dec · 76.6 kg": the tooltip on a weigh-in.
String weighInTip(WeightPoint p) =>
    '${shortDate(p.date)} · ${kgLabel(p.kg)} kg';

/// "Fri · 1,950 kcal": the tooltip on a day's bar.
String intakeTip(DayIntake d, Nutrient n) {
  final day = DateFormat('EEE').format(DateTime.parse(d.date));
  final v = n.of(d);
  return '$day · ${n == Nutrient.kcal ? kcal(v) : grams(v)}';
}

/// Progress (FR-DASH-2, 3), in two parts. Over Time: body weight (4
/// weeks), protein per ringgit (4 weeks) and a lift's estimated 1RM (12
/// weeks). Then the chosen week, with the switcher right above the cards
/// it moves: calories, food spend and workouts.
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

    final goalState = ref.watch(activeGoalProvider);
    final goal = goalState.value;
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
    if (goal == null) {
      return LoadingOrFailed('Your goal', states: [goalState]);
    }

    final history = oneRmHistory(sets);
    final lift = history.containsKey(picked) ? picked : mainLift(history);
    final spent = spendOf(weekEntries, weekPayments).rm;
    void showTab(int tab) => ref.read(homeTabProvider.notifier).show(tab);

    return TabPage(
      shown: ref.watch(homeTabProvider) == HomeShell.progressTab,
      header: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(_goalName(goal.type), style: text.headlineLarge),
          const SizedBox(height: 2),
          Text(
            'Week ${goalWeek(goal.startDate, today)}',
            style: text.titleMedium,
          ),
        ],
      ),
      children: [
        const _SectionHeader(title: 'Over Time'),
        _WeightCard(
          points: [for (final w in weights) (date: w.date, kg: w.weightKg)],
          from: window.$1,
          to: today,
          goal: goal,
          onLog: () => _logWeight(context, ref, today, latest?.weightKg),
        ),
        const SizedBox(height: 12),
        _ProteinValueCard(
          values: proteinPerRinggit(windowEntries, windowPayments),
          onLogFood: () => showTab(HomeShell.logFoodTab),
        ),
        const SizedBox(height: 12),
        _StrengthCard(
          lift: lift,
          history: history,
          exercises: exercises,
          onPick: ref.read(_pickedLiftProvider.notifier).pick,
          onStart: () => showTab(HomeShell.workoutTab),
        ),
        const SizedBox(height: 24),
        _SectionHeader(
          title: _weekTitle(offset),
          subtitle: _weekRange(monday),
          trailing: _WeekSwitcher(
            onBack: ref.read(_weekOffsetProvider.notifier).back,
            onForward: thisWeek
                ? null
                : ref.read(_weekOffsetProvider.notifier).forward,
          ),
        ),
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
          spent: spent,
          pace: spendPace(spent, monday, now),
          budgetRm: profile?.weeklyBudgetRm,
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
          onStart: () => showTab(HomeShell.workoutTab),
          onSets: () => showTab(HomeShell.workoutTab),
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

/// Chart labels: small, muted, and with digits all one width.
TextStyle _axisStyle(BuildContext context) => TextStyle(
  fontFamily: AppFonts.body,
  fontSize: 12,
  color: context.colors.textMuted,
  fontFeatures: const [FontFeature.tabularFigures()],
);

/// Room for chart labels, grown with the phone's text size so large text
/// isn't cut off.
double _scaled(BuildContext context, double size) =>
    MediaQuery.textScalerOf(context).scale(size);

/// Text on the tooltip bubble of a chart.
TextStyle _tipStyle(BuildContext context) => _axisStyle(context)
    .copyWith(color: context.colors.onHighlight, fontWeight: FontWeight.w600);

/// A heading over a group of cards, with an optional control at the right
/// (the week switcher). It wraps under large text instead of clipping.
/// A section's title, with an optional [subtitle] under it and [trailing]
/// controls pinned to the right. Its height and the controls' place don't
/// change with the length of the text (BUG-032), and a long title wraps on
/// its own side instead of pushing the controls onto a line of their own.
class _SectionHeader extends StatelessWidget {
  const _SectionHeader({required this.title, this.subtitle, this.trailing});
  final String title;
  final String? subtitle;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: 8),
      child: ConstrainedBox(
        // As tall as the controls' buttons, with or without them.
        constraints: const BoxConstraints(minHeight: 48),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Semantics(
                    header: true,
                    child: Text(title, style: text.titleLarge),
                  ),
                  if (subtitle case final sub?)
                    Text(
                      sub,
                      style: text.bodyMedium?.copyWith(
                        color: context.colors.textMuted,
                      ),
                    ),
                ],
              ),
            ),
            ?trailing,
          ],
        ),
      ),
    );
  }
}

/// Body weight, last 4 weeks (FR-DASH-2): each weigh-in as a dot, the
/// fitted trend as a line and the goal's planned pace dashed, with a way
/// to weigh in (FR-ACC-8).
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
    final trend = weightTrend(points);
    final rate = trend == null ? null : trend.kgPerDay * 7;
    final pace = rate == null
        ? null
        : paceFor(goal.type, goal.rateKgPerWeek, rate);
    final plan = planLine(points, goal.type, goal.rateKgPerWeek);
    // Say when the big figure is from, unless it's today or yesterday.
    final stale = points.isNotEmpty && daysBetween(points.last.date, to) > 1;
    final loggedToday = points.isNotEmpty && points.last.date == to;
    final allWeighIns = TextButton(
      onPressed: () => Navigator.of(
        context,
      ).push(MaterialPageRoute<void>(builder: (_) => const WeighInsScreen())),
      child: const Text('All Weigh-Ins'),
    );
    return SectionCard(
      gap: 10,
      children: [
        CardTitle(
          Icons.monitor_weight_outlined,
          'Body Weight',
          trailing: Text('4 Weeks', style: text.bodySmall),
        ),
        if (points.isEmpty) ...[
          EmptyState(
            icon: Icons.scale_outlined,
            message: 'Weigh in to see your trend.',
            action: 'Log Weight',
            onAction: onLog,
          ),
          Align(alignment: Alignment.centerLeft, child: allWeighIns),
        ] else ...[
          Row(
            children: [
              Expanded(
                child: Text(
                  '${kgLabel(points.last.kg)} kg',
                  style: _bigFigure(text),
                ),
              ),
              if (pace != null) _PacePill(pace),
            ],
          ),
          if (stale)
            Text(
              'Last weighed ${shortDate(points.last.date)}',
              style: text.bodySmall,
            ),
          Semantics(
            label: points.length == 1
                ? 'One weigh-in: ${kgLabel(points.first.kg)} kg'
                : 'Weight went from ${kgLabel(points.first.kg)} kg to '
                      '${kgLabel(points.last.kg)} kg',
            excludeSemantics: true,
            child: SizedBox(
              height: 136,
              child: _WeightChart(
                points: points,
                from: from,
                to: to,
                trend: trend,
                plan: plan,
              ),
            ),
          ),
          if (plan != null) const _ChartKey(),
          Text(switch (rate) {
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
              allWeighIns,
            ],
          ),
        ],
      ],
    );
  }
}

/// "On Track", with an icon so it doesn't rely on its colour.
class _PacePill extends StatelessWidget {
  const _PacePill(this.pace);
  final Pace pace;

  @override
  Widget build(BuildContext context) {
    final onTrack = pace == Pace.onTrack;
    final fg = onTrack
        ? Theme.of(context).colorScheme.primary
        : context.colors.userPriceText;
    final (icon, label) = switch (pace) {
      Pace.onTrack => (Icons.check_circle_outline, 'On Track'),
      Pace.tooSlow => (Icons.trending_flat, 'Slower Than Planned'),
      Pace.tooFast => (Icons.bolt, 'Faster Than Planned'),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: onTrack
            ? Theme.of(context).colorScheme.primaryContainer
            : context.colors.userPriceBg,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: 4,
        children: [
          ExcludeSemantics(
            child: Icon(
              icon,
              size: MediaQuery.textScalerOf(context).scale(15),
              color: fg,
            ),
          ),
          Text(
            label,
            style: Theme.of(context).textTheme.labelMedium
                ?.copyWith(fontSize: 12, color: fg),
          ),
        ],
      ),
    );
  }
}

class _WeightChart extends StatelessWidget {
  const _WeightChart({
    required this.points,
    required this.from,
    required this.to,
    required this.trend,
    required this.plan,
  });
  final List<WeightPoint> points;
  final String from;
  final String to;
  final WeightTrend? trend;
  final WeightTrend? plan;

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).colorScheme.primary;
    final first = points.first.date;
    final last = points.last.date;
    double x(String date) => daysBetween(from, date).toDouble();
    List<FlSpot> line(WeightTrend t) => [
      FlSpot(x(first), trendKgOn(t, first)),
      FlSpot(x(last), trendKgOn(t, last)),
    ];
    final trendSpots = trend == null ? null : line(trend!);
    final planSpots = plan == null ? null : line(plan!);
    final axis = weightAxis([
      for (final p in points) p.kg,
      for (final s in [...?trendSpots, ...?planSpots]) s.y,
    ]);
    final lastX = x(to);

    // The weigh-ins as dots only: the line through them is the trend.
    final dots = LineChartBarData(
      spots: [for (final p in points) FlSpot(x(p.date), p.kg)],
      barWidth: 0,
      color: Colors.transparent,
      dotData: FlDotData(
        getDotPainter: (spot, _, bar, i) => i == bar.spots.length - 1
            ? FlDotCirclePainter(radius: 4.5, color: primary, strokeWidth: 0)
            : FlDotCirclePainter(
                radius: 3,
                color: context.colors.surface,
                strokeColor: primary,
                strokeWidth: 1.5,
              ),
      ),
    );
    final bars = [
      if (planSpots != null)
        LineChartBarData(
          spots: planSpots,
          color: context.colors.textMuted,
          barWidth: 1.5,
          dashArray: const [5, 4],
          dotData: const FlDotData(show: false),
        ),
      if (trendSpots != null)
        LineChartBarData(
          spots: trendSpots,
          color: primary,
          barWidth: 2.5,
          isStrokeCapRound: true,
          dotData: const FlDotData(show: false),
        ),
    ];
    // The weigh-in dots are last, so their index is the count before them.
    final dotsIndex = bars.length;
    return ChartTip(
      builder: (context, tip, onTouch) {
        // A tip left from before a weigh-in was deleted shows nothing.
        final i = tip != null && tip < dots.spots.length ? tip : null;
        final shown = dots.copyWith(showingIndicators: [?i]);
        return LineChart(
          LineChartData(
            minX: 0,
            maxX: lastX,
            minY: axis.lo,
            maxY: axis.hi,
            clipData: const FlClipData.none(),
            // Tooltips on a tap or long press only (see ChartTip).
            showingTooltipIndicators: [
              if (i != null)
                ShowingTooltipIndicators([
                  LineBarSpot(shown, dotsIndex, shown.spots[i]),
                ]),
            ],
            lineTouchData: LineTouchData(
              handleBuiltInTouches: false,
              touchCallback: (event, response) => onTouch(
                event,
                response?.lineBarSpots
                    ?.where((s) => s.barIndex == dotsIndex)
                    .firstOrNull
                    ?.spotIndex,
              ),
              touchSpotThreshold: 24,
              getTouchedSpotIndicator: (bar, indexes) => [
                for (final _ in indexes)
                  bar == shown
                      ? TouchedSpotIndicatorData(
                          FlLine(color: context.colors.divider, strokeWidth: 1),
                          FlDotData(
                            getDotPainter: (_, _, _, _) => FlDotCirclePainter(
                              radius: 5,
                              color: primary,
                              strokeWidth: 0,
                            ),
                          ),
                        )
                      : null,
              ],
              touchTooltipData: LineTouchTooltipData(
                getTooltipColor: (_) => context.colors.highlight,
                tooltipBorder: BorderSide(
                  color: context.colors.highlightBorder,
                ),
                fitInsideHorizontally: true,
                fitInsideVertically: true,
                getTooltipItems: (spots) => [
                  for (final s in spots)
                    s.barIndex == dotsIndex
                        ? LineTooltipItem(
                            weighInTip(points[s.spotIndex]),
                            _tipStyle(context),
                          )
                        : null,
                ],
              ),
            ),
            borderData: FlBorderData(show: false),
            gridData: FlGridData(
              drawVerticalLine: false,
              horizontalInterval: axis.step,
              getDrawingHorizontalLine: (_) =>
                  FlLine(color: context.colors.divider, strokeWidth: 1),
            ),
            titlesData: FlTitlesData(
              topTitles: const AxisTitles(),
              rightTitles: const AxisTitles(),
              leftTitles: AxisTitles(
                sideTitles: SideTitles(
                  showTitles: true,
                  reservedSize: _scaled(context, 36),
                  interval: axis.step,
                  getTitlesWidget: (v, meta) => SideTitleWidget(
                    meta: meta,
                    child: Text(kgLabel(v), style: _axisStyle(context)),
                  ),
                ),
              ),
              bottomTitles: AxisTitles(
                sideTitles: SideTitles(
                  showTitles: true,
                  reservedSize: _scaled(context, 22),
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
            lineBarsData: [...bars, shown],
          ),
        );
      },
    );
  }
}

/// What the weight chart's lines mean: "● Weigh-In  ― Trend  - - Plan".
/// Shown once there is a trend (and so a plan line). The chart's own
/// label already reads the numbers out, so this is left out for screen
/// readers.
class _ChartKey extends StatelessWidget {
  const _ChartKey();

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).colorScheme.primary;
    final style = Theme.of(context).textTheme.bodySmall;
    Widget item(CustomPainter sample, String label) => Row(
      mainAxisSize: MainAxisSize.min,
      spacing: 6,
      children: [
        CustomPaint(size: const Size(18, 10), painter: sample),
        Text(label, style: style),
      ],
    );
    return ExcludeSemantics(
      child: Wrap(
        spacing: 16,
        runSpacing: 4,
        children: [
          item(_KeySample.dot(primary, context.colors.surface), 'Weigh-In'),
          item(_KeySample.line(primary), 'Trend'),
          item(_KeySample.dashed(context.colors.textMuted), 'Plan'),
        ],
      ),
    );
  }
}

/// A small sample of a chart mark for [_ChartKey].
class _KeySample extends CustomPainter {
  _KeySample.dot(this.color, Color this.fill) : kind = _Mark.dot;
  _KeySample.line(this.color) : kind = _Mark.line, fill = null;
  _KeySample.dashed(this.color) : kind = _Mark.dashed, fill = null;

  final Color color;
  final Color? fill;
  final _Mark kind;

  @override
  void paint(Canvas canvas, Size size) {
    final mid = size.height / 2;
    final paint = Paint()
      ..color = color
      ..strokeCap = StrokeCap.round;
    switch (kind) {
      case _Mark.dot:
        final c = Offset(size.width / 2, mid);
        canvas.drawCircle(c, 3, Paint()..color = fill!);
        canvas.drawCircle(
          c,
          3,
          paint
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.5,
        );
      case _Mark.line:
        canvas.drawLine(
          Offset(0, mid),
          Offset(size.width, mid),
          paint..strokeWidth = 2.5,
        );
      case _Mark.dashed:
        paint.strokeWidth = 1.5;
        for (var x = 0.0; x < size.width; x += 9) {
          canvas.drawLine(
            Offset(x, mid),
            Offset((x + 5).clamp(0, size.width), mid),
            paint,
          );
        }
    }
  }

  @override
  bool shouldRepaint(_KeySample old) =>
      old.color != color || old.fill != fill || old.kind != kind;
}

enum _Mark { dot, line, dashed }

/// "‹ ›": steps the weekly cards back and forth. [onForward] is null on
/// the current week, as there's nothing after it. The week's dates are the
/// header's subtitle, so these buttons never move.
class _WeekSwitcher extends StatelessWidget {
  const _WeekSwitcher({required this.onBack, required this.onForward});
  final VoidCallback onBack;
  final VoidCallback? onForward;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      IconButton(
        tooltip: 'Previous week',
        iconSize: 28,
        icon: const Icon(Icons.chevron_left),
        onPressed: onBack,
      ),
      IconButton(
        tooltip: 'Next week',
        iconSize: 28,
        icon: const Icon(Icons.chevron_right),
        onPressed: onForward,
      ),
    ],
  );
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
          _name(n),
          trailing: avg == null
              ? null
              : Text('Avg ${_amount(avg)}', style: text.bodySmall),
        ),
        Wrap(
          spacing: 6,
          runSpacing: 6,
          children: [
            for (final m in Nutrient.values)
              ChoiceChip(
                label: Text(_name(m)),
                selected: m == n,
                // A tick as well as the fill: not colour alone.
                showCheckmark: true,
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
              builder: (context, t) => ChartTip(
                builder: (context, tip, onTouch) => BarChart(
                  duration: t < 1 ? Duration.zero : fillDuration,
                  curve: fillCurve,
                  BarChartData(
                    maxY: top,
                    minY: 0,
                    // Tooltips on a tap or long press only (see ChartTip).
                    barTouchData: BarTouchData(
                      handleBuiltInTouches: false,
                      touchCallback: (event, response) =>
                          onTouch(event, response?.spot?.touchedBarGroupIndex),
                      touchTooltipData: BarTouchTooltipData(
                        getTooltipColor: (_) => context.colors.highlight,
                        tooltipBorder: BorderSide(
                          color: context.colors.highlightBorder,
                        ),
                        fitInsideHorizontally: true,
                        fitInsideVertically: true,
                        getTooltipItem: (group, _, _, _) => BarTooltipItem(
                          intakeTip(week[group.x], n),
                          _tipStyle(context),
                        ),
                      ),
                    ),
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
                                      (n == Nutrient.kcal ||
                                          n == Nutrient.carbs)
                                  ? 'Avg Target'
                                  : 'Target';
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
                          reservedSize: _scaled(context, 22),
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
                          showingTooltipIndicators: [
                            if (tip == i && d.logged) 0,
                          ],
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

/// Food spend in the chosen week against the budget (FR-DASH-2,
/// FR-COST-10). Over budget is orange with stripes and says by how much,
/// like the calorie ring: a tracker, not a judge.
class _SpendCard extends StatelessWidget {
  const _SpendCard({
    required this.thisWeek,
    required this.spent,
    required this.pace,
    required this.budgetRm,
    required this.onPlan,
  });
  final VoidCallback onPlan;
  final bool thisWeek;
  final double spent;
  final double pace;
  final double? budgetRm;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final budget = budgetRm != null && budgetRm! > 0 ? budgetRm : null;
    final over = budget != null && spent > budget;
    final heading = budget != null && thisWeek && !over && pace > budget;
    final warning = context.colors.warning;
    return SectionCard(
      gap: 12,
      children: [
        const CardTitle(Icons.payments_outlined, 'Food Spend'),
        // Side by side when there's room; under large text the budget
        // lines go below the total instead of breaking it over two lines.
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.end,
          spacing: 16,
          children: [
            Text(rm(spent), style: _bigFigure(text)),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              mainAxisSize: MainAxisSize.min,
              children: [
                if (budget != null)
                  Text('Budget ${rm(budget)}', style: text.bodySmall),
                if (over)
                  Text(
                    '${rm(spent - budget)} Over',
                    style: text.bodySmall?.copyWith(
                      color: warning,
                      fontWeight: FontWeight.w600,
                    ),
                  )
                else if (thisWeek && spent > 0)
                  Text(
                    'On pace for ${rm(pace)}',
                    style: heading
                        ? text.bodySmall?.copyWith(
                            color: warning,
                            fontWeight: FontWeight.w600,
                          )
                        : text.bodySmall,
                  ),
              ],
            ),
          ],
        ),
        if (budget != null)
          FillBar(
            value: spent / budget,
            color: over || heading
                ? warning
                : Theme.of(context).colorScheme.primary,
            striped: over,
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

/// The foods and meals out that gave the most protein for each ringgit
/// over the last 4 weeks (FR-COST-12): the same g per RM as Today and
/// Log Food, higher is better.
class _ProteinValueCard extends StatelessWidget {
  const _ProteinValueCard({required this.values, required this.onLogFood});
  final List<ProteinValue> values;
  final VoidCallback onLogFood;

  static const _places = ['1st', '2nd', '3rd'];

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return SectionCard(
      gap: 8,
      children: [
        CardTitle(
          Icons.egg_alt_outlined,
          'Protein per Ringgit',
          trailing: Text('4 Weeks', style: text.bodySmall),
        ),
        if (values.isEmpty)
          EmptyState(
            icon: Icons.sell_outlined,
            message:
                'Log foods with a price to see which give you the most '
                'protein for your money.',
            action: 'Log Food',
            onAction: onLogFood,
          )
        else ...[
          Text(
            'Grams of protein for each RM 1. Higher is better.',
            style: text.bodySmall,
          ),
          for (final (i, v) in values.indexed)
            Semantics(
              label:
                  '${i < _places.length ? _places[i] : '${i + 1}th'}, '
                  '${v.name}${v.eatenOut ? ', eaten out' : ''}, '
                  '${v.gPerRm.toStringAsFixed(1)} grams of protein per ringgit',
              excludeSemantics: true,
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 44),
                child: Row(
                  spacing: 12,
                  children: [
                    RankBadge(i + 1),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            v.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: text.bodyMedium,
                          ),
                          if (v.eatenOut)
                            Text('Eaten out', style: text.bodySmall),
                        ],
                      ),
                    ),
                    Text(
                      '${v.gPerRm.toStringAsFixed(1)} g per RM',
                      style: text.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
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

/// The chosen week's finished workouts, each with its exercises and top
/// sets, and ways into the full history and the weekly sets per muscle.
class _WorkoutsCard extends StatelessWidget {
  const _WorkoutsCard({
    required this.thisWeek,
    required this.logs,
    required this.library,
    required this.onStart,
    required this.onSets,
  });
  final bool thisWeek;
  final List<SessionLog> logs;
  final Map<String, Exercise> library;
  final VoidCallback onStart;
  final VoidCallback onSets;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return SectionCard(
      gap: 4,
      children: [
        CardTitle(
          Icons.fitness_center,
          'Workouts',
          trailing: logs.isEmpty
              ? null
              : Text(
                  '${logs.length} session${logs.length == 1 ? '' : 's'}',
                  style: text.bodySmall,
                ),
        ),
        if (logs.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: thisWeek
                ? EmptyState(
                    icon: Icons.directions_run,
                    message: 'No workouts finished this week yet.',
                    action: 'Start a Workout',
                    onAction: onStart,
                  )
                : const EmptyState(
                    icon: Icons.directions_run,
                    message: 'No workouts that week.',
                  ),
          ),
        for (final (i, l) in logs.indexed) ...[
          if (i > 0) const Divider(),
          SessionTile(log: l, library: library, maxExercises: 3),
        ],
        Wrap(
          spacing: 16,
          children: [
            TextButton(
              style: TextButton.styleFrom(
                padding: EdgeInsets.zero,
                minimumSize: const Size(0, 48),
              ),
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => const WorkoutHistoryScreen(),
                ),
              ),
              child: const Text('All Workouts'),
            ),
            TextButton(
              style: TextButton.styleFrom(
                padding: EdgeInsets.zero,
                minimumSize: const Size(0, 48),
              ),
              onPressed: onSets,
              child: const Text('Sets per Muscle'),
            ),
          ],
        ),
      ],
    );
  }
}

/// A lift's estimated 1RM over the last 12 weeks (FR-DASH-3). The lift is
/// picked with a button showing its name, so a long name never squeezes
/// the card's title.
class _StrengthCard extends StatelessWidget {
  const _StrengthCard({
    required this.lift,
    required this.history,
    required this.exercises,
    required this.onPick,
    required this.onStart,
  });
  final String? lift;
  final Map<String, List<OneRmPoint>> history;
  final Map<String, Exercise> exercises;
  final ValueChanged<String> onPick;
  final VoidCallback onStart;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final primary = Theme.of(context).colorScheme.primary;
    final title = CardTitle(
      Icons.trending_up,
      'Strength',
      trailing: Text('12 Weeks', style: text.bodySmall),
    );
    final id = lift;
    if (id == null) {
      return SectionCard(
        gap: 10,
        children: [
          title,
          EmptyState(
            icon: Icons.emoji_events_outlined,
            message:
                'Finish a workout with weights to see your strength trend.',
            action: 'Start a Workout',
            onAction: onStart,
          ),
        ],
      );
    }
    String name(String id) => exercises[id]?.name ?? 'Exercise';
    final points = history[id]!;
    final change = oneRmChange(points);
    final ids = history.keys.toList()
      ..sort((a, b) => name(a).compareTo(name(b)));
    final liftName = Text(
      name(id),
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: text.titleSmall?.copyWith(color: ids.length > 1 ? primary : null),
    );
    return SectionCard(
      gap: 4,
      children: [
        title,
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
                constraints: const BoxConstraints(minHeight: 48),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Flexible(child: liftName),
                    Icon(Icons.arrow_drop_down, color: primary),
                  ],
                ),
              ),
            ),
          )
        else
          Padding(padding: const EdgeInsets.only(top: 8), child: liftName),
        Wrap(
          spacing: 8,
          crossAxisAlignment: WrapCrossAlignment.end,
          children: [
            Text(
              '${kgLabel((points.last.kg * 10).round() / 10)} kg',
              style: _bigFigure(text, size: 24),
            ),
            Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: Text('Est. 1RM', style: text.bodySmall),
            ),
          ],
        ),
        Text(
          change ?? 'First logged ${shortDate(points.first.date)}',
          style: text.bodySmall?.copyWith(
            color: change != null && change.startsWith('Up')
                ? primary
                : context.colors.textMuted,
            fontWeight: FontWeight.w600,
          ),
        ),
        if (points.length >= 2) ...[
          const SizedBox(height: 8),
          Semantics(
            label:
                'Estimated 1RM from ${kgLabel(points.first.kg.roundToDouble())} '
                'to ${kgLabel(points.last.kg.roundToDouble())} kg',
            excludeSemantics: true,
            child: SizedBox(height: 56, child: _Sparkline(points)),
          ),
        ],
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
