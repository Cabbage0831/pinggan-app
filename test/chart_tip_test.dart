import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pinggan_app/features/common/chart_tip.dart';

void main() {
  final tapUp = FlTapUpEvent(TapUpDetails(kind: PointerDeviceKind.touch));
  final panDown = FlPanDownEvent(DragDownDetails());
  final panUpdate = FlPanUpdateEvent(
    DragUpdateDetails(globalPosition: Offset.zero),
  );
  const longPress = FlLongPressStart(LongPressStartDetails());

  test('a tap shows the touched point, and hides it on a second tap', () {
    expect(nextChartTip(null, tapUp, 3), 3);
    expect(nextChartTip(3, tapUp, 3), isNull);
    expect(nextChartTip(3, tapUp, 5), 5);
    expect(nextChartTip(3, tapUp, null), isNull, reason: 'empty space');
  });

  test('a long press shows the point under the finger', () {
    expect(nextChartTip(null, longPress, 2), 2);
    expect(nextChartTip(2, longPress, null), 2);
  });

  test('a drag never shows or moves a tooltip', () {
    // A sideways drag is a swipe between tabs; it mustn't flash one.
    expect(nextChartTip(null, panDown, 4), isNull);
    expect(nextChartTip(null, panUpdate, 4), isNull);
    expect(nextChartTip(1, panUpdate, 4), 1);
  });
}
