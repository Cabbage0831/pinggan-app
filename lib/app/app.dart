import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../features/onboarding/about_you_screen.dart';
import '../features/shell/home_shell.dart';
import '../theme/app_theme.dart';
import 'providers.dart';

class PingganApp extends ConsumerWidget {
  const PingganApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // The whole app takes the selected tab's colour, so screens opened from
    // a tab match it.
    final tab = ref.watch(homeTabProvider);
    return MaterialApp(
      title: 'Pinggan',
      debugShowCheckedModeBanner: false,
      theme: buildAppTheme(accent: HomeShell.accents[tab]),
      // Switch colours with the tab, not 200 ms after it (the default
      // theme fade read as lag).
      themeAnimationDuration: Duration.zero,
      // The designs are light-only for now; dark mode is Phase 2.
      themeMode: ThemeMode.light,
      home: const _StartGate(),
    );
  }
}

/// Waits for start-up, then shows onboarding until a profile exists.
class _StartGate extends ConsumerWidget {
  const _StartGate();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final startup = ref.watch(startupProvider);
    if (startup case AsyncError(:final error)) return _Problem(error);
    if (startup is! AsyncData) return const _Loading();

    return switch (ref.watch(profileProvider)) {
      AsyncData(value: null) => const AboutYouScreen(),
      AsyncData() => const HomeShell(),
      AsyncError(:final error) => _Problem(error),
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
