import 'package:drift/drift.dart' show DatabaseConnection, driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pinggan_app/app/providers.dart';
import 'package:pinggan_app/data/database.dart';
import 'package:pinggan_app/features/common/widgets.dart';
import 'package:pinggan_app/features/log_food/add_from_label_screen.dart';
import 'package:pinggan_app/theme/app_theme.dart';

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  testWidgets('copy a label per serving, see it per 100 g, save it', (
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

    Future<void> type(String label, String value) async {
      final field = find.widgetWithText(TextFormField, label);
      await tester.ensureVisible(field);
      await tester.enterText(field, value);
      await tester.pump();
    }

    // A 30 g bar: 120 kcal, 6 g protein, 15 g carbs, 4 g fat a serving.
    await type('Name', 'Oat bar');
    await type('Serving Size', '30');
    await type('Energy', '120');
    await type('Protein', '6');
    await type('Carbs', '15');
    await type('Fat', '4');

    final summary = find.text('Saved per 100 g');
    await tester.ensureVisible(summary);
    expect(find.text('400 kcal'), findsOneWidget);
    expect(find.text('Protein 20 g · Carbs 50 g · Fat 13 g'), findsOneWidget);

    await tester.tap(find.text('Save to My Foods'));
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 200)),
    );
    await tester.pumpAndSettle();
    expect(saved?.name, 'Oat bar');
    expect(saved?.kcal100g, closeTo(400, 1e-9));

    await tester.pumpWidget(const SizedBox());
    await tester.runAsync(db.close);
  });
}
