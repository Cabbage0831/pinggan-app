import 'package:clock/clock.dart';
import 'package:drift/drift.dart'
    show DatabaseConnection, Value, driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pinggan_app/app/app.dart';
import 'package:pinggan_app/app/providers.dart';
import 'package:pinggan_app/data/database.dart';
import 'package:pinggan_app/data/getting_started_queries.dart';
import 'package:pinggan_app/data/meal_scan_queries.dart';
import 'package:pinggan_app/data/progress_queries.dart';
import 'package:pinggan_app/domain/nutrition.dart';
import 'package:pinggan_app/features/shell/home_shell.dart';
import 'package:pinggan_app/features/today/getting_started_card.dart';

import 'support/fake_meal_scan.dart';
import 'support/fake_prices.dart';
import 'support/seed_profile.dart';

/// The Getting Started card on Today: shortcuts, ticks, hiding it.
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

  final card = find.byType(GettingStartedCard);

  Future<void> settle(WidgetTester tester, [int frames = 15]) async {
    for (var i = 0; i < frames; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 20)),
      );
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  /// Opens the app on 12 Dec for someone who set up that day.
  Future<void> run(
    WidgetTester tester,
    Future<void> Function() body, {
    bool on = true,
    bool canSnap = true,
    bool loadFails = false,
    Future<void> Function()? seed,
  }) => withClock(Clock.fixed(DateTime(2026, 12, 12, 10)), () async {
    tester.view.physicalSize = const Size(1080, 2340);
    tester.view.devicePixelRatio = 2.75;
    addTearDown(tester.view.reset);
    await tester.runAsync(() async {
      await seedProfile(db);
      if (on) await db.saveGettingStartedOn(true);
      await seed?.call();
    });
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          databaseProvider.overrideWithValue(db),
          httpClientProvider.overrideWithValue(offlineClient()),
          mealScannerProvider.overrideWithValue(
            FakeMealScanner(isAvailable: canSnap),
          ),
          if (loadFails)
            gettingStartedDoneProvider.overrideWith(
              (ref) => Stream.error(StateError('no steps')),
            ),
        ],
        child: const PingganApp(),
      ),
    );
    final today = find.byTooltip('Previous day');
    for (var i = 0; i < 200 && today.evaluate().isEmpty; i++) {
      await settle(tester, 1);
    }
    await settle(tester);
    await body();
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.runAsync(db.close);
  });

  int tab(WidgetTester tester) =>
      tester.widget<NavigationBar>(find.byType(NavigationBar)).selectedIndex;

  Future<void> home(WidgetTester tester) async {
    await tester.tap(
      find.descendant(
        of: find.byType(NavigationBar),
        matching: find.text('Home'),
      ),
    );
    await settle(tester);
  }

  testWidgets('each step opens where it\'s done', (tester) async {
    await run(tester, () async {
      expect(find.text('0 of 4 done'), findsOneWidget);
      for (final (step, opens) in [
        ('Log Your First Food', HomeShell.logFoodTab),
        ('Finish a Workout', HomeShell.workoutTab),
        ('Weigh In Again', HomeShell.progressTab),
      ]) {
        await tester.tap(find.text(step));
        await settle(tester);
        expect(tab(tester), opens, reason: step);
        await home(tester);
      }
      await tester.tap(find.text('Snap a Meal'));
      await settle(tester);
      expect(find.byType(BottomSheet), findsOneWidget);
    });
  });

  testWidgets('a done step is ticked and no longer a button', (tester) async {
    await run(
      tester,
      seed: () => db.saveWeight(date: '2026-12-11', kg: 60.4),
      () async {
        expect(find.text('1 of 4 done'), findsOneWidget);
        expect(find.bySemanticsLabel(RegExp('Done\nWeigh In Again')), findsOne);
        await tester.tap(find.text('Weigh In Again'));
        await settle(tester);
        expect(tab(tester), 0);
      },
    );
  });

  testWidgets('no Snap a Meal step without the scanner', (tester) async {
    await run(tester, canSnap: false, () async {
      expect(find.text('0 of 3 done'), findsOneWidget);
      expect(find.text('Snap a Meal'), findsNothing);
    });
  });

  testWidgets('hide it, with Undo', (tester) async {
    await run(tester, () async {
      await tester.tap(find.byTooltip('Hide Getting Started'));
      await settle(tester);
      expect(card, findsNothing);
      await tester.tap(find.text('Undo'));
      await settle(tester);
      expect(card, findsOneWidget);
    });
  });

  Future<void> trainOn(int days) => db
      .update(db.profiles)
      .write(ProfilesCompanion(trainingDaysPerWeek: Value(days)));

  testWidgets('finished means gone, even if a new step applies later', (
    tester,
  ) async {
    await run(
      tester,
      canSnap: false,
      seed: () async {
        await trainOn(0);
        await db.logScannedMeal(
          day: '2026-12-12',
          slot: MealSlot.breakfast,
          name: 'Nasi lemak',
          plate: const Macros(kcal: 600, proteinG: 20, carbG: 70, fatG: 25),
        );
      },
      () async {
        expect(find.text('1 of 2 done'), findsOneWidget);
        await tester.runAsync(() => db.saveWeight(date: '2026-12-11', kg: 61));
        await settle(tester);
        expect(card, findsNothing);
        await tester.runAsync(() => trainOn(3));
        await settle(tester);
        expect(card, findsNothing);
      },
    );
  });

  testWidgets('finished before the app opened is turned off too', (
    tester,
  ) async {
    await run(
      tester,
      canSnap: false,
      seed: () async {
        await trainOn(0);
        await db.logScannedMeal(
          day: '2026-12-12',
          slot: MealSlot.breakfast,
          name: 'Nasi lemak',
          plate: const Macros(kcal: 600, proteinG: 20, carbG: 70, fatG: 25),
        );
        await db.saveWeight(date: '2026-12-11', kg: 61);
      },
      () async {
        await tester.runAsync(() => trainOn(3));
        await settle(tester);
        expect(card, findsNothing);
      },
    );
  });

  testWidgets('only on today, not on earlier days', (tester) async {
    await run(tester, () async {
      await tester.tap(find.byTooltip('Previous day'));
      await settle(tester);
      expect(card, findsNothing);
    });
  });

  testWidgets('not shown to someone who set up before it existed', (
    tester,
  ) async {
    await run(tester, on: false, () async {
      expect(card, findsNothing);
    });
  });

  testWidgets('Today opens without it if it can\'t be loaded', (tester) async {
    await run(tester, loadFails: true, () async {
      expect(card, findsNothing);
      expect(find.text('Today\'s Receipt'), findsOneWidget);
    });
  });
}
