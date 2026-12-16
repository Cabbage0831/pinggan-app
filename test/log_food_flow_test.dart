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
import 'package:pinggan_app/features/log_food/log_food_screen.dart';

import 'support/fake_prices.dart';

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
        overrides: [
          databaseProvider.overrideWithValue(db),
          httpClientProvider.overrideWithValue(FakePriceServer().client),
        ],
        child: const PingganApp(),
      ),
    );
    await waitFor(find.text('Breakfast'));
    // Prices download in the background (build item 5).
    await waitFor(find.text('Price data updated 19 Nov.', skipOffstage: false));

    // Breakfast is empty, so its row offers "Add food".
    final addFood = find.widgetWithText(OutlinedButton, 'Add Food').first;
    await tester.ensureVisible(addFood);
    await tester.pump();
    await tester.tap(addFood);
    await waitFor(find.text('Search foods'));

    // Other names find foods; dishes point to Ate Out (item 13).
    await tester.enterText(find.byType(TextField), 'isi ayam');
    await waitFor(find.text('Chicken breast fillet (boneless, skinless)'));
    expect(find.text(ateOutHint), findsOneWidget);
    // No food is both, so the closest (rice) show under a note (item 15).
    await tester.enterText(find.byType(TextField), 'nasi lemak');
    await waitFor(find.text(closestHint));
    expect(find.text('Rice, white'), findsWidgets);
    expect(find.textContaining(ateOutHint), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'zzzz');
    await waitFor(find.text('No match'));

    await tester.enterText(find.byType(TextField), 'egg');
    await waitFor(find.text('Eggs'));
    await tester.tap(find.text('Eggs'));
    await waitFor(find.text('1 large egg · 50 g'));
    await tester.pump(
      const Duration(seconds: 1),
    ); // let the sheet finish sliding up

    await tester.tap(find.text('1 large egg · 50 g'));
    await tester.pump();
    // The cost and where its price comes from (FR-COST-4).
    expect(
      find.text(
        'District median, Petaling · RM 14.19 per 30 eggs · price from 19 Nov',
      ),
      findsOneWidget,
    );
    expect(find.textContaining('Source: DOSM PriceCatcher'), findsOneWidget);
    // 50 g of USDA whole egg at 143 kcal per 100 g; 50 g ÷ 88% edible of a
    // 1,875 g tray at RM 14.19.
    await tester.tap(find.text('Add 50 g · 72 kcal · RM 0.43'));
    await waitFor(find.textContaining('Added 50 g Eggs to breakfast'));
    expect(find.textContaining('See it on Home'), findsOneWidget);

    // The popup's button closes Log food and shows the meals on Home.
    await tester.pump(const Duration(seconds: 1)); // let the popup slide in
    await tester.tap(find.text('View on Home'));
    await tester.pump(const Duration(seconds: 1)); // let Log food close
    await waitFor(find.text('72 kcal'));
    // Only the Log food tab is left; the page opened from Today is closed.
    expect(
      tester.state<NavigatorState>(find.byType(Navigator).first).canPop(),
      isFalse,
    );
    expect(find.text('Meals'), findsOneWidget);
    expect(find.text('72 kcal'), findsWidgets);
    // Today's spend and the breakfast row (FR-COST-10).
    expect(find.text('RM 0.43'), findsWidgets);

    final entries = await tester.runAsync(
      () => db.watchEntriesForDay(isoDay(DateTime.now())).first,
    );
    expect(entries!.single.slot, MealSlot.breakfast);
    expect(entries.single.kcal, closeTo(71.5, 1e-9));
    expect(entries.single.costRm, 0.43);
    expect(entries.single.priceLevel, PriceLevel.district);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.runAsync(db.close);
  });
}
