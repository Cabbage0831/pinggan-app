import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pinggan_app/features/log_food/hide_on_scroll.dart';

void main() {
  ScrollMetrics at(
    double pixels, {
    double max = 1000,
    Axis axis = Axis.vertical,
  }) => FixedScrollMetrics(
    minScrollExtent: 0,
    maxScrollExtent: max,
    pixels: pixels,
    viewportDimension: 600,
    axisDirection: axis == Axis.vertical
        ? AxisDirection.down
        : AxisDirection.right,
    devicePixelRatio: 1,
  );

  final context = _FakeContext();
  UserScrollNotification user(double pixels, ScrollDirection d) =>
      UserScrollNotification(
        metrics: at(pixels),
        context: context,
        direction: d,
      );

  test('hides scrolling down, back on the first scroll up', () {
    expect(shownAfterScroll(true, user(0, ScrollDirection.reverse)), isFalse);
    expect(shownAfterScroll(false, user(300, ScrollDirection.idle)), isFalse);
    expect(shownAfterScroll(false, user(300, ScrollDirection.forward)), isTrue);
  });

  test('always shown at the top of the list', () {
    final top = ScrollUpdateNotification(metrics: at(0), context: context);
    expect(shownAfterScroll(false, top), isTrue);
  });

  test('sideways scrolls (the filter chips) change nothing', () {
    final chips = UserScrollNotification(
      metrics: at(50, axis: Axis.horizontal),
      context: context,
      direction: ScrollDirection.reverse,
    );
    expect(shownAfterScroll(true, chips), isTrue);
  });

  test('a list too short to scroll brings it back', () {
    expect(shownAfterResize(false, at(0, max: 0)), isTrue);
    expect(shownAfterResize(false, at(300)), isFalse);
  });
}

class _FakeContext extends Fake implements BuildContext {}
