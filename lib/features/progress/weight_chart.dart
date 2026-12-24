import 'package:fl_chart/fl_chart.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/progress.dart';
import '../../domain/training.dart';
import '../../theme/app_theme.dart';
import '../common/chart_tip.dart';
import '../common/widgets.dart';

/// "12 Dec · 76.6 kg": the tooltip on a weigh-in.
String weighInTip(WeightPoint p) =>
    '${shortDate(p.date)} · ${kgLabel(p.kg)} kg';

/// Chart labels: small, muted, and with digits all one width.
TextStyle chartAxisStyle(BuildContext context) => TextStyle(
  fontFamily: AppFonts.body,
  fontSize: 12,
  color: context.colors.textMuted,
  fontFeatures: const [FontFeature.tabularFigures()],
);

/// Room for chart labels, grown with the phone's text size so large text
/// isn't cut off.
double chartScaled(BuildContext context, double size) =>
    MediaQuery.textScalerOf(context).scale(size);

/// Text on the tooltip bubble of a chart.
TextStyle chartTipStyle(BuildContext context) => chartAxisStyle(context)
    .copyWith(color: context.colors.onHighlight, fontWeight: FontWeight.w600);

/// The weigh-ins as dots, with their [trend] and the goal's [plan] line.
class WeightChart extends StatelessWidget {
  const WeightChart({
    super.key,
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
                            chartTipStyle(context),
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
                  reservedSize: chartScaled(context, 36),
                  interval: axis.step,
                  getTitlesWidget: (v, meta) => SideTitleWidget(
                    meta: meta,
                    child: Text(kgLabel(v), style: chartAxisStyle(context)),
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
                      shortDate(v == 0 ? from : to),
                      style: chartAxisStyle(context),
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
class WeightChartKey extends StatelessWidget {
  const WeightChartKey({super.key});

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

/// A small sample of a chart mark for [WeightChartKey].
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
