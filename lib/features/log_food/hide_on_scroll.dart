import 'package:flutter/rendering.dart';
import 'package:material_ui/material_ui.dart';

import '../../theme/app_theme.dart';

/// Whether something that hides while a list scrolls down (Log Food's
/// search bar) shows after [n]: it hides as the list scrolls down, comes
/// back as soon as it scrolls up a little, and is always there at the top
/// of the list, or when the list is too short to scroll (so it can't get
/// stuck hidden after a filter shortens the list). Sideways scrolls (the
/// filter chips) don't count.
///
/// [room] is the hidden thing's height: hiding it gives the list that much
/// more space, so a list that scrolls by [room] or less would then fit,
/// bring it straight back, and bounce. Such a list keeps it shown.
bool shownAfterScroll(
  bool shown,
  ScrollNotification n, {
  required double room,
}) {
  final m = n.metrics;
  if (m.axis != Axis.vertical) return shown;
  // The direction comes first: a drag down from the top starts at 0.
  if (n is UserScrollNotification && n.direction != ScrollDirection.idle) {
    if (n.direction == ScrollDirection.forward) return true;
    return !(m.hasContentDimensions &&
            m.maxScrollExtent - m.minScrollExtent > room) &&
        shown;
  }
  if (m.hasContentDimensions && m.pixels <= m.minScrollExtent) return true;
  return shown;
}

/// Same as [shownAfterScroll], for a list whose size changed (new search
/// results, another filter).
bool shownAfterResize(bool shown, ScrollMetrics m) =>
    m.axis == Axis.vertical &&
        m.hasContentDimensions &&
        (m.pixels <= m.minScrollExtent ||
            m.maxScrollExtent <= m.minScrollExtent)
    ? true
    : shown;

/// [child], sliding up out of sight (clipped at its top edge, so it goes
/// under whatever is above it) while [shown] is false. It stays built, so
/// the text typed into it is kept, and screen readers and keyboard focus
/// skip it while hidden.
/// Clipped only while it's moving or hidden: a text field's outline is
/// drawn half outside its box, and a clip at rest would shave it off.
class SlideUpHide extends StatelessWidget {
  const SlideUpHide({super.key, required this.shown, required this.child});
  final bool shown;
  final Widget child;

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
    tween: Tween(end: shown ? 1 : 0),
    duration: shown
        ? AppMotion.of(context, AppMotion.base)
        : AppMotion.exitOf(context, AppMotion.base),
    curve: shown ? AppMotion.standard : AppMotion.exit,
    child: ExcludeSemantics(
      excluding: !shown,
      // Nor can a keyboard's Tab land on it.
      child: ExcludeFocus(excluding: !shown, child: child),
    ),
    // The same widgets at rest and moving, so the field is never rebuilt.
    builder: (context, height, child) => ClipRect(
      clipBehavior: height >= 1 ? Clip.none : Clip.hardEdge,
      child: Align(
        alignment: Alignment.bottomCenter,
        heightFactor: height,
        child: child,
      ),
    ),
  );
}
