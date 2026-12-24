@Tags(['golden'])
library;

import 'dart:io';

import 'package:drift/drift.dart' show DatabaseConnection, driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pinggan_app/app/barcode_camera.dart';
import 'package:pinggan_app/app/providers.dart';
import 'package:pinggan_app/data/database.dart';
import 'package:pinggan_app/data/food_queries.dart';
import 'package:pinggan_app/domain/nutrition.dart';
import 'package:pinggan_app/features/log_food/log_food_screen.dart';
import 'package:pinggan_app/theme/app_theme.dart';

import '../support/fake_barcode_camera.dart';
import '../support/fake_prices.dart';
import '../support/golden_fonts.dart';

/// Barcode scanning (FR-LOG-13), Linux only like the main screens. The grey
/// stands in for the camera. Refresh with
/// `flutter test --update-goldens test/goldens`.
void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  setUpAll(loadAppFonts);
  const known = '4006381333931', unknown = '0036000291452';

  for (final (suffix, brightness, scale) in [
    ('', Brightness.light, 1.0),
    ('_dark', Brightness.dark, 1.0),
    ('_large_text', Brightness.light, 2.0),
  ]) {
    testWidgets('barcode$suffix', skip: !Platform.isLinux, (tester) async {
      tester.view.physicalSize = const Size(1080, 2340);
      tester.view.devicePixelRatio = 2.75;
      tester.platformDispatcher.textScaleFactorTestValue = scale;
      addTearDown(tester.view.reset);
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      final db = AppDatabase(
        DatabaseConnection(
          NativeDatabase.memory(),
          closeStreamsSynchronously: true,
        ),
      );
      await tester.runAsync(
        () => db.addLabelFood(
          name: 'Oat Bar',
          brand: 'Kedai Oats',
          values: const Per100g(kcal: 400, proteinG: 20, carbG: 50, fatG: 13),
          servingName: '1 bar',
          servingGrams: 30,
          barcode: known,
        ),
      );
      final camera = FakeBarcodeCamera();
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            databaseProvider.overrideWithValue(db),
            httpClientProvider.overrideWithValue(offlineClient()),
            barcodeCameraProvider.overrideWithValue(camera),
          ],
          child: MaterialApp(
            debugShowCheckedModeBanner: false,
            theme: buildAppTheme(
              accent: TabAccent.logFood,
              brightness: brightness,
            ),
            home: const LogFoodScreen(slot: MealSlot.snack),
          ),
        ),
      );

      Future<void> settle() async {
        for (var i = 0; i < 8; i++) {
          await tester.runAsync(
            () => Future<void>.delayed(const Duration(milliseconds: 20)),
          );
          await tester.pump(const Duration(milliseconds: 150));
        }
      }

      Future<void> shot(String name) async {
        await settle();
        await expectLater(
          find.byType(MaterialApp),
          matchesGoldenFile('screens/$name$suffix.png'),
        );
      }

      void closeSheet() =>
          tester.state<NavigatorState>(find.byType(Navigator)).pop();

      Future<void> scan() async {
        await settle();
        await tester.tap(find.byTooltip('Scan barcode'));
        await settle();
      }

      await scan();
      await shot('barcode_scan');
      camera.see([unknown]);
      await shot('barcode_new');
      closeSheet();
      await scan();
      camera.see([known]);
      await shot('barcode_found');
      closeSheet();
      camera.problem = BarcodeCameraProblem.notAllowed;
      await scan();
      await shot('barcode_not_allowed');

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.runAsync(db.close);
    });
  }
}
