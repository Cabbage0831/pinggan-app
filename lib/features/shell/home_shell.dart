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
      body: TabFadeIn(
        tab: tab,
        child: IndexedStack(
          index: tab,
          children: const [
            TodayScreen(),
            WorkoutScreen(),
            LogFoodScreen(),
            ProgressScreen(),
            SettingsScreen(),
          ],
        ),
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

/// Fades the new tab in (with a slight grow, Material's fade-through) each
/// time [tab] changes; the first tab shows at once. Only the incoming half:
/// [child] is an [IndexedStack] that keeps every tab's scroll position, so
/// the old tab is already hidden. Taps go through while it fades, and
/// nothing moves when motion is reduced.
class TabFadeIn extends StatefulWidget {
  const TabFadeIn({super.key, required this.tab, required this.child});
  final int tab;
  final Widget child;

  @override
  State<TabFadeIn> createState() => _TabFadeInState();
}

class _TabFadeInState extends State<TabFadeIn>
    with SingleTickerProviderStateMixin {
  late final _fade = AnimationController(
    vsync: this,
    duration: AppMotion.tab,
    value: 1,
  );
  late final _curved = CurvedAnimation(
    parent: _fade,
    curve: AppMotion.standard,
  );
  late final _scale = Tween<double>(begin: 0.92, end: 1).animate(_curved);

  @override
  void didUpdateWidget(TabFadeIn old) {
    super.didUpdateWidget(old);
    if (widget.tab == old.tab) return;
    if (AppMotion.reduced(context)) {
      _fade.value = 1;
    } else {
      _fade.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _curved.dispose();
    _fade.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => FadeTransition(
    opacity: _curved,
    child: ScaleTransition(scale: _scale, child: widget.child),
  );
}
