import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../data/settings_queries.dart';
import '../theme/tokens.dart';
import 'providers.dart';

/// The Reduce Motion setting as read once before the first frame (see
/// `main`), so nothing counts up or slides on the first screen for someone
/// who turned it on.
final initialReduceMotionProvider = Provider<bool>((ref) => false);

/// The Reduce Motion setting, live.
final reduceMotionProvider = StreamProvider<bool>(
  (ref) => ref.watch(databaseProvider).watchReduceMotion(),
);

/// The Reduce Motion setting now: the live one, or the one read at
/// start-up until the live one arrives.
final currentReduceMotionProvider = Provider<bool>((ref) {
  final bool? live = ref.watch(reduceMotionProvider).value;
  final bool initial = ref.watch(initialReduceMotionProvider);
  return live ?? initial;
});

/// The phone's [MediaQueryData] with the app's Reduce Motion folded into
/// `disableAnimations`, so every animation (the app's through [AppMotion],
/// and Flutter's own) reads one flag. Reduce Motion can only turn motion
/// down: when the phone already asks for less, the switch being off keeps
/// it that way.
MediaQueryData motionMediaQuery(MediaQueryData phone, {required bool reduce}) =>
    reduce && !phone.disableAnimations
    ? phone.copyWith(disableAnimations: true)
    : phone;

/// Screens opened while motion is reduced fade in instead of sliding (the
/// back-swipe peek included), over [AppMotion.fast].
class ReducedMotionPageTransitionsBuilder extends PageTransitionsBuilder {
  const ReducedMotionPageTransitionsBuilder();

  @override
  Duration get transitionDuration => AppMotion.fast;

  @override
  Duration get reverseTransitionDuration => AppMotion.exitFor(AppMotion.fast);

  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) => FadeTransition(opacity: animation, child: child);
}

/// [theme] with screen transitions to match the motion setting: Flutter's
/// own (on Android, the predictive back peek) normally, a short fade when
/// motion is [reduced].
ThemeData withMotionTransitions(ThemeData theme, {required bool reduced}) {
  if (!reduced) return theme;
  const fade = ReducedMotionPageTransitionsBuilder();
  return theme.copyWith(
    pageTransitionsTheme: PageTransitionsTheme(
      builders: {for (final p in TargetPlatform.values) p: fade},
    ),
  );
}
