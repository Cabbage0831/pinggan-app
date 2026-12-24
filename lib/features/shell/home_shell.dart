import 'dart:async';

import 'package:clock/clock.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/notifications.dart';
import '../../app/providers.dart';
import '../../app/reminders.dart';
import '../../data/queries.dart';
import '../../domain/reminders.dart';
import '../../theme/app_theme.dart';
import '../common/log_weight.dart';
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

  late final AppLifecycleListener _lifecycle;

  /// The day reminders were last booked on.
  String _bookedOn = isoDay(clock.now());

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(onResume: _resumed);
    // A tap from before this screen existed; build listens for later ones.
    WidgetsBinding.instance.addPostFrameCallback((_) => _openTap());
  }

  /// Back to the front: notifications may have been turned on or off in the
  /// phone's settings, and on a new day the reminders move on by a day.
  void _resumed() {
    ref.invalidate(notificationsEnabledProvider);
    final today = isoDay(clock.now());
    if (today == _bookedOn) return;
    _bookedOn = today;
    ref.invalidate(reminderSyncProvider);
  }

  /// Opens what a tapped reminder is about, if one is waiting.
  void _openTap() {
    if (!mounted) return;
    switch (ref.read(notificationTapProvider.notifier).take()) {
      case ReminderTap.weighIn:
        // Over whatever is showing, so nothing half filled in is lost.
        unawaited(showLogWeight(context, ref));
      case ReminderTap.workout:
        unawaited(_openWorkoutTab());
      case null:
    }
  }

  /// Shows the Workout tab, closing the screens over it. One with unsaved
  /// changes asks first, and stays if the user keeps editing.
  Future<void> _openWorkoutTab() async {
    ref.read(homeTabProvider.notifier).show(HomeShell.workoutTab);
    final navigator = Navigator.of(context);
    navigator.popUntil(
      (r) => r.isFirst || r.popDisposition == RoutePopDisposition.doNotPop,
    );
    // Once, not in a loop: maybePop says true when a screen refuses.
    if (navigator.canPop()) await navigator.maybePop();
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    _pages.dispose();
    super.dispose();
  }

  /// Which tab each page shows: its own, except during a slide to a far
  /// tab, when the tab being left stands in for the target's neighbour.
  List<int> _order = _ownOrder;
  static final _ownOrder = List<int>.generate(
    HomeShell._screens.length,
    (i) => i,
    growable: false,
  );

  /// Slides to [tab] when the tab changes some other way than a swipe.
  /// For a tab further than one away, the tab being left first moves next
  /// to it, so the slide is one page long and shows only those two tabs.
  Future<void> _slideTo(int tab) async {
    if (!_pages.hasClients) return;
    final page = _pages.page?.round() ?? tab;
    final from = _order[page];
    // Already there by a swipe. Mid-slide it still has to slide back.
    if (from == tab && !_sliding) return;
    final run = ++_slideRun;
    try {
      if (AppMotion.reduced(context)) {
        _sliding = true;
        _pages.jumpToPage(tab);
        return;
      }
      var target = tab;
      if (from == tab) {
        // Back to the tab being left, wherever it stands now.
        target = page;
      } else {
        final far = (tab - from).abs() > 1;
        final start = !far ? from : (tab > from ? tab - 1 : tab + 1);
        setState(() {
          _sliding = true;
          _order = [..._ownOrder];
          _order[from] = start;
          _order[start] = from;
        });
        if (start != page) _pages.jumpToPage(start);
      }
      await _pages.animateToPage(
        target,
        duration: AppMotion.base,
        curve: AppMotion.standard,
      );
    } finally {
      if (mounted && run == _slideRun) {
        // Every tab back on its own page, in the same frame as the jump.
        if (_pages.page != tab) _pages.jumpToPage(tab);
        setState(() {
          _order = _ownOrder;
          _sliding = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final tab = ref.watch(homeTabProvider);
    ref.listen(homeTabProvider, (_, next) => _slideTo(next));
    ref.listen(launchTapProvider, (_, _) {});
    ref.listen(notificationTapProvider, (_, tap) {
      if (tap != null) _openTap();
    });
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
      // No swiping mid-slide: a drag would stop it between two tabs, with
      // one maybe standing in on another's page.
      body: AbsorbPointer(
        absorbing: _sliding,
        child: PageView(
          controller: _pages,
          // The tab becomes the page you swipe to as soon as it's more than
          // half in view, like the nav bar's highlight.
          onPageChanged: (page) {
            if (!_sliding) ref.read(homeTabProvider.notifier).show(page);
          },
          children: [
            for (final i in _order)
              // Each tab in its own colour, so the one sliding in isn't drawn
              // in the old tab's colour until the swipe passes half way.
              _KeepAlive(
                // Keeps the tab's state when it moves to another page.
                key: ValueKey(i),
                child: Theme(
                  data: buildAppTheme(
                    accent: HomeShell.accents[i],
                    brightness: brightness,
                  ),
                  child: HomeShell._screens[i],
                ),
              ),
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
  const _KeepAlive({required this.child, super.key});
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
