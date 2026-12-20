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

/// The five tabs from the designs. Swipe left or right to move between
/// them, or tap one below (item 18, PR 10).
class HomeShell extends ConsumerStatefulWidget {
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

  static const _screens = [
    TodayScreen(),
    WorkoutScreen(),
    LogFoodScreen(),
    ProgressScreen(),
    SettingsScreen(),
  ];

  @override
  ConsumerState<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends ConsumerState<HomeShell> {
  late final _pages = PageController(initialPage: ref.read(homeTabProvider));

  /// Set while the pages slide to a tab picked by a tap (or by another
  /// screen), so the pages passed on the way don't become the tab.
  bool _sliding = false;

  /// Counts slides, so a slide cut short by a newer one (a second tap
  /// mid-slide) leaves [_sliding] to the newer one.
  int _slideRun = 0;

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  /// Slides to [tab] when the tab changes some other way than a swipe.
  /// A tab further than one away jumps to its neighbour first, so the
  /// slide is always one page long (no flashing past the tabs between).
  Future<void> _slideTo(int tab) async {
    if (!_pages.hasClients) return;
    final page = _pages.page?.round() ?? tab;
    if (page == tab) return;
    final run = ++_slideRun;
    _sliding = true;
    try {
      if (AppMotion.reduced(context)) {
        _pages.jumpToPage(tab);
        return;
      }
      if ((tab - page).abs() > 1) {
        _pages.jumpToPage(tab > page ? tab - 1 : tab + 1);
      }
      await _pages.animateToPage(
        tab,
        duration: AppMotion.base,
        curve: AppMotion.standard,
      );
    } finally {
      if (run == _slideRun) _sliding = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final tab = ref.watch(homeTabProvider);
    ref.listen(homeTabProvider, (_, next) => _slideTo(next));
    // Look for new price files in the background (build item 5).
    ref.listen(priceSyncProvider, (_, _) {});
    // The daily Google Drive backup, if it's on and due.
    ref.listen(driveAutoBackupProvider, (_, _) {});
    ref.listen(mealPhotoTidyProvider, (_, _) {});
    // Keep reminders and budget alerts in step with Settings (build item 8).
    ref.listen(reminderSyncProvider, (_, _) {});
    ref.listen(budgetAlertProvider, (_, _) {});
    final brightness = Theme.of(context).brightness;
    return Scaffold(
      body: PageView(
        controller: _pages,
        // The tab becomes the page you swipe to as soon as it's more than
        // half in view, like the nav bar's highlight.
        onPageChanged: (page) {
          if (!_sliding) ref.read(homeTabProvider.notifier).show(page);
        },
        children: [
          for (final (i, screen) in HomeShell._screens.indexed)
            // Each tab in its own colour, so the one sliding in isn't drawn
            // in the old tab's colour until the swipe passes half way.
            _KeepAlive(
              child: Theme(
                data: buildAppTheme(
                  accent: HomeShell.accents[i],
                  brightness: brightness,
                ),
                child: screen,
              ),
            ),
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
            for (final t in HomeShell._tabs)
              NavigationDestination(icon: Icon(t.icon), label: t.label),
          ],
        ),
      ),
    );
  }
}

/// Keeps a tab alive while it's swiped away, so it keeps its scroll
/// position and loaded data, as the tabs did before they could be swiped.
class _KeepAlive extends StatefulWidget {
  const _KeepAlive({required this.child});
  final Widget child;

  @override
  State<_KeepAlive> createState() => _KeepAliveState();
}

class _KeepAliveState extends State<_KeepAlive>
    with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return widget.child;
  }
}
