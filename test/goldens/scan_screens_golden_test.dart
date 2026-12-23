@Tags(['golden'])
library;

import 'dart:async';
import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:drift/drift.dart' show DatabaseConnection, driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pinggan_app/app/providers.dart';
import 'package:pinggan_app/data/database.dart';
import 'package:pinggan_app/data/queries.dart';
import 'package:pinggan_app/domain/label_scan.dart';
import 'package:pinggan_app/features/log_food/add_from_label_screen.dart';
import 'package:pinggan_app/features/meals/meal_scan_flow.dart';
import 'package:pinggan_app/features/settings/gemini_key_screen.dart';
import 'package:pinggan_app/theme/app_theme.dart';

import '../support/fake_label_scan.dart';
import '../support/fake_meal_scan.dart';
import '../support/fake_prices.dart';
import '../support/golden_fonts.dart';

final _oatBar = LabelScan.fromJson({
  'isNutritionLabel': true,
  'productName': 'Oat Bar',
  'brand': 'Kedai Oats',
  'servingDescription': '1 bar',
  'servingSize': 30,
  'per100': {
    'energy': 400,
    'energyUnit': 'kcal',
    'carbohydrate': 50,
    'fat': 13,
    'sugar': 18,
  },
  'unreadable': ['protein'],
});

/// The scan screens (item 18, PR 6 scan-redesign), Linux only like the
/// main screens. Refresh with `flutter test --update-goldens test/goldens`.
void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  setUpAll(loadAppFonts);

  late AppDatabase db;

  Future<void> pump(
    WidgetTester tester,
    Widget home,
    List<Override> overrides, {
    Brightness brightness = Brightness.light,
  }) async {
    tester.view.physicalSize = const Size(1080, 2340);
    tester.view.devicePixelRatio = 2.75;
    addTearDown(tester.view.reset);
    db = AppDatabase(
      DatabaseConnection(
        NativeDatabase.memory(),
        closeStreamsSynchronously: true,
      ),
    );
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          databaseProvider.overrideWithValue(db),
          httpClientProvider.overrideWithValue(offlineClient()),
          ...overrides,
        ],
        child: MaterialApp(
          debugShowCheckedModeBanner: false,
          theme: buildAppTheme(
            accent: TabAccent.logFood,
            brightness: brightness,
          ),
          home: home,
        ),
      ),
    );
  }

  Future<void> settle(WidgetTester tester, [int frames = 20]) async {
    for (var i = 0; i < frames; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 20)),
      );
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  Future<void> shot(WidgetTester tester, String name) async {
    await settle(tester);
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('screens/$name.png'),
    );
  }

  Future<void> close(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.runAsync(db.close);
  }

  testWidgets('add from label', skip: !Platform.isLinux, (tester) async {
    // Reduced motion, so the placeholders hold still for the picture.
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
    final gate = Completer<void>();
    await pump(tester, const AddFromLabelScreen(), [
      labelScannerProvider.overrideWithValue(
        FakeLabelScanner(result: _oatBar, gate: gate),
      ),
      labelPhotoPickerProvider.overrideWithValue(FakeLabelPhotoPicker()),
    ]);
    await shot(tester, 'add_from_label');

    await tester.tap(find.text('Take Photo'));
    await tester.pump();
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('screens/add_from_label_scanning.png'),
    );

    gate.complete();
    await settle(tester);
    // Down to the numbers: From Photo on what it read, Not Read on Protein.
    await tester.drag(find.byType(ListView), const Offset(0, -420));
    await shot(tester, 'add_from_label_filled');
    expect(tester.takeException(), isNull);
    await close(tester);
  });

  testWidgets('check your meal', skip: !Platform.isLinux, (tester) async {
    final photo = (await tester.runAsync(_platePhoto))!;
    // No weight for the sambal: its mark shows.
    final scan = nasiLemakScan(sambalGrams: 0);
    final review = MealScanReviewScreen(
      scan: scan,
      photo: photo,
      day: isoDay(DateTime(2026, 12, 12)),
      slot: MealSlot.lunch,
      dishes: const [],
    );
    await pump(tester, review, [
      mealPhotoStoreProvider.overrideWithValue(MemoryMealPhotoStore()),
    ]);
    await tester.runAsync(
      () => precacheImage(MemoryImage(photo), _ctx(tester)),
    );
    await shot(tester, 'meal_review');
    // The plate: No Weight on the sambal, kcal in teal.
    await tester.drag(find.byType(ListView), const Offset(0, -760));
    await shot(tester, 'meal_review_plate');
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    await tester.drag(find.byType(ListView), const Offset(0, -1200));
    await shot(tester, 'meal_review_large_text');
    expect(tester.takeException(), isNull);
    tester.platformDispatcher.clearTextScaleFactorTestValue();
    await close(tester);
  });

  testWidgets('your own Gemini key', skip: !Platform.isLinux, (tester) async {
    await pump(tester, const GeminiKeyScreen(), const []);
    await shot(tester, 'gemini_key');
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    await shot(tester, 'gemini_key_large_text');
    expect(tester.takeException(), isNull);
    tester.platformDispatcher.clearTextScaleFactorTestValue();
    await close(tester);

    await pump(
      tester,
      const GeminiKeyScreen(),
      const [],
      brightness: Brightness.dark,
    );
    await shot(tester, 'gemini_key_dark');
    await close(tester);

    // The shared scans have run out.
    await pump(tester, const AddFromLabelScreen(), [
      labelScannerProvider.overrideWithValue(FakeLabelScanner()),
      scansLeftProvider.overrideWith((ref) => 0),
    ]);
    await shot(tester, 'add_from_label_used_up');
    await close(tester);

    FlutterSecureStorage.setMockInitialValues({
      'gemini_api_key': 'AQ.fakeWXYZ',
    });
    addTearDown(() => FlutterSecureStorage.setMockInitialValues({}));
    await pump(tester, const GeminiKeyScreen(), const []);
    await shot(tester, 'gemini_key_added');
    await close(tester);
  });

  // Item 18, PR 9: the same screens in the dark theme.
  testWidgets('scan screens in dark', skip: !Platform.isLinux, (tester) async {
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
    await pump(tester, const AddFromLabelScreen(), [
      labelScannerProvider.overrideWithValue(FakeLabelScanner(result: _oatBar)),
      labelPhotoPickerProvider.overrideWithValue(FakeLabelPhotoPicker()),
    ], brightness: Brightness.dark);
    await settle(tester);
    await tester.tap(find.text('Take Photo'));
    await settle(tester);
    // The filled form: chips, From Photo tags and the Save button.
    await tester.drag(find.byType(ListView), const Offset(0, -420));
    await shot(tester, 'add_from_label_filled_dark');
    await close(tester);

    final photo = (await tester.runAsync(_platePhoto))!;
    final scan = nasiLemakScan(sambalGrams: 0);
    await pump(
      tester,
      MealScanReviewScreen(
        scan: scan,
        photo: photo,
        day: isoDay(DateTime(2026, 12, 12)),
        slot: MealSlot.lunch,
        dishes: const [],
      ),
      [mealPhotoStoreProvider.overrideWithValue(MemoryMealPhotoStore())],
      brightness: Brightness.dark,
    );
    await tester.runAsync(
      () => precacheImage(MemoryImage(photo), _ctx(tester)),
    );
    await shot(tester, 'meal_review_dark');
    await close(tester);
  });
}

BuildContext _ctx(WidgetTester tester) =>
    tester.element(find.byType(MealScanReviewScreen));

/// A drawn "photo" of a plate from above: no image file in the repo.
Future<Uint8List> _platePhoto() async {
  const w = 640.0, h = 360.0;
  final recorder = ui.PictureRecorder();
  final c = Canvas(recorder);
  c.drawRect(
    const Rect.fromLTWH(0, 0, w, h),
    Paint()..color = const Color(0xFF8D6E52),
  );
  c.drawCircle(
    const Offset(w / 2, h / 2),
    150,
    Paint()..color = const Color(0xFFF7F4EE),
  );
  c.drawCircle(
    const Offset(w / 2 - 40, h / 2),
    70,
    Paint()..color = const Color(0xFFFFFBF0),
  );
  c.drawOval(
    Rect.fromCenter(
      center: const Offset(w / 2 + 70, h / 2 - 20),
      width: 90,
      height: 60,
    ),
    Paint()..color = const Color(0xFFB5651D),
  );
  c.drawCircle(
    const Offset(w / 2 + 50, h / 2 + 70),
    28,
    Paint()..color = const Color(0xFFC0392B),
  );
  final image = await recorder.endRecording().toImage(w.toInt(), h.toInt());
  final png = await image.toByteData(format: ui.ImageByteFormat.png);
  return png!.buffer.asUint8List();
}
