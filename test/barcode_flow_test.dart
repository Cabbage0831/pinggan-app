import 'package:drift/drift.dart' show DatabaseConnection, driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pinggan_app/app/barcode_camera.dart';
import 'package:pinggan_app/app/providers.dart';
import 'package:pinggan_app/data/barcode_queries.dart';
import 'package:pinggan_app/data/database.dart';
import 'package:pinggan_app/data/food_queries.dart';
import 'package:pinggan_app/data/label_photo_picker.dart';
import 'package:pinggan_app/data/queries.dart';
import 'package:pinggan_app/domain/nutrition.dart';
import 'package:pinggan_app/features/log_food/log_food_screen.dart';
import 'package:pinggan_app/features/log_food/scan_barcode_screen.dart';
import 'package:pinggan_app/theme/app_theme.dart';

import 'support/fake_barcode_camera.dart';
import 'support/fake_prices.dart';

/// Barcode scanning on Log Food (FR-LOG-13), with a fake camera.
void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  const bar = '4006381333931', other = '0036000291452';
  const values = Per100g(kcal: 400, proteinG: 20, carbG: 50, fatG: 13);
  late AppDatabase db;
  late FakeBarcodeCamera camera;

  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 8; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 20)),
      );
      await tester.pump(const Duration(milliseconds: 150));
    }
  }

  Future<void> open(
    WidgetTester tester, {
    Future<void> Function()? seed,
    BarcodeCameraProblem? problem,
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
    if (seed != null) await tester.runAsync(seed);
    camera = FakeBarcodeCamera(problem: problem);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          databaseProvider.overrideWithValue(db),
          httpClientProvider.overrideWithValue(offlineClient()),
          barcodeCameraProvider.overrideWithValue(camera),
        ],
        child: MaterialApp(
          theme: buildAppTheme(accent: TabAccent.logFood),
          home: const LogFoodScreen(slot: MealSlot.snack),
        ),
      ),
    );
    await settle(tester);
    await tester.tap(find.byTooltip('Scan barcode'));
    await settle(tester);
    expect(find.text('Scan Barcode'), findsOneWidget);
  }

  Future<void> tap(WidgetTester tester, Finder f) async {
    await tester.ensureVisible(f);
    await tester.pump();
    await tester.tap(f);
    await settle(tester);
  }

  /// Types a 30 g bar's label, then scrolls down to its barcode.
  Future<void> fillLabel(WidgetTester tester, {required String name}) async {
    for (final (label, value) in [
      ('Name', name),
      ('Serving Size', '30'),
      ('Energy', '120'),
      ('Protein', '6'),
      ('Carbs', '15'),
      ('Fat', '4'),
    ]) {
      final field = find.widgetWithText(TextFormField, label);
      await tester.ensureVisible(field);
      await tester.enterText(field, value);
      await tester.pump();
    }
    await tester.scrollUntilVisible(
      find.text(bar),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await settle(tester);
  }

  Future<T> ask<T>(WidgetTester tester, Future<T> Function() query) async =>
      (await tester.runAsync(query)) as T;

  Future<void> close(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.runAsync(db.close);
  }

  testWidgets('a known barcode opens its food, ready to log', (tester) async {
    await open(
      tester,
      seed: () => db.addLabelFood(
        name: 'Oat Bar',
        values: values,
        servingName: '1 bar',
        servingGrams: 30,
        barcode: bar,
      ),
    );
    // Two products in view, or a misread: keep looking.
    camera.see([bar, other]);
    camera.see(['4006381333932']);
    await settle(tester);
    expect(find.text('Scan Barcode'), findsOneWidget);

    // Later frames of the same pack don't close anything else.
    camera.see([bar]);
    camera.see([bar]);
    await settle(tester);
    expect(find.text('Wrong Food?'), findsOneWidget);
    await tap(tester, find.textContaining('Add 30 g'));

    final logged = await ask(
      tester,
      () => db.watchEntriesForDay(isoDay(DateTime.now())).first,
    );
    expect(logged.single.name, 'Oat Bar');
    expect(logged.single.grams, 30);
    expect(logged.single.slot, MealSlot.snack);
    await close(tester);
  });

  testWidgets('a new barcode is set up from the label', (tester) async {
    await open(tester);
    camera.see([bar]);
    await settle(tester);
    expect(find.text('New Barcode'), findsOneWidget);
    await tap(tester, find.widgetWithText(FilledButton, 'Add From Label'));

    await fillLabel(tester, name: 'Oat Bar');
    await tap(tester, find.text('Save to My Foods'));

    // Straight on to logging it; the next scan finds it.
    expect(find.textContaining('Add 30 g'), findsOneWidget);
    expect((await ask(tester, () => db.foodByBarcode(bar)))?.name, 'Oat Bar');
    await close(tester);
  });

  testWidgets('a new barcode is given to a food saved before', (tester) async {
    await open(
      tester,
      seed: () => db.addLabelFood(name: 'Oat Bar', values: values),
    );
    camera.see([bar]);
    await settle(tester);
    await tap(tester, find.text('Choose a Saved Food'));
    expect(find.text('Choose a Food'), findsOneWidget);
    await tap(tester, find.text('Oat Bar').last);
    expect(find.text('Amount'), findsOneWidget);
    expect((await ask(tester, () => db.foodByBarcode(bar)))?.name, 'Oat Bar');
    await close(tester);
  });

  testWidgets('Wrong Food? gives the barcode to another food', (tester) async {
    await open(
      tester,
      seed: () async {
        await db.addLabelFood(name: 'Oat Bar', values: values, barcode: bar);
        await db.addLabelFood(name: 'Nut Bar', values: values);
      },
    );
    camera.see([bar]);
    await settle(tester);
    await tap(tester, find.text('Wrong Food?'));
    expect(find.textContaining('opens Oat Bar now'), findsOneWidget);
    // Backing out changes nothing.
    expect((await ask(tester, () => db.foodByBarcode(bar)))?.name, 'Oat Bar');
    await tap(tester, find.text('Choose a Saved Food'));
    await tap(tester, find.text('Nut Bar').last);
    expect((await ask(tester, () => db.foodByBarcode(bar)))?.name, 'Nut Bar');
    await close(tester);
  });

  testWidgets('Add From Label says when a barcode is another food\'s, and it '
      'can be removed', (tester) async {
    await open(
      tester,
      seed: () =>
          db.addLabelFood(name: 'Oat Bar', values: values, barcode: bar),
    );
    await tester.pageBack();
    await settle(tester);
    await tap(tester, find.text('From Label'));
    await tester.scrollUntilVisible(
      find.text('Barcode (Optional)'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tap(tester, find.widgetWithText(OutlinedButton, 'Scan Barcode'));
    camera.see([bar]);
    await settle(tester);
    expect(find.textContaining('It opens Oat Bar now'), findsOneWidget);
    await tap(tester, find.text('Remove'));
    expect(find.text(bar), findsNothing);
    await close(tester);
  });

  testWidgets('camera not allowed: says why, and how to allow it', (
    tester,
  ) async {
    await open(tester, problem: BarcodeCameraProblem.notAllowed);
    expect(find.text('Camera Not Allowed'), findsOneWidget);
    await tap(tester, find.text('Open Phone Settings'));
    expect(camera.settingsOpened, 1);
    await tap(tester, find.text('Try Again'));
    expect(camera.retries, 1);
    expect(find.text('Camera Not Allowed'), findsNothing);
    await tap(tester, find.byTooltip('Turn light on'));
    expect(find.byTooltip('Turn light off'), findsOneWidget);
    await close(tester);
  });

  // Flutter's Navigator ignores touches until the next frame after a page
  // opens or closes, and then the new page or sheet covers the old one. So
  // no guard is needed as long as these pass. (A slower second tap lands
  // beside the amount sheet and closes it, as anywhere on Log Food.)
  for (final gap in [null, 0, 16, 100]) {
    Future<void> doubleTap(WidgetTester tester, Offset at) async {
      await tester.tapAt(at);
      if (gap != null) await tester.pump(Duration(milliseconds: gap));
      await tester.tapAt(at);
      await settle(tester);
    }

    final when = gap == null ? 'in one frame' : '$gap ms apart';

    testWidgets('two taps on Scan barcode $when open one scanner', (
      tester,
    ) async {
      await open(tester);
      await tester.pageBack();
      await settle(tester);
      final button = find.byTooltip('Scan barcode');
      await doubleTap(tester, tester.getCenter(button));
      expect(
        find.byType(ScanBarcodeScreen, skipOffstage: false),
        findsOneWidget,
      );
      await tester.pageBack();
      await settle(tester);
      expect(button, findsOneWidget);
      await close(tester);
    });

    testWidgets('two taps on a food $when close only the food list', (
      tester,
    ) async {
      await open(
        tester,
        seed: () => db.addLabelFood(name: 'Oat Bar', values: values),
      );
      camera.see([bar]);
      await settle(tester);
      await tap(tester, find.text('Choose a Saved Food'));
      await doubleTap(tester, tester.getCenter(find.text('Oat Bar').last));
      expect(find.text('Choose a Food'), findsNothing);
      expect(find.byType(LogFoodScreen), findsOneWidget);
      expect((await ask(tester, () => db.foodByBarcode(bar)))?.name, 'Oat Bar');
      await close(tester);
    });
  }

  testWidgets('saving a label with another food\'s barcode moves it', (
    tester,
  ) async {
    await open(
      tester,
      seed: () =>
          db.addLabelFood(name: 'Oat Bar', values: values, barcode: bar),
    );
    camera.see([bar]);
    await settle(tester);
    await tap(tester, find.text('Wrong Food?'));
    await tap(tester, find.widgetWithText(FilledButton, 'Add From Label'));
    await fillLabel(tester, name: 'Nut Bar');
    expect(find.textContaining('It opens Oat Bar now'), findsOneWidget);
    await tap(tester, find.text('Save to My Foods'));
    expect((await ask(tester, () => db.foodByBarcode(bar)))?.name, 'Nut Bar');
    await close(tester);
  });

  testWidgets('camera broken: offers Try Again, not the settings', (
    tester,
  ) async {
    await open(tester, problem: BarcodeCameraProblem.unavailable);
    expect(find.text('Camera Not Available'), findsOneWidget);
    expect(find.text('Open Phone Settings'), findsNothing);
    await tap(tester, find.text('Try Again'));
    expect(find.text('Camera Not Available'), findsNothing);
    await close(tester);
  });

  test('a label photo refused the camera says how to allow it', () {
    expect(
      photoPickProblem(
        PlatformException(code: 'camera_access_denied'),
        camera: true,
      ),
      contains('phone\'s settings'),
    );
    expect(
      photoPickProblem(Exception('x'), camera: false),
      'Couldn\'t open the gallery.',
    );
  });
}
