import 'package:drift/drift.dart' show DatabaseConnection, driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pinggan_app/app/app.dart';
import 'package:pinggan_app/app/providers.dart';
import 'package:pinggan_app/data/database.dart';
import 'package:pinggan_app/data/queries.dart';
import 'package:pinggan_app/theme/app_theme.dart';

import 'support/fake_prices.dart';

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

  /// Starts the app and waits (up to 10 s) until [until] is on screen.
  /// Start-up reads assets and the database for real, outside fake time.
  Future<void> pumpApp(WidgetTester tester, Finder until) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          databaseProvider.overrideWithValue(db),
          httpClientProvider.overrideWithValue(offlineClient()),
        ],
        child: const PingganApp(),
      ),
    );
    for (var i = 0; i < 200 && until.evaluate().isEmpty; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 50)),
      );
      // Fake time moves with real time, so slides (e.g. to a tab) finish.
      await tester.pump(const Duration(milliseconds: 50));
    }
  }

  Future<void> closeDb(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.runAsync(db.close);
  }

  testWidgets('a new user starts on Welcome, with starter foods loaded', (
    tester,
  ) async {
    await pumpApp(tester, find.text('Get Started'));

    expect(find.text('Eat well for less.'), findsOneWidget);
    expect(find.text('I Have a Backup'), findsOneWidget);
    final foods = await tester.runAsync(() => db.select(db.foods).get());
    expect(foods, isNotEmpty);

    await closeDb(tester);
  });

  testWidgets('onboarding turns away ages under 18', (tester) async {
    await pumpApp(tester, find.text('Get Started'));
    await tester.tap(find.text('Get Started'));
    await tester.pumpAndSettle();
    expect(find.text('Step 1 of 4'), findsOneWidget);

    final age = find.descendant(
      of: find
          .ancestor(of: find.text('Age'), matching: find.byType(Column))
          .first,
      matching: find.byType(TextFormField),
    );
    await tester.enterText(age.first, '17');
    await tester.tap(find.text('Next'));
    await tester.pump();
    expect(find.text('Pinggan is for ages 18 and up'), findsOneWidget);

    await tester.enterText(age.first, '18');
    await tester.tap(find.text('Next'));
    await tester.pump();
    expect(find.text('Pinggan is for ages 18 and up'), findsNothing);

    await closeDb(tester);
  });

  testWidgets('after onboarding, Today shows the saved targets', (
    tester,
  ) async {
    await tester.runAsync(
      () => db.saveOnboarding(
        profile: ProfilesCompanion.insert(
          sex: Sex.male,
          birthYear: 2002,
          heightCm: 178,
          activityLevel: ActivityLevel.onFeetSome,
          trainingDaysPerWeek: 6,
          state: 'Selangor',
          district: 'Petaling',
        ),
        goal: GoalsCompanion.insert(
          type: GoalType.cut,
          rateKgPerWeek: 0.5,
          kcalTarget: 2730,
          proteinG: 160,
          carbG: 360,
          fatG: 72,
          startDate: '2026-11-20',
        ),
        weight: BodyMetricsCompanion.insert(date: '2026-11-20', weightKg: 80),
      ),
    );
    await pumpApp(tester, find.text('Cut · −0.5 kg/week'));

    expect(find.text('Home'), findsOneWidget);
    expect(find.text('Cut · −0.5 kg/week'), findsOneWidget);
    // The ring's kcal left counts up from 0 the first time Today opens.
    await tester.pump(AppMotion.count);
    expect(find.text('2,730'), findsOneWidget);
    expect(find.text('0 / 160 g'), findsOneWidget);

    // Each tab brings its own colour to the whole app.
    Color accent() =>
        Theme.of(tester.element(find.byType(NavigationBar)))
            .colorScheme
            .primary;
    expect(accent(), TabAccent.today.color);
    await tester.tap(find.text('Workout').last);
    await tester.pumpAndSettle();
    expect(accent(), TabAccent.workout.color);
    await tester.tap(find.text('Progress').last);
    await tester.pumpAndSettle();
    expect(accent(), TabAccent.progress.color);

    await closeDb(tester);
  });
}
