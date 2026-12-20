import 'package:drift/drift.dart'
    show DatabaseConnection, Value, driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pinggan_app/app/app.dart';
import 'package:pinggan_app/app/providers.dart';
import 'package:pinggan_app/data/database.dart';
import 'package:pinggan_app/data/food_queries.dart';
import 'package:pinggan_app/data/progress_queries.dart';
import 'package:pinggan_app/data/queries.dart';
import 'package:pinggan_app/data/settings_queries.dart';
import 'package:pinggan_app/domain/nutrition.dart';

import 'support/fake_prices.dart';

/// Reaching, editing and deleting single items: earlier days' food,
/// finished workouts, weigh-ins and the user's own foods.
void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  final now = DateTime.now();
  final today = isoDay(now);
  final yesterdayDate = DateTime(now.year, now.month, now.day - 1);
  final yesterday = isoDay(yesterdayDate);
  final twoDaysAgo = isoDay(DateTime(now.year, now.month, now.day - 2));

  late AppDatabase db;

  Future<void> start(WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.75;
    addTearDown(tester.view.reset);
    db = AppDatabase(
      DatabaseConnection(
        NativeDatabase.memory(),
        closeStreamsSynchronously: true,
      ),
    );
    await tester.runAsync(
      () => db.saveOnboarding(
        profile: ProfilesCompanion.insert(
          sex: Sex.male,
          birthYear: 1996,
          heightCm: 172,
          activityLevel: ActivityLevel.mostlySitting,
          trainingDaysPerWeek: 4,
          state: 'Selangor',
          district: 'Petaling',
        ),
        goal: GoalsCompanion.insert(
          type: GoalType.maintain,
          rateKgPerWeek: 0,
          kcalTarget: 2400,
          proteinG: 140,
          carbG: 280,
          fatG: 75,
          startDate: twoDaysAgo,
        ),
        weight: BodyMetricsCompanion.insert(date: twoDaysAgo, weightKg: 70),
      ),
    );
  }

  Future<void> pumpApp(WidgetTester tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          databaseProvider.overrideWithValue(db),
          httpClientProvider.overrideWithValue(offlineClient()),
        ],
        child: const PingganApp(),
      ),
    );
    await waitFor(tester, find.text('Breakfast'));
  }

  Future<void> settle(WidgetTester tester) async {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 100)),
    );
    await tester.pumpAndSettle();
  }

  Future<void> scrollTo(WidgetTester tester, Finder f) async {
    await tester.scrollUntilVisible(
      f,
      200,
      scrollable: find.byType(Scrollable).first,
    );
    // Clear of the bottom nav bar, if it's down by it.
    final view = tester.view.physicalSize / tester.view.devicePixelRatio;
    final bottom = tester.getRect(f).bottom;
    if (bottom > view.height - 140) {
      await tester.drag(
        find.byType(Scrollable).first,
        Offset(0, -(bottom - (view.height - 220))),
      );
      await tester.pumpAndSettle();
    }
  }

  Future<void> closeDb(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox());
    await tester.runAsync(db.close);
  }

  testWidgets('an earlier day: open it, move a food, delete one, add one', (
    tester,
  ) async {
    await start(tester);
    final rice = await tester.runAsync(
      () => db
          .into(db.foods)
          .insertReturning(
            FoodsCompanion.insert(
              id: const Value('test-rice'),
              name: 'Test rice',
              source: FoodSource.usda,
              kind: FoodKind.ingredient,
              kcal100g: 130,
              protein100g: 2.7,
              carb100g: 28,
              fat100g: 0.3,
            ),
          ),
    );
    final oats = await tester.runAsync(
      () => db
          .into(db.foods)
          .insertReturning(
            FoodsCompanion.insert(
              id: const Value('test-oats'),
              name: 'Test oats',
              source: FoodSource.usda,
              kind: FoodKind.ingredient,
              kcal100g: 380,
              protein100g: 13,
              carb100g: 67,
              fat100g: 7,
            ),
          ),
    );
    await tester.runAsync(() async {
      for (final f in [rice!, oats!]) {
        await db.logFood(
          food: f,
          day: yesterday,
          slot: MealSlot.breakfast,
          grams: 100,
        );
      }
    });
    await pumpApp(tester);

    // Back a day: "Yesterday" is the title, its date under it, both at
    // their own fixed sizes.
    final todayTitle = tester.widget<Text>(find.text('Today'));
    expect(find.text(DateFormat('EEEE, d MMMM').format(now)), findsOneWidget);
    await tester.tap(find.byTooltip('Previous day'));
    await settle(tester);
    final title = tester.widget<Text>(find.text('Yesterday'));
    expect(
      find.text(DateFormat('EEEE, d MMMM').format(yesterdayDate)),
      findsOneWidget,
    );
    expect(title.style, todayTitle.style);
    expect(
      find.ancestor(
        of: find.text('Yesterday'),
        matching: find.byType(FittedBox),
      ),
      findsNothing,
    );
    expect(find.text('Back to Today'), findsOneWidget);

    await scrollTo(tester, find.text('Breakfast'));
    await tester.tap(find.text('Breakfast'));
    await settle(tester);

    // Move the rice to lunch, the same day.
    await tester.tap(find.byTooltip('More for Test rice'));
    await settle(tester);
    await tester.tap(find.text('Move To…'));
    await settle(tester);
    await tester.tap(find.widgetWithText(ChoiceChip, 'Lunch'));
    await tester.pump();
    await tester.tap(find.widgetWithText(FilledButton, 'Move'));
    await settle(tester);
    var entries = await tester.runAsync(
      () => db.watchEntriesForDay(yesterday).first,
    );
    expect(
      entries!.firstWhere((e) => e.name == 'Test rice').slot,
      MealSlot.lunch,
    );

    // Delete the oats.
    await tester.tap(find.byTooltip('More for Test oats'));
    await settle(tester);
    await tester.tap(find.text('Delete'));
    await settle(tester);
    entries = await tester.runAsync(
      () => db.watchEntriesForDay(yesterday).first,
    );
    expect(entries!.map((e) => e.name), ['Test rice']);

    // Add Food on yesterday's breakfast logs to yesterday.
    await tester.tap(find.widgetWithText(OutlinedButton, 'Add Food'));
    await settle(tester);
    expect(
      find.text('On ${DateFormat('EEEE, d MMMM').format(yesterdayDate)}'),
      findsOneWidget,
    );
    await tester.enterText(find.byType(TextField), 'test oats');
    await waitFor(tester, find.text('Test oats'));
    await tester.tap(find.text('Test oats'));
    await settle(tester);
    await tester.tap(find.textContaining('Add 100 g'));
    await settle(tester);
    entries = await tester.runAsync(
      () => db.watchEntriesForDay(yesterday).first,
    );
    expect(
      entries!.map((e) => e.name),
      containsAll(['Test rice', 'Test oats']),
    );
    final todays = await tester.runAsync(
      () => db.watchEntriesForDay(today).first,
    );
    expect(todays, isEmpty);

    await closeDb(tester);
  });

  testWidgets('a finished workout is deleted from its history page', (
    tester,
  ) async {
    await start(tester);
    await tester.runAsync(() async {
      final s = await db
          .into(db.workoutSessions)
          .insertReturning(
            WorkoutSessionsCompanion.insert(
              date: yesterday,
              startedAt: DateTime.parse('${yesterday}T07:00:00'),
              finishedAt: Value(DateTime.parse('${yesterday}T08:00:00')),
            ),
          );
      await db.customStatement(
        "INSERT INTO exercises (id, name, primary_muscle, equipment, "
        "updated_at) VALUES ('ex:test', 'Test press', 'chest', 'barbell', 0)",
      );
      await db
          .into(db.setLogs)
          .insert(
            SetLogsCompanion.insert(
              sessionId: s.id,
              exerciseId: 'ex:test',
              setNo: 1,
              reps: 8,
              loadKg: 60,
            ),
          );
    });
    await pumpApp(tester);
    await tester.tap(find.text('Progress').last);
    await settle(tester);

    await scrollTo(tester, find.text('All Workouts'));
    await tester.tap(find.text('All Workouts'));
    await settle(tester);
    await tester.tap(find.textContaining('· Workout'));
    await settle(tester);
    await tester.tap(find.byTooltip('Delete Workout'));
    await settle(tester);
    expect(find.text('Delete This Workout?'), findsOneWidget);
    await tester.tap(find.widgetWithText(FilledButton, 'Delete'));
    await settle(tester);

    expect(find.text('Workout deleted.'), findsOneWidget);
    expect(find.textContaining('No workouts yet'), findsOneWidget);

    await closeDb(tester);
  });

  testWidgets('weigh-ins: change one, delete one', (tester) async {
    await start(tester);
    await tester.runAsync(() => db.saveWeight(date: yesterday, kg: 69.6));
    await pumpApp(tester);
    await tester.tap(find.text('Progress').last);
    await settle(tester);

    await scrollTo(tester, find.text('All Weigh-Ins'));
    await tester.tap(find.text('All Weigh-Ins'));
    await settle(tester);
    expect(find.text('69.6 kg'), findsOneWidget);
    expect(find.text('70 kg'), findsOneWidget);

    // Fix yesterday's to 69.4 kg.
    await tester.tap(find.text('69.6 kg'));
    await settle(tester);
    await tester.enterText(find.byType(TextField), '69.4');
    await tester.pump();
    await tester.tap(find.widgetWithText(FilledButton, 'Save'));
    await settle(tester);
    expect(find.text('69.4 kg'), findsOneWidget);

    // Delete the first weigh-in.
    final first = DateFormat('EEE, d MMM y').format(DateTime.parse(twoDaysAgo));
    await tester.tap(find.byTooltip('More for $first'));
    await settle(tester);
    await tester.tap(find.text('Delete'));
    await settle(tester);
    await tester.tap(find.widgetWithText(FilledButton, 'Delete'));
    await settle(tester);

    final all = await tester.runAsync(() => db.watchAllWeights().first);
    expect(all!.map((w) => (w.date, w.weightKg)), [(yesterday, 69.4)]);

    await closeDb(tester);
  });

  testWidgets('one of My Foods is deleted from Settings → My Foods', (
    tester,
  ) async {
    await start(tester);
    await tester.runAsync(
      () => db.addLabelFood(
        name: 'Test bar',
        values: const Per100g(kcal: 400, proteinG: 20, carbG: 50, fatG: 13),
      ),
    );
    await pumpApp(tester);
    await tester.tap(find.text('Settings').last);
    await settle(tester);
    await tester.tap(find.text('My Foods'));
    await waitFor(tester, find.text('Test bar'));
    await settle(tester); // let the page finish sliding in

    await tester.tap(find.byTooltip('More for Test bar'));
    await settle(tester);
    await tester.tap(find.text('Delete'));
    await settle(tester);
    expect(find.text('Delete Test bar?'), findsOneWidget);
    await tester.tap(find.widgetWithText(FilledButton, 'Delete'));
    await settle(tester);

    expect(find.text('Deleted Test bar'), findsOneWidget);
    final n = await tester.runAsync(() => db.watchMyFoodsCount().first);
    expect(n, 0);

    await closeDb(tester);
  });
}

/// Pumps real time until [finder] shows, up to 10 s.
Future<void> waitFor(WidgetTester tester, Finder finder) async {
  for (var i = 0; i < 200 && finder.evaluate().isEmpty; i++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 50)),
    );
    // Fake time moves with real time, so slides (e.g. to a tab) finish.
    await tester.pump(const Duration(milliseconds: 50));
  }
  expect(finder, findsWidgets);
}
