import 'package:drift/drift.dart' show DatabaseConnection, driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter/rendering.dart' show RenderParagraph;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pinggan_app/app/providers.dart';
import 'package:pinggan_app/data/database.dart';
import 'package:pinggan_app/features/plan/meal_plan_screen.dart';
import 'package:pinggan_app/theme/app_theme.dart';

import 'support/fake_prices.dart';

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  testWidgets('the plan\'s tab labels aren\'t cut off at double-size text', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 3;
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    final db = AppDatabase(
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
        ],
        child: MaterialApp(
          theme: buildAppTheme(),
          home: const MealPlanScreen(planId: 'p'),
        ),
      ),
    );
    await tester.pump();

    for (final name in ['Meals', 'Shopping List']) {
      final label = find.descendant(
        of: find.byType(TabBar),
        matching: find.text(name),
      );
      final paragraph = tester.renderObject<RenderParagraph>(
        find.descendant(of: label, matching: find.byType(RichText)),
      );
      expect(
        paragraph.size.width,
        greaterThanOrEqualTo(paragraph.getMaxIntrinsicWidth(double.infinity)),
        reason: '$name has room for all its letters',
      );
      final tab = tester.getRect(
        find.ancestor(of: label, matching: find.byType(Tab)),
      );
      expect(tester.getRect(label).width, lessThanOrEqualTo(tab.width + 0.01));
    }

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.runAsync(db.close);
  });
}
