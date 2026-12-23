import 'package:drift/drift.dart' show DatabaseConnection, driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pinggan_app/app/app.dart';
import 'package:pinggan_app/app/providers.dart';
import 'package:pinggan_app/app/motion.dart';
import 'package:pinggan_app/features/common/widgets.dart';
import 'package:pinggan_app/data/seed/bundled_foods.dart';
import 'package:pinggan_app/features/log_food/food_picker.dart';
import 'package:pinggan_app/features/log_food/log_food_screen.dart';
import 'package:pinggan_app/features/progress/progress_screen.dart';
import 'package:pinggan_app/features/settings/settings_screen.dart';
import 'package:pinggan_app/features/today/today_screen.dart';
import 'package:pinggan_app/features/workout/workout_screen.dart';
import 'package:pinggan_app/theme/app_theme.dart';
import 'package:pinggan_app/data/database.dart';
import 'package:pinggan_app/data/queries.dart';
import 'package:pinggan_app/data/settings_queries.dart';

import '../support/fake_prices.dart';

/// Reduce Motion and swiping between tabs (item 18, PR 10 motion-polish).
void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  late AppDatabase db;
  setUp(
    () => db = AppDatabase(
      DatabaseConnection(
        NativeDatabase.memory(),
        closeStreamsSynchronously: true,
      ),
    ),
  );

  Future<void> onboard() => db.saveOnboarding(
    profile: ProfilesCompanion.insert(
      sex: Sex.male,
      birthYear: 2002,
      heightCm: 178,
      activityLevel: ActivityLevel.onFeetSome,
      trainingDaysPerWeek: 4,
      state: 'Selangor',
      district: 'Petaling',
    ),
    goal: GoalsCompanion.insert(
      type: GoalType.cut,
      rateKgPerWeek: 0.5,
      kcalTarget: 2400,
      proteinG: 160,
      carbG: 280,
      fatG: 70,
      startDate: '2026-11-20',
    ),
    weight: BodyMetricsCompanion.insert(date: '2026-11-20', weightKg: 80),
  );

  Future<void> pumpApp(WidgetTester tester, {bool reduce = false}) =>
      tester.pumpWidget(
        ProviderScope(
          overrides: [
            databaseProvider.overrideWithValue(db),
            httpClientProvider.overrideWithValue(offlineClient()),
            initialReduceMotionProvider.overrideWithValue(reduce),
          ],
          child: const PingganApp(),
        ),
      );

  /// Lets start-up read the database, until [until] is on screen.
  Future<void> waitFor(WidgetTester tester, Finder until) async {
    for (var i = 0; i < 200 && until.evaluate().isEmpty; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 50)),
      );
      // Fake time moves with real time, so slides (e.g. to a tab) finish.
      await tester.pump(const Duration(milliseconds: 50));
    }
    expect(until, findsWidgets);
  }

  BuildContext screen(WidgetTester tester) =>
      tester.element(find.byType(Scaffold).first);

  bool reduced(WidgetTester tester) =>
      MediaQuery.disableAnimationsOf(screen(tester));

  PageTransitionsBuilder? transitions(WidgetTester tester) {
    final theme = Theme.of(screen(tester));
    return theme.pageTransitionsTheme.builders[theme.platform];
  }

  Future<void> closeDb(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.runAsync(db.close);
  }

  /// Where the tab pages are now: 0 for Home, 4 for Settings.
  double page(WidgetTester tester) =>
      tester.widget<PageView>(find.byType(PageView)).controller!.page!;

  testWidgets('the first frame already has motion reduced', (tester) async {
    await tester.runAsync(() async {
      await onboard();
      await db.saveReduceMotion(on: true);
    });
    await pumpApp(tester, reduce: true);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(reduced(tester), isTrue);
    expect(transitions(tester), isA<ReducedMotionPageTransitionsBuilder>());
    await waitFor(tester, find.byType(NavigationBar));
    expect(reduced(tester), isTrue);
    await closeDb(tester);
  });

  testWidgets('Settings → Reduce Motion calms the whole app', (tester) async {
    tester.view.physicalSize = const Size(1080, 2340);
    tester.view.devicePixelRatio = 2.75;
    addTearDown(tester.view.reset);
    await tester.runAsync(onboard);
    await pumpApp(tester);
    await waitFor(tester, find.byType(NavigationBar));
    expect(reduced(tester), isFalse);
    expect(
      transitions(tester),
      isNot(isA<ReducedMotionPageTransitionsBuilder>()),
    );

    await tester.tap(find.text('Settings').last);
    await tester.pumpAndSettle();
    final row = find.text('Reduce Motion');
    await tester.scrollUntilVisible(
      row,
      300,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.textContaining('Off follows your phone'), findsOneWidget);
    final toggle = find.descendant(
      of: find.ancestor(of: row, matching: find.byType(SwitchRow)),
      matching: find.byType(Switch),
    );
    await tester.ensureVisible(toggle);
    await tester.pumpAndSettle();
    await tester.tap(toggle);
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 100)),
    );
    await tester.pump();
    expect(await tester.runAsync(db.readReduceMotion), isTrue);
    expect(reduced(tester), isTrue);
    expect(transitions(tester), isA<ReducedMotionPageTransitionsBuilder>());

    // A tapped tab now shows at once, without sliding.
    await tester.tap(find.text('Home'));
    await tester.pump();
    expect(page(tester), 0);
    await closeDb(tester);
  });

  Future<void> openHome(WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 2340);
    tester.view.devicePixelRatio = 2.75;
    addTearDown(tester.view.reset);
    await tester.runAsync(onboard);
    await pumpApp(tester);
    await waitFor(tester, find.byType(NavigationBar));
  }

  int selectedTab(WidgetTester tester) =>
      tester.widget<NavigationBar>(find.byType(NavigationBar)).selectedIndex;

  testWidgets('swipe left and right between the tabs', (tester) async {
    await openHome(tester);
    final pages = find.byType(PageView);
    await tester.fling(pages, const Offset(-200, 0), 1000);
    await tester.pumpAndSettle();
    expect(page(tester), 1);
    expect(selectedTab(tester), 1, reason: 'the nav bar follows');
    await tester.fling(pages, const Offset(-200, 0), 1000);
    await tester.pumpAndSettle();
    expect(selectedTab(tester), 2);
    await tester.fling(pages, const Offset(200, 0), 1000);
    await tester.pumpAndSettle();
    expect(selectedTab(tester), 1);
    // Each tab is drawn in its own colour, also mid-swipe.
    final logFood = tester.element(
      find.byType(LogFoodScreen, skipOffstage: false),
    );
    expect(
      Theme.of(logFood).colorScheme.primary,
      buildAppTheme(accent: TabAccent.logFood).colorScheme.primary,
    );
    await closeDb(tester);
  });

  /// The tabs with any part inside the page area right now.
  Set<Type> tabsInView(WidgetTester tester) {
    final area = tester.getRect(find.byType(PageView));
    return {
      for (final type in [
        TodayScreen,
        WorkoutScreen,
        LogFoodScreen,
        ProgressScreen,
        SettingsScreen,
      ])
        for (final e in find.byType(type).evaluate())
          if (tester.getRect(find.byWidget(e.widget)).intersect(area).width >
              0.01)
            type,
    };
  }

  /// Every tab drawn from now until the slide ends, frame by frame.
  Future<Set<Type>> tabsDrawn(WidgetTester tester) async {
    final seen = <Type>{};
    for (var ms = 0; ms <= 400; ms += 16) {
      await tester.pump(const Duration(milliseconds: 16));
      seen.addAll(tabsInView(tester));
    }
    await tester.pumpAndSettle();
    return seen;
  }

  testWidgets('a far tab slides in without showing the tabs between', (
    tester,
  ) async {
    await openHome(tester);
    for (final (label, tab, shown) in [
      ('Settings', 4, {TodayScreen, SettingsScreen}),
      ('Home', 0, {SettingsScreen, TodayScreen}),
      ('Progress', 3, {TodayScreen, ProgressScreen}),
      ('Workout', 1, {ProgressScreen, WorkoutScreen}),
    ]) {
      await tester.tap(find.text(label).last);
      expect(await tabsDrawn(tester), shown, reason: 'to $label');
      expect(page(tester), tab);
      expect(selectedTab(tester), tab);
      expect(tabsInView(tester), {shown.last}, reason: 'at $label');
    }
    // The tabs are back in their own order for swiping.
    await tester.fling(find.byType(PageView), const Offset(-200, 0), 1000);
    await tester.pumpAndSettle();
    expect(tabsInView(tester), {LogFoodScreen});
    await closeDb(tester);
  });

  testWidgets('the ring and bars stay filled on the tab being left', (
    tester,
  ) async {
    await openHome(tester);
    await tester.pumpAndSettle();
    List<double> fills() => [
      for (final e
          in find
              .descendant(
                of: find.byType(TodayScreen),
                matching: find.byType(TweenAnimationBuilder<double>),
              )
              .evaluate())
        ((e as StatefulElement).state
                as AnimatedWidgetBaseState<TweenAnimationBuilder<double>>)
            .animation
            .value,
    ];
    final filled = fills();
    expect(filled, contains(greaterThan(0)));
    await tester.tap(find.text('Settings').last);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 16));
    expect(tabsInView(tester), contains(TodayScreen));
    expect(fills(), filled);
    // They fill up again on the way back in.
    await tester.pumpAndSettle();
    await tester.tap(find.text('Home').last);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 16));
    expect(fills(), isNot(filled));
    await tester.pumpAndSettle();
    await closeDb(tester);
  });

  testWidgets('a slide that is cut short still ends on its tab', (
    tester,
  ) async {
    await openHome(tester);
    await tester.tap(find.text('Settings').last);
    await tester.pump();
    await tester.pump(AppMotion.base ~/ 4);
    // A drag can't catch it, and a jump (e.g. to focus a field) can't
    // leave it on a tab that isn't the selected one.
    await tester.dragFrom(
      tester.getCenter(find.byType(PageView)),
      const Offset(300, 0),
    );
    tester.widget<PageView>(find.byType(PageView)).controller!.jumpToPage(3);
    await tester.pumpAndSettle();
    expect(page(tester), 4);
    expect(selectedTab(tester), 4);
    expect(tabsInView(tester), {SettingsScreen});
    await closeDb(tester);
  });

  testWidgets('tapping back mid-slide returns to the tab being left', (
    tester,
  ) async {
    await openHome(tester);
    // Next door, and further away.
    for (final label in ['Workout', 'Settings']) {
      await tester.tap(find.text(label).last);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 16));
      await tester.tap(find.text('Home').last);
      await tester.pumpAndSettle();
      expect(page(tester), 0, reason: 'from $label');
      expect(selectedTab(tester), 0);
      expect(tabsInView(tester), {TodayScreen});
    }
    await closeDb(tester);
  });

  testWidgets('tapping the tab stood in for mid-slide opens it', (
    tester,
  ) async {
    await openHome(tester);
    await tester.tap(find.text('Settings').last);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 16));
    await tester.tap(find.text('Progress').last);
    await tester.pumpAndSettle();
    expect(page(tester), 3);
    expect(selectedTab(tester), 3);
    expect(tabsInView(tester), {ProgressScreen});
    await closeDb(tester);
  });

  testWidgets('a second tap mid-slide wins', (tester) async {
    await openHome(tester);
    await tester.tap(find.text('Settings').last);
    await tester.pump();
    await tester.pump(AppMotion.base ~/ 4);
    await tester.tap(find.text('Workout').last);
    await tester.pump();
    await tester.pump(AppMotion.base ~/ 4);
    await tester.tap(find.text('Home').last);
    await tester.pumpAndSettle();
    expect(page(tester), 0);
    expect(selectedTab(tester), 0, reason: 'not left on a page passed');
    await closeDb(tester);
  });

  testWidgets('no swiping while a sheet is open over a tab', (tester) async {
    // Foods loaded before the app opens (writing them later, while the
    // screens watch the database, deadlocks the test).
    await tester.runAsync(() => ensureBundledFoods(db));
    await openHome(tester);
    await tester.tap(find.text('Log Food').last);
    await tester.pumpAndSettle();
    await waitFor(tester, find.byType(FoodRow));
    await tester.tap(find.byType(FoodRow).first);
    await tester.pumpAndSettle();
    expect(find.byType(BottomSheet), findsOneWidget);
    await tester.fling(find.byType(BottomSheet), const Offset(-200, 0), 1000);
    await tester.pumpAndSettle();
    expect(find.byType(BottomSheet), findsOneWidget);
    expect(selectedTab(tester), 2);
    expect(page(tester), 2);
    await closeDb(tester);
  });

  testWidgets('each tab keeps its scroll when swiped away', (tester) async {
    await openHome(tester);
    await tester.tap(find.text('Settings').last);
    await tester.pumpAndSettle();
    final settingsList = find.descendant(
      of: find.byType(SettingsScreen),
      matching: find.byType(Scrollable),
    );
    await tester.drag(settingsList.first, const Offset(0, -400));
    await tester.pumpAndSettle();
    final offset = tester
        .state<ScrollableState>(settingsList.first)
        .position
        .pixels;
    expect(offset, greaterThan(0));

    await tester.tap(find.text('Home'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Settings').last);
    await tester.pumpAndSettle();
    expect(
      tester.state<ScrollableState>(settingsList.first).position.pixels,
      offset,
    );
    await closeDb(tester);
  });
}
