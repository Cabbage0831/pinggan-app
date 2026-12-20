import 'package:drift/drift.dart' show DatabaseConnection, driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pinggan_app/app/app.dart';
import 'package:pinggan_app/app/providers.dart';
import 'package:pinggan_app/app/motion.dart';
import 'package:pinggan_app/features/common/widgets.dart';
import 'package:pinggan_app/features/shell/home_shell.dart';
import 'package:pinggan_app/theme/app_theme.dart';
import 'package:pinggan_app/data/database.dart';
import 'package:pinggan_app/data/queries.dart';
import 'package:pinggan_app/data/settings_queries.dart';

import '../support/fake_prices.dart';

/// Reduce Motion and the tab fade (item 18, PR 10 motion-polish).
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
      await tester.pump();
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

  double tabOpacity(WidgetTester tester) => tester
      .widget<FadeTransition>(
        find
            .descendant(
              of: find.byType(TabFadeIn),
              matching: find.byType(FadeTransition),
            )
            .first,
      )
      .opacity
      .value;

  Future<void> closeDb(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.runAsync(db.close);
  }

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

    // Tabs now change without fading.
    await tester.tap(find.text('Progress'));
    await tester.pump();
    expect(tabOpacity(tester), 1);
    await closeDb(tester);
  });

  testWidgets('a new tab fades in, and each tab keeps its scroll', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1080, 2340);
    tester.view.devicePixelRatio = 2.75;
    addTearDown(tester.view.reset);
    await tester.runAsync(onboard);
    await pumpApp(tester);
    await waitFor(tester, find.byType(NavigationBar));
    expect(tabOpacity(tester), 1, reason: 'the first tab shows at once');

    await tester.tap(find.text('Settings').last);
    await tester.pumpAndSettle();
    final settingsList = find.byType(Scrollable).last;
    await tester.drag(settingsList, const Offset(0, -400));
    await tester.pumpAndSettle();
    final offset = tester.state<ScrollableState>(settingsList).position.pixels;
    expect(offset, greaterThan(0));

    await tester.tap(find.text('Home'));
    await tester.pump();
    await tester.pump(AppMotion.tab ~/ 2);
    expect(tabOpacity(tester), allOf(greaterThan(0), lessThan(1)));
    await tester.pumpAndSettle();
    expect(tabOpacity(tester), 1);

    await tester.tap(find.text('Settings').last);
    await tester.pumpAndSettle();
    expect(tester.state<ScrollableState>(settingsList).position.pixels, offset);
    await closeDb(tester);
  });
}
