import 'dart:async';

import 'package:drift/drift.dart' show DatabaseConnection, driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pinggan_app/app/providers.dart';
import 'package:pinggan_app/data/database.dart';
import 'package:pinggan_app/data/label_scanner.dart';
import 'package:pinggan_app/data/queries.dart';
import 'package:pinggan_app/data/scan_quota.dart';
import 'package:pinggan_app/data/settings_queries.dart';
import 'package:pinggan_app/domain/label_scan.dart';
import 'package:pinggan_app/features/common/skeleton.dart';
import 'package:pinggan_app/features/common/widgets.dart';
import 'package:pinggan_app/features/log_food/add_from_label_screen.dart';
import 'package:pinggan_app/theme/app_theme.dart';

import 'support/fake_label_scan.dart';
import 'support/haptics.dart';

final _oatBar = LabelScan.fromJson({
  'isNutritionLabel': true,
  'productName': 'Oat Bar',
  'servingDescription': '1 bar',
  'servingSize': 30,
  'netContents': 180,
  'unit': 'g',
  'per100': {
    'energy': 400,
    'energyUnit': 'kcal',
    'protein': 20,
    'carbohydrate': 50,
    'fat': 13,
  },
  'unreadable': ['fibre'],
});

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  late AppDatabase db;
  Food? saved;

  Future<void> open(
    WidgetTester tester, {
    required FakeLabelScanner scanner,
    FakeLabelPhotoPicker? picker,
    Future<void> Function(AppDatabase db)? seed,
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
    saved = null;
    if (seed != null) await tester.runAsync(() => seed(db));
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          databaseProvider.overrideWithValue(db),
          labelScannerProvider.overrideWithValue(scanner),
          labelPhotoPickerProvider.overrideWithValue(
            picker ?? FakeLabelPhotoPicker(),
          ),
        ],
        child: MaterialApp(
          theme: buildAppTheme(accent: TabAccent.logFood),
          home: Builder(
            builder: (context) => Scaffold(
              body: TextButton(
                onPressed: () async => saved = await Navigator.of(context)
                    .push<Food>(
                      MaterialPageRoute(
                        builder: (_) => const AddFromLabelScreen(),
                      ),
                    ),
                child: const Text('open'),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
  }

  Future<void> close(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox());
    await tester.runAsync(db.close);
  }

  testWidgets('scan fills in the form, asks before replacing, then saves', (
    tester,
  ) async {
    final scanner = FakeLabelScanner(result: _oatBar);
    final picker = FakeLabelPhotoPicker();
    await open(tester, scanner: scanner, picker: picker);

    await tester.enterText(find.widgetWithText(TextFormField, 'Name'), 'Old');
    await tester.pump();

    expect(find.textContaining('sent to Google Gemini'), findsOneWidget);
    await tester.tap(find.text('Choose From Gallery'));
    await tester.pumpAndSettle();

    // Something was typed, so it asks first.
    expect(find.text('Replace What You Typed?'), findsOneWidget);
    await tester.tap(find.text('Replace'));
    await tester.pumpAndSettle();

    expect(picker.lastCamera, isFalse);
    expect(scanner.scans, 1);
    expect(find.text('Filled In From the Photo'), findsOneWidget);
    expect(find.text('Couldn\'t read: fibre.'), findsOneWidget);
    expect(find.text('Oat Bar'), findsOneWidget);
    expect(find.text('Old'), findsNothing);
    // The per 100 g column was used.
    expect(find.byType(KitchenScaleIcon), findsOneWidget);
    expect(find.text('From Photo'), findsWidgets);

    // The list builds lazily: the scan's note card pushes the lower boxes
    // off screen, so scroll to them.
    Future<void> scrollTo(Finder f) => tester.dragUntilVisible(
      f,
      find.byType(ListView),
      const Offset(0, -200),
    );

    // Changing a box takes its mark away.
    final protein = find.widgetWithText(TextFormField, 'Protein');
    await scrollTo(protein);
    // Three boxes to a row: the mark is just its icon there.
    final proteinMark = find.descendant(
      of: protein,
      matching: find.byIcon(Icons.photo_camera_outlined),
    );
    expect(proteinMark, findsOneWidget);
    await tester.enterText(protein, '21');
    await tester.pump();
    expect(proteinMark, findsNothing);

    final summary = find.text('Saved Per 100 g');
    await scrollTo(summary);
    expect(find.text('400 kcal'), findsOneWidget);

    await tester.tap(find.text('Save to My Foods'));
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 200)),
    );
    await tester.pumpAndSettle();
    expect(saved?.name, 'Oat Bar');
    expect(saved?.kcal100g, closeTo(400, 1e-9));
    expect(saved?.protein100g, closeTo(21, 1e-9));

    // The serving is kept even though the per 100 g column was used.
    final servings = await tester.runAsync(
      () => db.select(db.foodServings).get(),
    );
    expect(servings?.single.name, '1 bar');
    expect(servings?.single.grams, 30);

    await close(tester);
  });

  testWidgets('an empty form is filled in without asking', (tester) async {
    await open(tester, scanner: FakeLabelScanner(result: _oatBar));
    await tester.tap(find.text('Take Photo'));
    await tester.pumpAndSettle();
    expect(find.text('Replace What You Typed?'), findsNothing);
    expect(find.text('Oat Bar'), findsOneWidget);
    await close(tester);
  });

  testWidgets('scanning again empties boxes only the old scan filled', (
    tester,
  ) async {
    final scanner = FakeLabelScanner(
      result: LabelScan.fromJson({
        'productName': 'Oat Bar',
        'servingSize': 30,
        'per100': {
          'energy': 400,
          'protein': 20,
          'carbohydrate': 50,
          'fat': 13,
          'sugar': 12,
        },
      }),
    );
    await open(tester, scanner: scanner);

    String box(String label) => tester
        .widget<TextFormField>(find.widgetWithText(TextFormField, label))
        .controller!
        .text;
    Future<void> scroll(Finder f, {bool up = false}) => tester.dragUntilVisible(
      f,
      find.byType(ListView),
      Offset(0, up ? 200 : -200),
    );
    Finder field(String label) => find.widgetWithText(TextFormField, label);

    await tester.tap(find.text('Take Photo'));
    await tester.pumpAndSettle();
    await scroll(field('Sugar'));
    expect(box('Sugar'), '12');
    // Typed by the user, so a new scan keeps it.
    await tester.enterText(field('Fibre'), '4');
    await tester.pump();

    // A different pack, whose label has no sugar or serving size.
    scanner.result = LabelScan.fromJson({
      'productName': 'Rice Cake',
      'per100': {'energy': 380, 'protein': 8, 'carbohydrate': 80, 'fat': 3},
    });
    await tester.dragUntilVisible(
      find.text('Scan Again'),
      find.byType(ListView),
      const Offset(0, 200),
    );
    await tester.ensureVisible(find.text('Scan Again'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Scan Again'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Replace'));
    await tester.pumpAndSettle();

    expect(scanner.scans, 2);
    await scroll(field('Name'), up: true);
    expect(box('Name'), 'Rice Cake');
    // Per 100 g label, so the serving is optional.
    await scroll(field('Serving Size (Optional)'));
    expect(box('Serving Size (Optional)'), isEmpty);
    await scroll(field('Sugar'));
    expect(box('Sugar'), isEmpty);
    expect(box('Fibre'), '4');
    await close(tester);
  });

  testWidgets('a pack size alone doesn\'t ask before scanning', (tester) async {
    await open(tester, scanner: FakeLabelScanner(result: _oatBar));
    final pack = find.widgetWithText(TextFormField, 'Pack Size');
    await tester.dragUntilVisible(
      pack,
      find.byType(ListView),
      const Offset(0, -200),
    );
    await tester.enterText(pack, '180');
    await tester.pump();
    await tester.dragUntilVisible(
      find.text('Take Photo'),
      find.byType(ListView),
      const Offset(0, 200),
    );
    await tester.ensureVisible(find.text('Take Photo'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Take Photo'));
    await tester.pumpAndSettle();
    expect(find.text('Replace What You Typed?'), findsNothing);
    expect(find.text('Oat Bar'), findsOneWidget);
    await close(tester);
  });

  testWidgets('a failed scan says why and leaves the form', (tester) async {
    await open(
      tester,
      scanner: FakeLabelScanner(
        error: const LabelScanException(LabelScanFailure.offline),
      ),
    );
    await tester.tap(find.text('Take Photo'));
    await tester.pumpAndSettle();
    expect(find.textContaining('No internet'), findsOneWidget);
    expect(find.text('Filled In From the Photo'), findsNothing);
    await close(tester);
  });

  testWidgets('backing out of the camera does nothing', (tester) async {
    final scanner = FakeLabelScanner(result: _oatBar);
    await open(
      tester,
      scanner: scanner,
      picker: FakeLabelPhotoPicker(cancel: true),
    );
    await tester.tap(find.text('Take Photo'));
    await tester.pumpAndSettle();
    expect(scanner.scans, 0);
    await close(tester);
  });

  testWidgets('camera refused: says how to allow it, sends nothing', (
    tester,
  ) async {
    final scanner = FakeLabelScanner(result: _oatBar);
    await open(
      tester,
      scanner: scanner,
      picker: FakeLabelPhotoPicker(
        error: PlatformException(code: 'camera_access_denied'),
      ),
    );
    await tester.tap(find.text('Take Photo'));
    await tester.pumpAndSettle();
    expect(find.textContaining('allowed to use the camera'), findsOneWidget);
    expect(scanner.scans, 0);
    await close(tester);
  });

  /// Today's scans so far, as the quota stores them.
  Future<void> Function(AppDatabase) used(int scans) =>
      (db) => db.writeMeta(scanQuotaKey, '${isoDay(DateTime.now())}|$scans');

  testWidgets('placeholders while it reads; Cancel drops the result', (
    tester,
  ) async {
    final gate = Completer<void>();
    await open(
      tester,
      scanner: FakeLabelScanner(result: _oatBar, gate: gate),
    );
    await tester.tap(find.text('Take Photo'));
    await tester.pump();

    expect(find.text('Reading the label…'), findsOneWidget);
    expect(find.byType(SkeletonCard), findsNWidgets(3));
    expect(find.widgetWithText(TextFormField, 'Name'), findsNothing);
    // No label shows a price, so that card stays usable.
    final price = find.widgetWithText(TextFormField, 'Price Paid');
    await tester.dragUntilVisible(
      price,
      find.byType(ListView),
      const Offset(0, -200),
    );
    await tester.enterText(price, '4.50');
    await tester.pump();
    expect(find.text('4.50'), findsOneWidget);
    final save = tester.widget<FilledButton>(
      find.widgetWithText(FilledButton, 'Save to My Foods'),
    );
    expect(save.onPressed, isNull);

    await tester.drag(find.byType(ListView), const Offset(0, 2000));
    await tester.pump();
    await tester.tap(find.text('Cancel'));
    gate.complete();
    await tester.pumpAndSettle();
    expect(find.byType(SkeletonCard), findsNothing);
    expect(find.text('Oat Bar'), findsNothing);
    expect(find.text('Filled In From the Photo'), findsNothing);
    await close(tester);
  });

  testWidgets('placeholders stand still with reduced motion', (tester) async {
    final gate = Completer<void>();
    await open(
      tester,
      scanner: FakeLabelScanner(result: _oatBar, gate: gate),
    );
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
    await tester.tap(find.text('Take Photo'));
    await tester.pump();
    expect(find.byType(SkeletonCard), findsNWidgets(3));
    // The bars hold still: same opacity half a pulse apart.
    double opacity() => tester
        .widget<FadeTransition>(
          find
              .descendant(
                of: find.byType(SkeletonCard).first,
                matching: find.byType(FadeTransition),
              )
              .first,
        )
        .opacity
        .value;
    final before = opacity();
    await tester.pump(const Duration(milliseconds: 375));
    expect(opacity(), before);
    expect(before, 1);
    gate.complete();
    await tester.pumpAndSettle();
    expect(find.text('Oat Bar'), findsOneWidget);
    await close(tester);
  });

  testWidgets('needed boxes the scan missed are marked Not Read', (
    tester,
  ) async {
    final noProtein = LabelScan.fromJson({
      'isNutritionLabel': true,
      'productName': 'Mystery Bar',
      'per100': {
        'energy': 400,
        'energyUnit': 'kcal',
        'carbohydrate': 50,
        'fat': 13,
      },
    });
    await open(tester, scanner: FakeLabelScanner(result: noProtein));
    await tester.tap(find.text('Take Photo'));
    await tester.pumpAndSettle();

    final protein = find.widgetWithText(TextFormField, 'Protein');
    await tester.dragUntilVisible(
      protein,
      find.byType(ListView),
      const Offset(0, -200),
    );
    final mark = find.descendant(
      of: protein,
      matching: find.byIcon(Icons.help_outline),
    );
    expect(mark, findsOneWidget);
    final carbs = find.widgetWithText(TextFormField, 'Carbs');
    expect(
      find.descendant(
        of: carbs,
        matching: find.byIcon(Icons.photo_camera_outlined),
      ),
      findsOneWidget,
    );
    // Wide boxes say it in words.
    expect(
      find.descendant(
        of: find.widgetWithText(TextFormField, 'Energy'),
        matching: find.text('From Photo'),
      ),
      findsOneWidget,
    );
    expect(
      find.bySemanticsLabel(
        'Not read from the photo. Type it in from the pack.',
      ),
      findsOneWidget,
    );

    await tester.enterText(protein, '9');
    await tester.pump();
    expect(mark, findsNothing);
    await close(tester);
  });

  testWidgets('Scan Again asks before replacing what was filled in', (
    tester,
  ) async {
    final scanner = FakeLabelScanner(result: _oatBar);
    await open(tester, scanner: scanner);
    await tester.tap(find.text('Take Photo'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Scan Again'));
    await tester.pumpAndSettle();
    expect(find.text('Replace What You Typed?'), findsOneWidget);
    await tester.tap(find.text('Replace'));
    await tester.pumpAndSettle();
    expect(scanner.scans, 2);
    await close(tester);
  });

  testWidgets('scans left show only when few are left', (tester) async {
    await open(tester, scanner: FakeLabelScanner(result: _oatBar));
    expect(find.textContaining('left today'), findsNothing);
    await close(tester);

    await open(
      tester,
      scanner: FakeLabelScanner(result: _oatBar),
      seed: used(scansPerDay - 3),
    );
    expect(find.text('3 scans left today.'), findsOneWidget);
    await close(tester);
  });

  testWidgets('used up: the buttons are off and say when they come back', (
    tester,
  ) async {
    final scanner = FakeLabelScanner(result: _oatBar);
    await open(tester, scanner: scanner, seed: used(scansPerDay));
    expect(
      find.text('Today\'s scans are used up. They reset at midnight.'),
      findsOneWidget,
    );
    await tester.tap(find.text('Take Photo'));
    await tester.pumpAndSettle();
    expect(scanner.scans, 0);
    // Typing it in still works.
    expect(find.widgetWithText(TextFormField, 'Name'), findsOneWidget);
    await close(tester);
  });

  testWidgets('a finished scan buzzes once, unless haptics are off', (
    tester,
  ) async {
    var calls = recordHaptics(tester);
    await open(tester, scanner: FakeLabelScanner(result: _oatBar));
    await tester.tap(find.text('Take Photo'));
    await tester.pumpAndSettle();
    expect(calls, ['HapticFeedbackType.lightImpact']);
    await close(tester);

    calls = recordHaptics(tester);
    await open(
      tester,
      scanner: FakeLabelScanner(result: _oatBar),
      seed: (db) => db.saveHapticsOn(false),
    );
    await tester.tap(find.text('Take Photo'));
    await tester.pumpAndSettle();
    expect(calls, isEmpty);
    await close(tester);
  });
}
