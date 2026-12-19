import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/providers.dart';
import '../../app/reminders.dart';
import '../../theme/app_theme.dart';
import '../log_food/log_food_screen.dart';
import '../progress/progress_screen.dart';
import '../settings/settings_screen.dart';
import '../today/today_screen.dart';
import '../workout/workout_screen.dart';

/// The selected bottom tab, so other screens can switch it
/// (e.g. "View on Home" after logging food).
class HomeTab extends Notifier<int> {
  static const today = 0;

  @override
  int build() => today;

  void show(int tab) => state = tab;
}

final homeTabProvider = NotifierProvider<HomeTab, int>(HomeTab.new);

/// The five tabs from the designs.
class HomeShell extends ConsumerWidget {
  const HomeShell({super.key});

  static const workoutTab = 1;
  static const logFoodTab = 2;
  static const progressTab = 3;

  /// Each tab's colour, in tab order.
  static const accents = [
    TabAccent.today,
    TabAccent.workout,
    TabAccent.logFood,
    TabAccent.progress,
    TabAccent.settings,
  ];

  static const _tabs = [
    (icon: Icons.home_outlined, label: 'Home'),
    (icon: Icons.fitness_center, label: 'Workout'),
    (icon: Icons.add, label: 'Log Food'),
    (icon: Icons.bar_chart, label: 'Progress'),
    (icon: Icons.tune, label: 'Settings'),
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tab = ref.watch(homeTabProvider);
    // Look for new price files in the background (build item 5).
    ref.listen(priceSyncProvider, (_, _) {});
    // The daily Google Drive backup, if it's on and due.
    ref.listen(driveAutoBackupProvider, (_, _) {});
    ref.listen(mealPhotoTidyProvider, (_, _) {});
    // Keep reminders and budget alerts in step with Settings (build item 8).
    ref.listen(reminderSyncProvider, (_, _) {});
    ref.listen(budgetAlertProvider, (_, _) {});
    return Scaffold(
      body: IndexedStack(
        index: tab,
        children: const [
          TodayScreen(),
          WorkoutScreen(),
          LogFoodScreen(),
          ProgressScreen(),
          SettingsScreen(),
        ],
      ),
      bottomNavigationBar: DecoratedBox(
        decoration: BoxDecoration(
          border: Border(top: BorderSide(color: context.colors.border)),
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
