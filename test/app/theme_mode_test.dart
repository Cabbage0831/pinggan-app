import 'package:drift/drift.dart' show DatabaseConnection, driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pinggan_app/app/app.dart';
import 'package:pinggan_app/app/providers.dart';
import 'package:pinggan_app/app/theme_mode.dart';
import 'package:pinggan_app/data/database.dart';
import 'package:pinggan_app/data/queries.dart';
import 'package:pinggan_app/data/settings_queries.dart';
import 'package:pinggan_app/features/common/widgets.dart';
import 'package:pinggan_app/theme/app_theme.dart';

import '../support/fake_prices.dart';

/// The Theme setting (item 18, PR 9): System / Light / Dark.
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

  Future<void> pumpApp(
    WidgetTester tester, {
    ThemeChoice initial = ThemeChoice.system,
  }) => tester.pumpWidget(
    ProviderScope(
      overrides: [
        databaseProvider.overrideWithValue(db),
        httpClientProvider.overrideWithValue(offlineClient()),
        initialThemeChoiceProvider.overrideWithValue(initial),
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

  Brightness brightness(WidgetTester tester) =>
      Theme.of(tester.element(find.byType(Scaffold).first)).brightness;

  Future<void> closeDb(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.runAsync(db.close);
  }

  void phoneIn(WidgetTester tester, Brightness b) {
    tester.platformDispatcher.platformBrightnessTestValue = b;
    addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);
  }

  testWidgets('System follows the phone', (tester) async {
    phoneIn(tester, Brightness.dark);
    await tester.runAsync(onboard);
    await pumpApp(tester);
    await waitFor(tester, find.byType(NavigationBar));
    expect(brightness(tester), Brightness.dark);

    tester.platformDispatcher.platformBrightnessTestValue = Brightness.light;
    await tester.pump();
    expect(brightness(tester), Brightness.light);
    await closeDb(tester);
  });

  testWidgets('the first frame already uses the saved theme', (tester) async {
    // Light picked on a phone in dark mode: the loading screen, drawn
    // before the database answers, is light too (no dark flash).
    phoneIn(tester, Brightness.dark);
    await tester.runAsync(() async {
      await onboard();
      await db.saveThemeChoice(ThemeChoice.light);
    });
    await pumpApp(tester, initial: ThemeChoice.light);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(brightness(tester), Brightness.light);
    await waitFor(tester, find.byType(NavigationBar));
    expect(brightness(tester), Brightness.light);
    await closeDb(tester);
  });

  testWidgets('Settings → Theme switches the whole app', (tester) async {
    tester.view.physicalSize = const Size(1080, 2340);
    tester.view.devicePixelRatio = 2.75;
    addTearDown(tester.view.reset);
    phoneIn(tester, Brightness.light);
    await tester.runAsync(onboard);
    await pumpApp(tester);
    await waitFor(tester, find.byType(NavigationBar));
    await tester.tap(find.text('Settings').last);
    await tester.pumpAndSettle();
    final theme = find.text('Theme');
    await tester.scrollUntilVisible(
      theme,
      300,
      scrollable: find.byType(Scrollable).first,
    );
    // Haptics sits with Theme in the App section now.
    expect(find.text('Haptics'), findsOneWidget);
    await tester.ensureVisible(theme);
    await tester.pump();
    await tester.tap(theme);
    await tester.pumpAndSettle();
    expect(find.byType(SimpleDialog), findsOneWidget);
    expect(find.text('Follows your phone'), findsOneWidget);
    // TalkBack hears which one is on (BUG-039): System, and only System.
    final selected = tester
        .widgetList<ListTile>(find.byType(ListTile))
        .where((t) => t.selected);
    expect(selected, hasLength(1));
    expect((selected.single.title! as Text).data, 'System');
    final semantics = tester.ensureSemantics();
    expect(
      tester.getSemantics(find.widgetWithText(ListTile, 'System')),
      matchesSemantics(
        label: 'System\nFollows your phone',
        isSelected: true,
        hasSelectedState: true,
        isButton: true,
        hasTapAction: true,
        isEnabled: true,
        hasEnabledState: true,
        isFocusable: true,
        hasFocusAction: true,
      ),
    );
    semantics.dispose();
    await tester.tap(find.text('Dark'));
    await waitFor(tester, find.text('Dark'));
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 100)),
    );
    await tester.pump();
    expect(brightness(tester), Brightness.dark);
    expect(await tester.runAsync(db.readThemeChoice), ThemeChoice.dark);
    await closeDb(tester);
  });

  testWidgets('delete buttons use the danger ink in both themes', (
    tester,
  ) async {
    // BUG-040: the red button's text came from onPrimary (teal ink in dark).
    for (final b in Brightness.values) {
      await tester.pumpWidget(
        MaterialApp(
          theme: buildAppTheme(brightness: b),
          home: Builder(
            builder: (context) => TextButton(
              onPressed: () =>
                  confirmDanger(context, title: 'Delete?', body: ''),
              child: const Text('Open'),
            ),
          ),
        ),
      );
      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();
      final c = b == Brightness.dark ? PingganColors.dark : PingganColors.light;
      final button = tester.widget<FilledButton>(find.byType(FilledButton));
      expect(button.style!.foregroundColor!.resolve({}), c.onDanger);
      expect(button.style!.backgroundColor!.resolve({}), c.danger);
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();
    }
  });

  test('status bar icons are light on dark and dark on light', () {
    final dark = systemBarsFor(buildAppTheme(brightness: Brightness.dark));
    expect(dark.statusBarIconBrightness, Brightness.light);
    expect(dark.systemNavigationBarIconBrightness, Brightness.light);
    expect(dark.systemNavigationBarColor, PingganColors.dark.surface);

    final light = systemBarsFor(buildAppTheme());
    expect(light.statusBarIconBrightness, Brightness.dark);
    expect(light.systemNavigationBarIconBrightness, Brightness.dark);
    expect(light.systemNavigationBarColor, PingganColors.light.surface);
  });

  test('each choice maps to its ThemeMode', () {
    expect(themeModeOf(ThemeChoice.system), ThemeMode.system);
    expect(themeModeOf(ThemeChoice.light), ThemeMode.light);
    expect(themeModeOf(ThemeChoice.dark), ThemeMode.dark);
  });
}
