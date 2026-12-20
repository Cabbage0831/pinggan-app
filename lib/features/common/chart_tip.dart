import 'package:fl_chart/fl_chart.dart';
import 'package:material_ui/material_ui.dart';

/// The point a chart's tooltip shows after [event], given the one it shows
/// now ([current]) and the one under the finger ([touched], null for
/// none). Only a tap or a long press changes it: a drag across the chart is
/// a swipe between tabs or a scroll, so it never flashes a tooltip.
/// Tapping the same point again, or empty space, hides it.
int? nextChartTip(int? current, FlTouchEvent event, int? touched) =>
    switch (event) {
      FlTapUpEvent() => touched == current ? null : touched,
      FlLongPressStart() || FlLongPressMoveUpdate() => touched ?? current,
      _ => current,
    };

/// Holds which point a chart's tooltip shows (see [nextChartTip]). The
/// chart turns off fl_chart's built-in touches, which show a tooltip as
/// soon as a finger lands, and draws [tip]'s tooltip itself.
class ChartTip extends StatefulWidget {
  const ChartTip({super.key, required this.builder});

  /// Builds the chart: [tip] is the point to show a tooltip for, and
  /// [onTouch] goes in the chart's `touchCallback` with the touched index.
  final Widget Function(
    BuildContext context,
    int? tip,
    void Function(FlTouchEvent event, int? touched) onTouch,
  )
  builder;

  @override
  State<ChartTip> createState() => _ChartTipState();
}

class _ChartTipState extends State<ChartTip> {
  int? _tip;

  @override
  Widget build(BuildContext context) =>
      widget.builder(context, _tip, (event, touched) {
        final next = nextChartTip(_tip, event, touched);
        if (next != _tip) setState(() => _tip = next);
      });
}
