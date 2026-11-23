import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/providers.dart';
import '../../theme/app_theme.dart';
import '../log_food/log_food_screen.dart';
import '../progress/progress_screen.dart';
import '../today/today_screen.dart';
import '../workout/workout_screen.dart';

/// The selected bottom tab, so other screens can switch it
/// (e.g. "View on Today" after logging food).
class HomeTab extends Notifier<int> {
  static const today = 0;

  @override
  int build() => today;

  void show(int tab) => state = tab;
}

final homeTabProvider = NotifierProvider<HomeTab, int>(HomeTab.new);

/// The five tabs from the designs. Tabs not built yet say which build
/// item brings them.
class HomeShell extends ConsumerWidget {
  const HomeShell({super.key});

  static const workoutTab = 2;

  static const _tabs = [
    (icon: Icons.track_changes, label: 'Today'),
    (icon: Icons.add, label: 'Log food'),
    (icon: Icons.fitness_center, label: 'Workout'),
    (icon: Icons.bar_chart, label: 'Progress'),
    (icon: Icons.tune, label: 'Settings'),
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tab = ref.watch(homeTabProvider);
    // Look for new price files in the background (build item 5).
    ref.listen(priceSyncProvider, (_, _) {});
    return Scaffold(
      body: IndexedStack(
        index: tab,
        children: const [
          TodayScreen(),
          LogFoodScreen(),
          WorkoutScreen(),
          ProgressScreen(),
          _NotBuiltYet(title: 'Settings', when: 'build item 8'),
        ],
      ),
      bottomNavigationBar: DecoratedBox(
        decoration: const BoxDecoration(
          border: Border(top: BorderSide(color: AppColors.border)),
        ),
        child: NavigationBar(
          selectedIndex: tab,
          onDestinationSelected: ref.read(homeTabProvider.notifier).show,
          destinations: [
            for (final t in _tabs)
              NavigationDestination(icon: Icon(t.icon), label: t.label),
          ],
        ),
      ),
    );
  }
}

class _NotBuiltYet extends StatelessWidget {
  const _NotBuiltYet({required this.title, required this.when});
  final String title;
  final String when;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 24, 16, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: text.headlineLarge),
            const SizedBox(height: 8),
            Text('Coming in $when.', style: text.bodySmall),
          ],
        ),
      ),
    );
  }
}
