import 'dart:async';

import 'package:drift/drift.dart'
    show
        ApplyInterceptorConnection,
        DatabaseConnection,
        QueryExecutor,
        QueryInterceptor,
        driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pinggan_app/app/app.dart';
import 'package:pinggan_app/app/providers.dart';
import 'package:pinggan_app/data/database.dart';
import 'package:pinggan_app/data/food_queries.dart';
import 'package:pinggan_app/data/queries.dart';
import 'package:pinggan_app/domain/nutrition.dart';
import 'package:pinggan_app/domain/pricing.dart';
import 'package:pinggan_app/features/log_food/food_picker.dart';
import 'package:pinggan_app/features/log_food/hide_on_scroll.dart';
import 'package:pinggan_app/features/log_food/log_food_screen.dart';

import 'package:pinggan_app/theme/app_theme.dart';

import 'support/fake_prices.dart';
import 'support/haptics.dart';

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
        // Fake time moves with real time, so slides (e.g. to a tab) finish.
        await tester.pump(const Duration(milliseconds: 50));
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
    // Prices download in the background (build item 5); Settings says so.
    // Tabs are built when first visited, so look there and come back.
    await tester.tap(find.text('Settings').last);
    await waitFor(
      find.textContaining('Price data updated 19 Nov', skipOffstage: false),
    );
    await tester.tap(find.text('Home'));
    await waitFor(find.text('Breakfast'));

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
    await waitFor(find.text('No Match'));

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

  group('value and quick-add (item 18)', () {
    late AppDatabase db;

    Future<void> waitFor(WidgetTester tester, Finder finder) async {
      for (var i = 0; i < 200 && finder.evaluate().isEmpty; i++) {
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 50)),
        );
        // Fake time moves too, so snack bars can slide in and out.
        await tester.pump(const Duration(milliseconds: 50));
      }
      expect(finder, findsWidgets);
    }

    Future<void> open(
      WidgetTester tester, {
      bool waitForList = true,
      _HeldPrices? held,
      int filler = 0,
    }) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 2.75;
      addTearDown(tester.view.reset);
      final connection = DatabaseConnection(
        NativeDatabase.memory(),
        closeStreamsSynchronously: true,
      );
      db = AppDatabase(
        held == null ? connection : connection.interceptWith(held),
      );
      // Label foods with the user's own price for 1 kg, so their value is
      // known without price downloads.
      Future<Food> priced(String name, double protein, double rmPerKg) =>
          db.addLabelFood(
            name: name,
            values: Per100g(kcal: 150, proteinG: protein, carbG: 5, fatG: 5),
            packGrams: 1000,
            priceRm: rmPerKg,
          );
      await tester.runAsync(() async {
        final tofu = await priced('Test tofu', 30, 1); // 300 g per RM
        await priced('Test fish', 20, 20); // 10 g per RM
        await priced('Test tempe', 20, 10); // 20 g per RM
        await priced('Test chicken', 25, 15); // 16.7 g per RM
        await priced('Test bun', 2, 1); // not a protein source
        // Enough foods to scroll the list.
        for (var i = 0; i < filler; i++) {
          await priced('Filler food $i', 10, 10);
        }
        await db.logFood(
          food: tofu,
          day: isoDay(DateTime.now()),
          slot: MealSlot.lunch,
          grams: 150,
        );
      });
      held?.start();
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            databaseProvider.overrideWithValue(db),
            httpClientProvider.overrideWithValue(FakePriceServer().client),
            // On a phone the price book is already loaded by Today, so it
            // doesn't change while the picker opens.
            if (held != null)
              priceBookProvider.overrideWith(
                (ref) async => PriceBook.empty(DateTime.now()),
              ),
          ],
          child: MaterialApp(
            theme: buildAppTheme(accent: TabAccent.logFood),
            home: const LogFoodScreen(slot: MealSlot.lunch, pushed: true),
          ),
        ),
      );
      if (waitForList) await waitFor(tester, find.byType(FoodRow));
    }

    Future<void> close(WidgetTester tester) async {
      await tester.pumpWidget(const SizedBox());
      await tester.runAsync(db.close);
    }

    testWidgets('the search bar slides away while the list scrolls down', (
      tester,
    ) async {
      await open(tester, filler: 30);
      final search = find.byType(FoodSearchField);
      final chips = find.widgetWithText(ChoiceChip, 'All');
      double searchHeight() => tester.getSize(find.byType(SlideUpHide)).height;
      final shownHeight = searchHeight();
      final chipsTop = tester.getTopLeft(chips).dy;
      expect(shownHeight, greaterThan(0));

      final list = find.descendant(
        of: find.byType(FoodPicker),
        matching: find.byWidgetPredicate(
          (w) => w is Scrollable && w.axisDirection == AxisDirection.down,
        ),
      );
      await tester.drag(list, const Offset(0, -300));
      await tester.pumpAndSettle();
      // Gone, the filters moved up into its place, and "Add To:" stays.
      expect(searchHeight(), 0);
      expect(tester.getTopLeft(chips).dy, lessThan(chipsTop));
      expect(find.text('Add To:'), findsOneWidget);
      expect(search, findsOneWidget, reason: 'kept, with what was typed');
      final field = tester.widget<EditableText>(
        find.descendant(of: search, matching: find.byType(EditableText)),
      );
      expect(field.focusNode.canRequestFocus, isFalse, reason: 'no Tab in');

      // Back as soon as the list scrolls up a little.
      await tester.drag(list, const Offset(0, 40));
      await tester.pumpAndSettle();
      expect(searchHeight(), shownHeight);
      expect(tester.getTopLeft(chips).dy, chipsTop);
      expect(field.focusNode.canRequestFocus, isTrue);

      // Hidden, then a filter leaves too few foods to scroll: it comes back,
      // so it can't get stuck out of reach.
      await tester.drag(list, const Offset(0, -300));
      await tester.pumpAndSettle();
      expect(searchHeight(), 0);
      await tester.tap(find.widgetWithText(ChoiceChip, 'Recent'));
      await waitFor(tester, find.text('Test tofu'));
      await tester.pumpAndSettle();
      expect(searchHeight(), shownHeight);
      await close(tester);
    });

    testWidgets('Best Value lists protein for the money, best first', (
      tester,
    ) async {
      await open(tester);
      for (final chip in ['All', 'My Foods', 'Recent', 'Saved Meals']) {
        expect(find.widgetWithText(ChoiceChip, chip), findsOneWidget);
      }
      final best = find.widgetWithText(ChoiceChip, 'Best Value');
      await tester.ensureVisible(best);
      await tester.pumpAndSettle();
      await tester.tap(best);
      await tester.enterText(find.byType(TextField), 'test');
      // Only the Best Value list shows g per RM.
      await waitFor(tester, find.textContaining(RegExp(r'g\sper\sRM')));

      // The bun is cheap but mostly carbs: not on the list.
      expect(find.text('Test bun'), findsNothing);
      expect(
        tester.getTopLeft(find.text('Test tofu')).dy,
        lessThan(tester.getTopLeft(find.text('Test fish')).dy),
      );
      expect(
        find.textContaining(RegExp(r'300\.0\sg\sper\sRM')),
        findsOneWidget,
      );
      // Tofu is the best value of all; the pill is announced in words.
      expect(
        find.descendant(
          of: find.ancestor(
            of: find.text('Test tofu'),
            matching: find.byType(FoodRow),
          ),
          matching: find.text('Good Value'),
        ),
        findsOneWidget,
      );
      final semantics = tester.ensureSemantics();
      await tester.pump();
      expect(
        find.bySemanticsLabel(RegExp('Good value for protein')),
        findsWidgets,
      );
      semantics.dispose();
      await close(tester);
    });

    testWidgets('Best Value picked before prices load still lists by value', (
      tester,
    ) async {
      final held = _HeldPrices();
      await open(tester, waitForList: false, held: held);
      // Picked while the picker is still reading prices.
      final best = find.widgetWithText(ChoiceChip, 'Best Value');
      await tester.ensureVisible(best);
      await tester.pump();
      await tester.tap(best);
      await tester.pump();
      held.release();
      await waitFor(tester, find.textContaining(RegExp(r'300\.0\sg\sper\sRM')));
      expect(find.text('Test tofu'), findsOneWidget);
      await close(tester);
    });

    testWidgets('a list that fails to load says so and can try again', (
      tester,
    ) async {
      final held = _HeldPrices(failing: true);
      await open(tester, waitForList: false, held: held);
      await waitFor(tester, find.text('Couldn\'t load your foods.'));
      expect(find.byType(CircularProgressIndicator), findsNothing);
      held.heal();
      await tester.tap(find.text('Try Again'));
      await waitFor(tester, find.byType(FoodRow));
      await close(tester);
    });

    testWidgets('quick-add logs the last amount, with Undo', (tester) async {
      await open(tester);
      await tester.enterText(find.byType(TextField), 'test');
      await waitFor(tester, find.text('Test tofu'));

      Future<int> entries() async => (await tester.runAsync(
        () => db.watchEntriesForDay(isoDay(DateTime.now())).first,
      ))!.length;

      final buzzes = recordHaptics(tester);
      await tester.tap(find.byTooltip('Add Test tofu'));
      await waitFor(tester, find.text('Added 150 g Test tofu to lunch'));
      expect(await entries(), 2);
      expect(buzzes, ['HapticFeedbackType.lightImpact']);

      await tester.pump(const Duration(seconds: 1)); // let the bar slide in
      await tester.tap(find.text('Undo'));
      await waitFor(tester, find.text('Removed 150 g Test tofu'));
      expect(await entries(), 1);
      expect(buzzes, hasLength(1), reason: 'Undo doesn\'t buzz');

      // Never logged: the button asks how much, like tapping the row.
      await tester.tap(find.byTooltip('Add Test fish'));
      await waitFor(tester, find.byType(BottomSheet));
      expect(await entries(), 1);
      await close(tester);
    });
  });
}

/// Holds back reads of the user's prices until [release], so a test can act
/// while the price book is still loading.
class _HeldPrices extends QueryInterceptor {
  /// With [failing], price reads throw instead, as a broken database
  /// would, until [heal].
  _HeldPrices({this.failing = false});

  final bool failing;
  Completer<void>? _gate;
  bool _fail = false;

  /// From now on, price reads wait (or throw).
  void start() => failing ? _fail = true : _gate = Completer<void>();
  void release() => _gate?.complete();
  void heal() => _fail = false;

  @override
  Future<List<Map<String, Object?>>> runSelect(
    QueryExecutor executor,
    String statement,
    List<Object?> args,
  ) async {
    if (_fail && statement.contains('price_overrides')) {
      throw StateError('price read failed');
    }
    final gate = _gate;
    if (gate != null && statement.contains('price_overrides')) {
      await gate.future;
    }
    return executor.runSelect(statement, args);
  }
}
