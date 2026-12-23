import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../features/onboarding/welcome_screen.dart';
import '../features/shell/home_shell.dart';
import '../theme/app_theme.dart';
import 'providers.dart';
import 'motion.dart';
import 'theme_mode.dart';

class PingganApp extends ConsumerWidget {
  const PingganApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // The whole app takes the selected tab's colour, so screens opened from
    // a tab match it.
    final accent = HomeShell.accents[ref.watch(homeTabProvider)];
    final reduceMotion = ref.watch(currentReduceMotionProvider);
    return MaterialApp(
      title: 'Pinggan',
      debugShowCheckedModeBanner: false,
      theme: buildAppTheme(accent: accent),
      darkTheme: buildAppTheme(accent: accent, brightness: Brightness.dark),
      themeMode: ref.watch(themeModeProvider),
      // Switch colours with the tab, not 200 ms after it (the default
      // theme fade read as lag).
      themeAnimationDuration: Duration.zero,
      builder: (context, child) {
        // One reduced-motion flag for the whole app: the phone's setting
        // or the app's own Reduce Motion (Settings → App).
        final media = motionMediaQuery(
          MediaQuery.of(context),
          reduce: reduceMotion,
        );
        final theme = withMotionTransitions(
          Theme.of(context),
          reduced: media.disableAnimations,
        );
        return MediaQuery(
          data: media,
          child: Theme(
            data: theme,
            child: AnnotatedRegion<SystemUiOverlayStyle>(
              value: systemBarsFor(theme),
              child: child!,
            ),
          ),
        );
      },
      home: const _StartGate(),
    );
  }
}

/// Status and navigation bar colours for [theme]: light icons on dark.
/// The home tabs have no app bar, so nothing else sets them.
SystemUiOverlayStyle systemBarsFor(ThemeData theme) {
  final dark = theme.brightness == Brightness.dark;
  final c = theme.extension<PingganColors>()!;
  return (dark ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark)
      .copyWith(
        statusBarColor: Colors.transparent,
        systemNavigationBarColor: c.surface,
        systemNavigationBarIconBrightness: dark
            ? Brightness.light
            : Brightness.dark,
      );
}

/// Waits for start-up, then shows Welcome (onboarding) until a profile
/// exists.
class _StartGate extends ConsumerWidget {
  const _StartGate();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final startup = ref.watch(startupProvider);
    // Not `case AsyncError()`: while Riverpod retries a failed load, the
    // state is loading with the error kept.
    if (startup.hasError) return _Problem(startup.error!);
    if (startup is! AsyncData) return const _Loading();

    return switch (ref.watch(profileProvider)) {
      AsyncValue(value: _?) => const HomeShell(),
      AsyncValue(hasError: true, :final error?) => _Problem(error),
      AsyncData() => const WelcomeScreen(),
      _ => const _Loading(),
    };
  }
}

class _Loading extends StatelessWidget {
  const _Loading();

  @override
  Widget build(BuildContext context) =>
      const Scaffold(body: Center(child: CircularProgressIndicator()));
}

class _Problem extends StatelessWidget {
  const _Problem(this.error);
  final Object error;

  @override
  Widget build(BuildContext context) => Scaffold(
    body: Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Text(
          'Pinggan could not start.\n\n$error',
          textAlign: TextAlign.center,
        ),
      ),
    ),
  );
}
