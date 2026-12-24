import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/settings_queries.dart';
import 'providers.dart';

/// What happened, so each moment gets its own strength of buzz.
enum Buzz {
  /// A set saved.
  setSaved,

  /// A set that beats the best estimated 1RM so far.
  personalRecord,

  /// Rest over, while the session screen is open.
  restOver,

  /// A barcode was read, or a label or meal scan came back: you've usually
  /// looked away while it worked.
  scanDone,

  /// A meal plan saved and followed.
  planSaved,

  /// Food logged: from Log Food (amount, quick-add, a saved meal), Ate Out,
  /// Snap Meal, or a planned meal on Today. Not on Undo.
  foodLogged,
}

/// Whether the phone buzzes on these moments (Settings, Workout). On until
/// turned off.
final hapticsOnProvider = StreamProvider<bool>(
  (ref) => ref.watch(databaseProvider).watchHapticsOn(),
);

/// Buzzes for a [Buzz], unless haptics are off in Settings. Uses Flutter's
/// own [HapticFeedback]: no package, and phones set to no vibration stay
/// quiet.
class Haptics {
  const Haptics({required this.on});
  final bool on;

  Future<void> play(Buzz buzz) async {
    if (!on) return;
    await switch (buzz) {
      Buzz.setSaved => HapticFeedback.lightImpact(),
      Buzz.personalRecord => HapticFeedback.mediumImpact(),
      Buzz.restOver => HapticFeedback.vibrate(),
      Buzz.scanDone => HapticFeedback.lightImpact(),
      Buzz.planSaved => HapticFeedback.mediumImpact(),
      Buzz.foodLogged => HapticFeedback.lightImpact(),
    };
  }
}

/// Watch it where buzzes happen, so the setting is loaded before the
/// first one.
final hapticsProvider = Provider<Haptics>(
  (ref) => Haptics(on: ref.watch(hapticsOnProvider).value ?? true),
);
