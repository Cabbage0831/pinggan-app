import 'package:drift/drift.dart' show DatabaseConnection, driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pinggan_app/app/providers.dart';
import 'package:pinggan_app/data/database.dart';
import 'package:pinggan_app/data/food_queries.dart';
import 'package:pinggan_app/features/common/widgets.dart';
import 'package:pinggan_app/features/log_food/add_from_label_screen.dart';
import 'package:pinggan_app/theme/app_theme.dart';

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  Future<(AppDatabase, Food? Function())> openScreen(
    WidgetTester tester,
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
    Food? saved;
    await tester.pumpWidget(
      ProviderScope(
        overrides: [databaseProvider.overrideWithValue(db)],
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
    return (db, () => saved);
  }

  Future<void> type(WidgetTester tester, String label, String value) async {
    final field = find.widgetWithText(TextFormField, label);
    await tester.ensureVisible(field);
    await tester.enterText(field, value);
    await tester.pump();
  }

  Future<void> save(WidgetTester tester) async {
    final button = find.text('Save to My Foods');
    await tester.tap(button);
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 200)),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('copy a label per serving, see it per 100 g, save it', (
    tester,
  ) async {
    final (db, saved) = await openScreen(tester);

    // Log Food's look: header on the band, card titles, chips.
    expect(find.text('Add From Label'), findsOneWidget);
    expect(find.byType(BackButton), findsOneWidget);
    // No scan Worker in test builds, so no Scan button.
    expect(find.text('Scan'), findsNothing);
    expect(find.text('Label Column'), findsOneWidget);
    expect(find.widgetWithText(ChoiceChip, 'Per Serving'), findsOneWidget);

    // The Label Column icon follows the column picked.
    expect(find.byType(SteamingPlateIcon), findsOneWidget);
    await tester.tap(find.widgetWithText(ChoiceChip, 'Per 100 g'));
    await tester.pump();
    expect(find.byType(KitchenScaleIcon), findsOneWidget);
    expect(find.byType(SteamingPlateIcon), findsNothing);
    await tester.tap(find.widgetWithText(ChoiceChip, 'Per Serving'));
    await tester.pump();

    // A 30 g bar: 120 kcal, 6 g protein, 15 g carbs, 4 g fat a serving.
    await type(tester, 'Name', 'Oat bar');
    await type(tester, 'Serving Size', '30');
    await type(tester, 'Energy', '120');
    await type(tester, 'Protein', '6');
    await type(tester, 'Carbs', '15');
    await type(tester, 'Fat', '4');

    final summary = find.text('Saved Per 100 g');
    await tester.ensureVisible(summary);
    expect(find.text('400 kcal'), findsOneWidget);
    expect(find.text('Protein 20 g · Carbs 50 g · Fat 13 g'), findsOneWidget);

    await save(tester);
    expect(saved()?.name, 'Oat bar');
    expect(saved()?.kcal100g, closeTo(400, 1e-9));

    await tester.pumpWidget(const SizedBox());
    await tester.runAsync(db.close);
  });

  testWidgets('text past what the database takes is cut, impossible sodium is '
      'caught, and neither gets stuck saving', (tester) async {
    final (db, saved) = await openScreen(tester);
    await type(tester, 'Name', 'Kicap');
    await type(tester, 'Brand (Optional)', 'B' * 65);
    final per100g = find.widgetWithText(ChoiceChip, 'Per 100 g');
    await tester.ensureVisible(per100g);
    await tester.pumpAndSettle();
    await tester.tap(per100g);
    await tester.pump();
    await type(tester, 'Energy', '60');
    await type(tester, 'Protein', '5');
    await type(tester, 'Carbs', '10');
    await type(tester, 'Fat', '0');
    // 60,000 mg of sodium in 100 g is more than salt has: a typo.
    await type(tester, 'Sodium', '60000');
    await save(tester);
    expect(saved(), isNull);
    expect(find.textContaining('more than salt has'), findsOneWidget);

    await type(tester, 'Sodium', '6000');
    await save(tester);
    expect(saved()?.brand, 'B' * maxBrandLength);
    expect(saved()?.sodiumMg100g, 6000);

    await tester.pumpWidget(const SizedBox());
    await tester.runAsync(db.close);
  });
}
