import 'package:drift/drift.dart' show DatabaseConnection, driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pinggan_app/app/providers.dart';
import 'package:pinggan_app/data/database.dart';
import 'package:pinggan_app/data/food_queries.dart';
import 'package:pinggan_app/data/meal_scan_queries.dart';
import 'package:pinggan_app/data/meal_scanner.dart';
import 'package:pinggan_app/data/queries.dart';
import 'package:pinggan_app/data/scan_quota.dart';
import 'package:pinggan_app/data/settings_queries.dart';
import 'package:pinggan_app/data/seed/bundled_foods.dart';
import 'package:pinggan_app/domain/nutrition.dart';
import 'package:pinggan_app/features/log_food/log_food_screen.dart';
import 'package:pinggan_app/features/meals/add_plate_food_screen.dart';
import 'package:pinggan_app/features/meals/meal_scan_flow.dart';
import 'package:pinggan_app/theme/app_theme.dart';

import 'support/fake_label_scan.dart';
import 'support/fake_meal_scan.dart';
import 'support/fake_prices.dart';
import 'support/haptics.dart';

/// The review screen's list.
final _reviewList = find.descendant(
  of: find.byType(MealScanReviewScreen),
  matching: find.byType(ListView),
);

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  late AppDatabase db;
  late MemoryMealPhotoStore photos;
  final today = isoDay(DateTime.now());

  Future<void> open(
    WidgetTester tester,
    FakeMealScanner scanner, {
    Future<void> Function(AppDatabase db)? seed,
    FakeLabelPhotoPicker? picker,
  }) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.75;
    addTearDown(tester.view.reset);
    db = AppDatabase(
      DatabaseConnection(
        NativeDatabase.memory(),
        closeStreamsSynchronously: true,
      ),
    );
    photos = MemoryMealPhotoStore();
    if (seed != null) await tester.runAsync(() => seed(db));
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          databaseProvider.overrideWithValue(db),
          httpClientProvider.overrideWithValue(FakePriceServer().client),
          mealScannerProvider.overrideWithValue(scanner),
          mealPhotoPickerProvider.overrideWithValue(
            picker ?? FakeLabelPhotoPicker(),
          ),
          mealPhotoStoreProvider.overrideWithValue(photos),
        ],
        child: MaterialApp(
          theme: buildAppTheme(accent: TabAccent.logFood),
          home: const LogFoodScreen(slot: MealSlot.lunch, pushed: true),
        ),
      ),
    );
    await tester.pumpAndSettle();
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

  /// Scrolls the review screen until [finder] is on screen, then taps it.
  Future<void> tapIn(WidgetTester tester, Finder finder) async {
    await tester.dragUntilVisible(finder, _reviewList, const Offset(0, -150));
    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();
    await tester.tap(finder);
    await tester.pump();
  }

  Future<void> close(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox());
    await tester.runAsync(db.close);
  }

  testWidgets('hidden when the build has no scan Worker', (tester) async {
    await open(tester, FakeMealScanner(isAvailable: false));
    expect(find.text('Snap Meal'), findsNothing);
    await tester.tap(find.text('Ate Out'));
    await tester.pumpAndSettle();
    expect(find.text('Snap a New One'), findsNothing);
    await close(tester);
  });

  testWidgets('camera refused: says how to allow it', (tester) async {
    await open(
      tester,
      FakeMealScanner(),
      picker: FakeLabelPhotoPicker(
        error: PlatformException(code: 'camera_access_denied'),
      ),
    );
    await tester.tap(find.text('Snap Meal'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Take Photo'));
    await tester.pumpAndSettle();
    expect(find.textContaining('allowed to use the camera'), findsOneWidget);
    await close(tester);
  });

  testWidgets('one price for the whole meal only once it has items', (
    tester,
  ) async {
    const wholeMeal = 'Logged it already? One price for the whole meal';
    // Foods loaded before the screen opens: loading them mid-test writes
    // AppMeta while the screen watches it (the Haptics setting), and a
    // write inside runAsync while a watched query waits on fake time
    // deadlocks the test.
    await open(
      tester,
      FakeMealScanner(isAvailable: false),
      seed: ensureBundledFoods,
    );
    // Nothing in lunch yet: no price paid to share.
    await tester.tap(find.text('Ate Out'));
    await tester.pumpAndSettle();
    expect(find.text(wholeMeal), findsNothing);
    await tester.tapAt(const Offset(20, 40)); // close the sheet
    await tester.pumpAndSettle();

    await tester.runAsync(() async {
      await db.logFood(
        food: (await db.foodById('usda:171287'))!,
        day: today,
        slot: MealSlot.lunch,
        grams: 100,
      );
    });
    await tester.tap(find.text('Ate Out'));
    await waitFor(tester, find.text(wholeMeal));
    await close(tester);
  });

  testWidgets('Snap a New One opens once Ate Out has slid away', (
    tester,
  ) async {
    // Two sheets sliding at once dropped frames, so the photo sheet waits
    // for the Ate Out sheet's own slide-out, not a guessed delay.
    await open(tester, FakeMealScanner(result: nasiLemakScan()));
    await tester.tap(find.text('Ate Out'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Snap a New One'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    // Mid slide-out: the Ate Out sheet is still there, the next one isn't.
    expect(find.text('Snap a New One'), findsOneWidget);
    expect(find.textContaining('sent to Google Gemini'), findsNothing);
    await tester.pumpAndSettle();
    expect(find.text('Snap a New One'), findsNothing);
    expect(find.textContaining('sent to Google Gemini'), findsOneWidget);
    await close(tester);
  });

  testWidgets('snap, check, change, save as a dish eaten out', (tester) async {
    final scanner = FakeMealScanner(result: nasiLemakScan());
    await open(tester, scanner);
    // Log Food's bar has both ways in.
    expect(find.text('Snap Meal'), findsOneWidget);

    // Ate Out offers Snap a New One next to your dishes.
    await tester.tap(find.text('Ate Out'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Snap a New One'));
    await tester.pumpAndSettle();
    expect(find.textContaining('sent to Google Gemini'), findsOneWidget);
    await tester.enterText(find.byType(TextField).last, 'extra sambal');
    await tester.tap(find.text('Take Photo'));
    await waitFor(tester, find.text('Check Your Meal'));
    await tester.pumpAndSettle();
    expect(scanner.lastNote, 'extra sambal');

    expect(find.text('Estimate · Rough Guess'), findsOneWidget);
    expect(find.text('785'), findsOneWidget);
    // Take the sambal off: 785 - 105.
    await tapIn(tester, find.byTooltip('Remove Sambal'));
    expect(find.text('680'), findsOneWidget);
    expect(find.text('785'), findsNothing);

    // Ate out or home-cooked has to be picked.
    await tester.tap(find.text('Save Meal'));
    await tester.pump();
    await tester.dragUntilVisible(
      find.text('Pick Ate Out or Home-Cooked.'),
      _reviewList,
      const Offset(0, -150),
    );
    expect(find.text('Pick Ate Out or Home-Cooked.'), findsOneWidget);

    // Saved to My Dishes unless switched off.
    await tester.dragUntilVisible(
      find.byType(Switch),
      _reviewList,
      const Offset(0, 150),
    );
    expect(tester.widget<Switch>(find.byType(Switch)).value, isTrue);
    await tapIn(tester, find.text('Ate Out'));
    await tester.enterText(
      find.widgetWithText(TextField, 'Price You Paid (Optional)'),
      '8.50',
    );
    await tester.tap(find.text('Save Meal'));
    await waitFor(tester, find.textContaining('Added Nasi lemak'));

    final entries = await tester.runAsync(
      () => db.watchEntriesForDay(today).first,
    );
    final e = entries!.single;
    expect(e.name, 'Nasi lemak with fried chicken');
    expect(e.slot, MealSlot.lunch);
    expect(e.kcal, 680);
    expect(e.costRm, 8.5);
    expect(e.inputMethod, InputMethod.photo);
    expect(photos.photos.keys, [e.photo]);
    await close(tester);
  });

  testWidgets('a scan of one of your dishes is saved as that dish', (
    tester,
  ) async {
    final scanner = FakeMealScanner(result: nasiLemakScan());
    await open(tester, scanner);
    await tester.runAsync(
      () => db.logScannedMeal(
        day: '2026-12-01',
        slot: MealSlot.lunch,
        name: 'Nasi lemak with fried chicken',
        plate: nasiLemakScan().total,
      ),
    );

    // Ate Out offers Snap a New One next to your dishes.
    await tester.tap(find.text('Ate Out'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Snap a New One'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Choose From Gallery'));
    await waitFor(tester, find.text('Check Your Meal'));
    await tester.pumpAndSettle();
    expect(scanner.lastDishes, ['Nasi lemak with fried chicken']);
    expect(find.textContaining('becomes the average'), findsOneWidget);

    await tapIn(tester, find.text('Home-Cooked'));
    await tester.tap(find.text('Save Meal'));
    await waitFor(tester, find.textContaining('Added Nasi lemak'));

    final dishes = await tester.runAsync(db.myDishes);
    expect(dishes, hasLength(1));
    final e = (await tester.runAsync(() => db.watchEntriesForDay(today).first))!
        .single;
    expect(e.foodId, dishes!.single.id);
    expect(e.costRm, isNull);
    await close(tester);
  });

  testWidgets('a failed scan says why and saves nothing', (tester) async {
    await open(
      tester,
      FakeMealScanner(error: const MealScanException(MealScanFailure.busy)),
    );
    // Ate Out offers Snap a New One next to your dishes.
    await tester.tap(find.text('Ate Out'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Snap a New One'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Take Photo'));
    await waitFor(tester, find.textContaining('used up for today'));
    expect(find.text('Check Your Meal'), findsNothing);
    await close(tester);
  });

  /// Loads the bundled foods (the app does it at start-up), then Snap Meal
  /// from Log Food's bar, up to the review screen.
  Future<void> snapToReview(WidgetTester tester) async {
    await tester.runAsync(() => ensureBundledFoods(db));
    await tester.tap(find.text('Snap Meal'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Take Photo'));
    await waitFor(tester, find.text('Check Your Meal'));
    await tester.pumpAndSettle();
  }

  /// Add Food on the review: picks [query]'s [food] at [serving].
  Future<void> addFood(
    WidgetTester tester, {
    required String query,
    required String food,
    required String serving,
    required String button,
  }) async {
    await tapIn(tester, find.text('Add Food'));
    await waitFor(tester, find.text('Search foods'));
    await tester.enterText(
      find.descendant(
        of: find.byType(AddPlateFoodScreen),
        matching: find.byType(TextField),
      ),
      query,
    );
    await waitFor(tester, find.text(food));
    await tester.tap(find.text(food).first);
    await waitFor(tester, find.text(serving));
    await tester.pumpAndSettle();
    await tester.tap(find.text(serving));
    await tester.pumpAndSettle();
    // No cost here: the meal's own price covers the plate.
    expect(find.text('No price for this food yet.'), findsNothing);
    expect(find.textContaining('RM'), findsNothing);
    await tester.tap(find.textContaining(button));
    await waitFor(tester, find.text('Check Your Meal'));
    await tester.pumpAndSettle();
  }

  testWidgets('a dish added to the plate shows and changes as a portion', (
    tester,
  ) async {
    await open(tester, FakeMealScanner(result: nasiLemakScan()));
    // BUG-028: a dish's 400 g is a plate convention, not a weight.
    await tester.runAsync(
      () => db.addDish(
        name: 'Aunty Roti Special',
        plate: const Macros(kcal: 300, proteinG: 8, carbG: 40, fatG: 12),
      ),
    );
    await snapToReview(tester);
    expect(find.text('785'), findsOneWidget);

    await addFood(
      tester,
      query: 'aunty roti',
      food: 'Aunty Roti Special',
      serving: 'Regular',
      button: 'Add Regular',
    );
    expect(find.text('Aunty Roti Special · Regular'), findsOneWidget);
    expect(find.textContaining('400 g'), findsNothing);
    expect(find.text('1085'), findsOneWidget);

    // Changing it offers portions again, not a weight in grams.
    await tapIn(tester, find.text('Aunty Roti Special · Regular'));
    await tester.pumpAndSettle();
    expect(find.widgetWithText(TextField, 'Weight'), findsNothing);
    await tester.tap(find.text('Small'));
    await tester.pumpAndSettle();
    await tester.tap(find.textContaining('Update Small'));
    await tester.pumpAndSettle();
    expect(find.text('Aunty Roti Special · Small'), findsOneWidget);
    expect(find.text('1010'), findsOneWidget);
    await close(tester);
  });

  testWidgets('a food Gemini missed is added from your foods and saved', (
    tester,
  ) async {
    await open(tester, FakeMealScanner(result: nasiLemakScan()));
    await snapToReview(tester);
    expect(find.text('785'), findsOneWidget);

    // The picker: no Best Value, no Saved Meals, no cost on the amount.
    await tapIn(tester, find.text('Add Food'));
    await waitFor(tester, find.text('Search foods'));
    expect(find.text('Best Value'), findsNothing);
    expect(find.text('Saved Meals'), findsNothing);
    expect(find.text('My Foods'), findsOneWidget);
    expect(find.text('Recent'), findsOneWidget);
    // Back without picking adds nothing.
    await tester.tap(find.byTooltip('Back').last);
    await tester.pumpAndSettle();
    expect(find.text('Added'), findsNothing);
    expect(find.text('785'), findsOneWidget);

    await addFood(
      tester,
      query: 'egg',
      food: 'Eggs',
      serving: '1 large egg · 50 g',
      button: 'Add 50 g',
    );
    expect(find.text('Eggs · 50 g'), findsOneWidget);
    expect(find.text('Added'), findsOneWidget);
    expect(find.text('857'), findsOneWidget);
    // Picking logs nothing by itself.
    expect(
      await tester.runAsync(() => db.watchEntriesForDay(today).first),
      isEmpty,
    );

    // An added food's amount is changed in the sheet it was added with.
    await tapIn(tester, find.text('Eggs · 50 g'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('100 g'));
    await tester.pumpAndSettle();
    await tester.tap(find.textContaining('Update 100 g'));
    await tester.pumpAndSettle();
    expect(find.text('Eggs · 100 g'), findsOneWidget);
    expect(find.text('928'), findsOneWidget);

    await tapIn(tester, find.text('Home-Cooked'));
    await tester.tap(find.text('Save Meal'));
    await waitFor(tester, find.textContaining('Added Nasi lemak'));

    final e = (await tester.runAsync(() => db.watchEntriesForDay(today).first))!
        .single;
    expect(e.kcal, closeTo(928, 1));
    // The dish's Regular plate is this (only) photo's plate, egg included.
    final dish = (await tester.runAsync(db.myDishes))!.single;
    expect(macrosFor(dish, grams: dishPlateGrams).kcal, closeTo(e.kcal, 1e-6));
    await close(tester);
  });

  testWidgets('every scanned item can be swapped for your own foods', (
    tester,
  ) async {
    await open(tester, FakeMealScanner(result: nasiLemakScan()));
    await snapToReview(tester);
    for (final name in ['Sambal', 'Coconut rice', 'Fried chicken drumstick']) {
      await tapIn(tester, find.byTooltip('Remove $name'));
    }
    await addFood(
      tester,
      query: 'egg',
      food: 'Eggs',
      serving: '1 large egg · 50 g',
      button: 'Add 50 g',
    );
    expect(find.text('72'), findsOneWidget);

    await tapIn(tester, find.text('Home-Cooked'));
    await tester.tap(find.text('Save Meal'));
    await waitFor(tester, find.textContaining('Added Nasi lemak'));
    final e = (await tester.runAsync(() => db.watchEntriesForDay(today).first))!
        .single;
    expect(e.kcal, closeTo(72, 1));
    await close(tester);
  });

  /// Today's scans so far, as the quota stores them.
  Future<void> Function(AppDatabase) used(int scans) =>
      (db) => db.writeMeta(scanQuotaKey, '$today|$scans');

  testWidgets('the start sheet says the photo is kept, and when few scans '
      'are left', (tester) async {
    await open(
      tester,
      FakeMealScanner(result: nasiLemakScan()),
      seed: used(scansPerDay - 3),
    );
    await tester.tap(find.text('Snap Meal'));
    await tester.pumpAndSettle();
    expect(find.textContaining('kept on this phone'), findsOneWidget);
    expect(find.text('3 scans left today.'), findsOneWidget);
    expect(find.widgetWithText(TextField, 'Note (Optional)'), findsOneWidget);
    await close(tester);
  });

  testWidgets('used up: Take Photo is off', (tester) async {
    final scanner = FakeMealScanner(result: nasiLemakScan());
    await open(tester, scanner, seed: used(scansPerDay));
    await tester.tap(find.text('Snap Meal'));
    await tester.pumpAndSettle();
    expect(
      find.text('Today\'s scans are used up. They reset at midnight.'),
      findsOneWidget,
    );
    await tester.tap(find.text('Take Photo'));
    await tester.pumpAndSettle();
    expect(find.text('Looking at your meal…'), findsNothing);
    expect(scanner.scans, 0);
    await close(tester);
  });

  testWidgets('how sure it is shows as words and an icon', (tester) async {
    await open(
      tester,
      FakeMealScanner(result: nasiLemakScan(confidence: 'high')),
    );
    await snapToReview(tester);
    expect(find.text('Estimate · Fairly Sure'), findsOneWidget);
    expect(find.byIcon(Icons.check_circle_outline), findsOneWidget);
    await close(tester);

    await open(
      tester,
      FakeMealScanner(result: nasiLemakScan(confidence: 'low')),
    );
    await snapToReview(tester);
    expect(find.text('Estimate · Hard to Tell'), findsOneWidget);
    expect(find.byIcon(Icons.warning_amber_rounded), findsOneWidget);
    await close(tester);
  });

  testWidgets('an item with no weight is marked', (tester) async {
    await open(tester, FakeMealScanner(result: nasiLemakScan(sambalGrams: 0)));
    await snapToReview(tester);
    final mark = find.text('No Weight');
    await tester.dragUntilVisible(mark, _reviewList, const Offset(0, -150));
    expect(mark, findsOneWidget);
    await close(tester);
  });

  testWidgets('a finished scan buzzes once', (tester) async {
    final calls = recordHaptics(tester);
    await open(tester, FakeMealScanner(result: nasiLemakScan()));
    await snapToReview(tester);
    expect(calls, ['HapticFeedbackType.lightImpact']);
    await close(tester);
  });
}
