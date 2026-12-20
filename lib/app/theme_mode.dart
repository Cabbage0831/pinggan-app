import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../data/settings_queries.dart';
import 'providers.dart';

/// The Theme setting as read once before the first frame (see `main`), so
/// the app opens in the right theme instead of switching a moment later.
final initialThemeChoiceProvider = Provider<ThemeChoice>(
  (ref) => ThemeChoice.system,
);

/// The Theme setting, live.
final themeChoiceProvider = StreamProvider<ThemeChoice>(
  (ref) => ref.watch(databaseProvider).watchThemeChoice(),
);

/// The Theme setting now: the live one, or the one read at start-up until
/// the live one arrives.
final currentThemeChoiceProvider = Provider<ThemeChoice>((ref) {
  final ThemeChoice? live = ref.watch(themeChoiceProvider).value;
  final ThemeChoice initial = ref.watch(initialThemeChoiceProvider);
  return live ?? initial;
});

/// The [ThemeMode] for `MaterialApp`.
final themeModeProvider = Provider<ThemeMode>(
  (ref) => themeModeOf(ref.watch(currentThemeChoiceProvider)),
);

ThemeMode themeModeOf(ThemeChoice c) => switch (c) {
  ThemeChoice.system => ThemeMode.system,
  ThemeChoice.light => ThemeMode.light,
  ThemeChoice.dark => ThemeMode.dark,
};
