import 'package:drift/drift.dart' show DatabaseConnection, driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pinggan_app/app/providers.dart';
import 'package:pinggan_app/data/database.dart';
import 'package:pinggan_app/data/label_scanner.dart';
import 'package:pinggan_app/domain/label_scan.dart';
import 'package:pinggan_app/features/common/widgets.dart';
import 'package:pinggan_app/features/log_food/add_from_label_screen.dart';
import 'package:pinggan_app/theme/app_theme.dart';

import 'support/fake_label_scan.dart';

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

    await tester.tap(find.text('Scan'));
    await tester.pumpAndSettle();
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
    expect(find.text('From photo'), findsWidgets);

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
    final proteinMark = find.descendant(
      of: protein,
      matching: find.text('From photo'),
    );
    expect(proteinMark, findsOneWidget);
    await tester.enterText(protein, '21');
    await tester.pump();
    expect(proteinMark, findsNothing);

    final summary = find.text('Saved per 100 g');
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
    await tester.tap(find.text('Scan'));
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
    await tester.tap(find.text('Scan'));
    await tester.pumpAndSettle();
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
    await tester.tap(find.text('Scan'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Take Photo'));
    await tester.pumpAndSettle();
    expect(scanner.scans, 0);
    await close(tester);
  });
}
