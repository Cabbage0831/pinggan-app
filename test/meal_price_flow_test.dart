import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart' show DatabaseConnection, driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pinggan_app/app/app.dart';
import 'package:pinggan_app/app/providers.dart';
import 'package:pinggan_app/data/database.dart';
import 'package:pinggan_app/data/food_queries.dart';
import 'package:pinggan_app/data/price_queries.dart';
import 'package:pinggan_app/data/queries.dart';
import 'package:pinggan_app/data/seed/bundled_foods.dart';

import 'support/fake_prices.dart';

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  testWidgets('ate out: the price paid becomes the meal\'s cost', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.75;
    addTearDown(tester.view.reset);

    final db = AppDatabase(
      DatabaseConnection(
        NativeDatabase.memory(),
        closeStreamsSynchronously: true,
      ),
    );
    final today = isoDay(DateTime.now());
    await tester.runAsync(() async {
      await importBundledFoods(
        db,
        jsonDecode(File('assets/data/starter_foods.json').readAsStringSync())
            as Map<String, dynamic>,
      );
      await db.saveOnboarding(
        profile: ProfilesCompanion.insert(
          sex: Sex.female,
          birthYear: 1998,
          heightCm: 160,
          activityLevel: ActivityLevel.mostlySitting,
          trainingDaysPerWeek: 3,
          state: 'Selangor',
          district: 'Petaling',
        ),
        goal: GoalsCompanion.insert(
          type: GoalType.maintain,
          rateKgPerWeek: 0,
          kcalTarget: 1900,
          proteinG: 100,
          carbG: 230,
          fatG: 60,
          startDate: today,
        ),
        weight: BodyMetricsCompanion.insert(date: today, weightKg: 55),
      );
      for (final (id, g) in [('usda:171287', 100.0), ('usda:171077', 150.0)]) {
        await db.logFood(
          food: (await db.foodById(id))!,
          day: today,
          slot: MealSlot.lunch,
          grams: g,
        );
      }
    });

    Future<void> waitFor(Finder finder) async {
      for (var i = 0; i < 200 && finder.evaluate().isEmpty; i++) {
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 50)),
        );
        // Fake time moves with real time, so slides (e.g. to a tab) finish.
        await tester.pump(const Duration(milliseconds: 50));
      }
      expect(finder, findsWidgets);
    }

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          databaseProvider.overrideWithValue(db),
          httpClientProvider.overrideWithValue(offlineClient()),
        ],
        child: const PingganApp(),
      ),
    );
    await waitFor(find.text('Lunch'));
    // The meals sit low on Home; clear of the bottom nav bar first.
    await tester.drag(find.byType(Scrollable).first, const Offset(0, -300));
    await tester.pump();
    await tester.tap(find.text('Lunch'));
    await waitFor(find.text('Ate Out? Pick the Dish and Price'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1)); // let the page slide in
    // Offline with no price files: the items have no price yet.
    expect(find.text('2 items · 2 without a price'), findsOneWidget);

    // Cancelling a dialog lets it finish closing without a crash (it once
    // disposed its text field too early).
    await tester.tap(find.byTooltip('More for Eggs'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    await tester.tap(find.text('Change Price'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    await tester.enterText(find.byType(TextField).last, '2');
    await tester.tap(find.text('Cancel'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(tester.takeException(), isNull);
    expect(find.text('2 items · 2 without a price'), findsOneWidget);

    await tester.tap(find.text('Save as a Meal'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    await tester.tap(find.text('Cancel'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(tester.takeException(), isNull);

    // Saving a price for one item.
    await tester.tap(find.byTooltip('More for Eggs'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    await tester.tap(find.text('Change Price'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    await tester.enterText(find.byType(TextField).last, '1.20');
    await tester.pump();
    await tester.tap(find.text('Save'));
    await waitFor(find.text('2 items · 1 without a price'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('RM 1.20'), findsWidgets);

    // Everything's logged already: one price for the whole meal.
    await tester.tap(find.text('Ate Out? Pick the Dish and Price'));
    // No dishes yet, so the sheet opens on the quick estimate.
    await waitFor(find.text('Logged it already? One price for the whole meal'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    await tester.ensureVisible(
      find.text('Logged it already? One price for the whole meal'),
    );
    await tester.pump();
    await tester.tap(
      find.text('Logged it already? One price for the whole meal'),
    );
    await waitFor(find.text('How the Cost Is Split'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    await tester.enterText(
      find.widgetWithText(TextField, 'Price You Paid'),
      '9',
    );
    await tester.pump();
    await tester.tap(find.text('Save Price Paid · RM 9.00'));
    await waitFor(find.text('Ate out · RM 9.00 paid, shared by calories'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('2 items · price paid'), findsOneWidget);
    expect(find.text('Share of price paid, by calories'), findsNWidgets(2));

    final lunch = await tester.runAsync(
      () => db.watchEntriesForDay(today).first,
    );
    expect(lunch!.fold(0.0, (a, e) => a + e.costRm!), closeTo(9, 1e-9));

    Future<void> settle() async {
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
    }

    Future<void> tapText(String label) async {
      final f = find.text(label);
      await tester.ensureVisible(f);
      await settle();
      await tester.tap(f);
    }

    // A dish eaten out, new: a quick estimate with calories and protein.
    await tapText('Ate Out? Pick the Dish and Price');
    await waitFor(find.widgetWithText(TextField, 'Calories'));
    await settle();
    await tester.enterText(
      find.widgetWithText(TextField, 'Dish'),
      'Mee goreng',
    );
    await tester.enterText(
      find.widgetWithText(TextField, 'Price You Paid'),
      '6',
    );
    await tester.enterText(find.widgetWithText(TextField, 'Calories'), '660');
    await tester.enterText(find.widgetWithText(TextField, 'Protein'), '20');
    await settle();
    expect(find.text('carbs (est.)'), findsOneWidget);
    await tapText('Add Dish · RM 6.00');
    await waitFor(find.text('Mee goreng · Regular'));
    await settle();
    // The meal had a price paid, so the dish's price joins it.
    expect(find.text('Ate out · RM 15.00 paid, shared by calories'), findsOne);

    // Next time it's one tap, at the price paid last time.
    await tester.scrollUntilVisible(
      find.text('Ate Out? Pick the Dish and Price'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await settle();
    await tester.tap(find.text('Ate Out? Pick the Dish and Price'));
    await waitFor(find.text('Mee goreng'));
    await settle();
    expect(find.textContaining('last RM 6.00'), findsOneWidget);
    await tester.tap(find.text('Mee goreng'));
    await settle();
    expect(find.text('Add Regular · RM 6.00'), findsOneWidget);
    // Prices are per gram: a Large plate is filled in at the Large price.
    await tester.tap(find.text('Large'));
    await settle();
    expect(find.text('Add Large · RM 8.40'), findsOneWidget);
    await tester.tap(find.text('Regular'));
    await settle();
    expect(find.text('Add Regular · RM 6.00'), findsOneWidget);
    // A price the user typed stays when the portion changes.
    await tester.enterText(
      find.widgetWithText(TextField, 'Price You Paid'),
      '6',
    );
    await tester.tap(find.text('Large'));
    await settle();
    await tapText('Add Large · RM 6.00');
    await waitFor(find.text('Mee goreng · Large'));
    await settle();
    final paid = await tester.runAsync(
      () => db.paymentFor(today, MealSlot.lunch),
    );
    expect(paid!.priceRm, 21);
    final dishes = await tester.runAsync(
      () => db.watchEntriesForDay(today).first,
    );
    final large = dishes!.singleWhere((e) => e.grams == 560);
    expect(large.kcal, closeTo(660 * 1.4, 1e-9));
    expect(dishes.fold(0.0, (a, e) => a + e.costRm!), closeTo(21, 1e-9));

    await tester.pageBack();
    await settle(); // let Meal detail slide away
    await waitFor(find.textContaining('price paid'));
    expect(find.text('RM 21.00'), findsWidgets); // spend card and lunch row

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.runAsync(db.close);
  });
}
