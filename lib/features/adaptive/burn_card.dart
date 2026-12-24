import 'package:fl_chart/fl_chart.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/database.dart';
import '../../domain/progress.dart';
import '../../theme/app_theme.dart';
import '../common/widgets.dart';
import '../progress/weight_chart.dart';
import 'check_in_history_screen.dart';

/// "6% above the starting guess of 2,200 kcal."
String burnAgainstFormula(double burn, double formula) {
  final percent = ((burn / formula - 1) * 100).round();
  final guess = 'the starting guess of ${kcal((formula / 10).round() * 10)}';
  return percent == 0
      ? 'About the same as $guess.'
      : '${percent.abs()}% ${percent > 0 ? 'above' : 'below'} $guess.';
}

/// Estimated burn (item 16, A13): the weekly check-ins' estimates over
/// time, against what the formula guesses. [history] is oldest first, with
/// at least one.
class BurnCard extends StatelessWidget {
  const BurnCard({super.key, required this.history});
  final List<TargetAdjustment> history;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final last = history.last;
    final burn = last.burnKcal!;
    final formula = last.formulaBurnKcal;
    // A line needs two different days.
    final charted = history.first.date != last.date;
    return SectionCard(
      gap: 10,
      children: [
        const CardTitle(Icons.local_fire_department_outlined, 'Estimated Burn'),
        Text(
          '${kcal((burn / 10).round() * 10)} a day',
          style: text.titleLarge?.copyWith(
            fontFamily: AppFonts.display,
            fontSize: 26,
            fontWeight: FontWeight.w600,
          ),
        ),
        if (charted)
          Semantics(
            label:
                'Estimated burn went from ${kcal(history.first.burnKcal!)} '
                'to ${kcal(burn)} over ${history.length} check-ins',
            excludeSemantics: true,
            child: SizedBox(
              height: 112,
              child: _BurnChart(history: history, formula: formula),
            ),
          ),
        Text(
          [
            if (formula != null) burnAgainstFormula(burn, formula),
            if (charted && formula != null) 'The dashed line is that guess.',
          ].join(' '),
          style: text.bodySmall,
        ),
        Align(
          alignment: Alignment.centerLeft,
          child: TextButton(
            style: TextButton.styleFrom(
              padding: EdgeInsets.zero,
              minimumSize: const Size(48, 48),
            ),
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => const CheckInHistoryScreen(),
              ),
            ),
            child: const Text('All Check-Ins'),
          ),
        ),
      ],
    );
  }
}

class _BurnChart extends StatelessWidget {
  const _BurnChart({required this.history, required this.formula});
  final List<TargetAdjustment> history;
  final double? formula;

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).colorScheme.primary;
    final from = history.first.date;
    final lastX = daysBetween(from, history.last.date).toDouble();
    final all = [for (final a in history) a.burnKcal!, ?formula];
    // Whole hundreds with room around, in two or three steps.
    final lo = (all.reduce((a, b) => a < b ? a : b) / 100).floor() * 100 - 100;
    final hi = (all.reduce((a, b) => a > b ? a : b) / 100).ceil() * 100 + 100;
    final step = ((hi - lo) / 300).ceil() * 100.0;
    return LineChart(
      LineChartData(
        minX: 0,
        maxX: lastX,
        minY: lo.toDouble(),
        maxY: lo + step * ((hi - lo) / step).ceil(),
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
              reservedSize: chartScaled(context, 40),
              interval: step,
              getTitlesWidget: (v, meta) => SideTitleWidget(
                meta: meta,
                child: Text(groupDigits(v), style: chartAxisStyle(context)),
              ),
            ),
          ),
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: chartScaled(context, 22),
              interval: lastX,
              getTitlesWidget: (v, meta) => SideTitleWidget(
                meta: meta,
                fitInside: SideTitleFitInsideData.fromTitleMeta(meta),
                child: Text(
                  shortDate(v == 0 ? from : history.last.date),
                  style: chartAxisStyle(context),
                ),
              ),
            ),
          ),
        ),
        lineBarsData: [
          if (formula case final f?)
            LineChartBarData(
              spots: [FlSpot(0, f), FlSpot(lastX, f)],
              color: context.colors.textMuted,
              barWidth: 1.5,
              dashArray: const [5, 4],
              dotData: const FlDotData(show: false),
            ),
          LineChartBarData(
            spots: [
              for (final a in history)
                FlSpot(daysBetween(from, a.date).toDouble(), a.burnKcal!),
            ],
            color: primary,
            barWidth: 2.5,
            isStrokeCapRound: true,
            dotData: FlDotData(
              getDotPainter: (_, _, _, _) => FlDotCirclePainter(
                radius: 3.5,
                color: primary,
                strokeWidth: 0,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
