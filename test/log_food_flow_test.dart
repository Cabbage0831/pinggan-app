import 'package:drift/drift.dart' show DatabaseConnection, driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pinggan_app/app/app.dart';
import 'package:pinggan_app/app/providers.dart';
import 'package:pinggan_app/data/database.dart';
import 'package:pinggan_app/data/food_queries.dart';
import 'package:pinggan_app/data/queries.dart';

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  testWidgets('log one large egg for breakfast from Today', (tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.75;
    addTearDown(tester.view.reset);

    final db = AppDatabase(
      DatabaseConnection(
        NativeDatabase.memory(),
        closeStreamsSynchronously: true,
      ),
    );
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
          startDate: isoDay(DateTime.now()),
        ),
        weight: BodyMetricsCompanion.insert(
          date: isoDay(DateTime.now()),
          weightKg: 80,
        ),
      ),
    );

    /// Pumps real time until [finder] shows, up to 10 s.
    Future<void> waitFor(Finder finder) async {
      for (var i = 0; i < 200 && finder.evaluate().isEmpty; i++) {
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 50)),
        );
        await tester.pump();
      }
      expect(finder, findsWidgets);
    }

    await tester.pumpWidget(
      ProviderScope(
        overrides: [databaseProvider.overrideWithValue(db)],
        child: const PingganApp(),
      ),
    );
    await waitFor(find.text('Breakfast'));

    // Breakfast is empty, so its row offers "Add food".
    await tester.tap(find.widgetWithText(OutlinedButton, 'Add food').first);
    await waitFor(find.text('Search foods'));

    await tester.enterText(find.byType(TextField), 'egg');
    await waitFor(find.text('Eggs'));
    await tester.tap(find.text('Eggs'));
    await waitFor(find.text('1 large egg · 50 g'));
    await tester.pump(
      const Duration(seconds: 1),
    ); // let the sheet finish sliding up

    await tester.tap(find.text('1 large egg · 50 g'));
    await tester.pump();
    // 50 g of USDA whole egg at 143 kcal per 100 g.
    await tester.tap(find.text('Add 50 g · 72 kcal'));
    await waitFor(find.textContaining('Added 50 g Eggs to breakfast'));
    expect(find.textContaining("See it in Today's meals"), findsOneWidget);

    // The popup's button closes Log food and shows Today's meals.
    await tester.pump(const Duration(seconds: 1)); // let the popup slide in
    await tester.tap(find.text('View on Today'));
    await tester.pump(const Duration(seconds: 1)); // let Log food close
    await waitFor(find.text('72 kcal'));
    // Only the Log food tab is left; the page opened from Today is closed.
    expect(
      tester.state<NavigatorState>(find.byType(Navigator).first).canPop(),
      isFalse,
    );
    expect(find.text('Meals'), findsOneWidget);
    expect(find.text('72 kcal'), findsWidgets);

    final entries = await tester.runAsync(
      () => db.watchEntriesForDay(isoDay(DateTime.now())).first,
    );
    expect(entries!.single.slot, MealSlot.breakfast);
    expect(entries.single.kcal, closeTo(71.5, 1e-9));

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.runAsync(db.close);
  });
}
