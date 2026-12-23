import 'package:clock/clock.dart';
import 'package:drift/drift.dart' show DatabaseConnection, driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pinggan_app/app/providers.dart';
import 'package:pinggan_app/data/database.dart';
import 'package:pinggan_app/features/settings/settings_screen.dart';
import 'package:pinggan_app/theme/app_theme.dart';

import 'support/fake_prices.dart';
import 'support/seed_profile.dart';

/// Settings says how old the price data is once it's more than a week old,
/// so a price job that stopped doesn't go unnoticed.
void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  Future<Text> footer(WidgetTester tester, {required String newest}) async {
    tester.view.physicalSize = const Size(1080, 8000);
    tester.view.devicePixelRatio = 2.75;
    addTearDown(tester.view.reset);
    final db = AppDatabase(
      DatabaseConnection(
        NativeDatabase.memory(),
        closeStreamsSynchronously: true,
      ),
    );
    addTearDown(db.close);
    await tester.runAsync(() => seedProfile(db));
    await withClock(Clock.fixed(DateTime(2026, 12, 23, 9)), () async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            databaseProvider.overrideWithValue(db),
            httpClientProvider.overrideWithValue(offlineClient()),
            pricesUpdatedProvider.overrideWith((ref) => Stream.value(newest)),
          ],
          child: MaterialApp(
            theme: buildAppTheme(),
            home: const Scaffold(body: SettingsScreen()),
          ),
        ),
      );
      for (var i = 0; i < 10; i++) {
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 10)),
        );
        await tester.pump(const Duration(milliseconds: 20));
      }
    });
    final text = tester.widget<Text>(find.textContaining('Price data updated'));
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
    return text;
  }

  testWidgets('recent prices: just the date', (tester) async {
    final text = await footer(tester, newest: '2026-12-22');
    expect(text.data, 'Price data updated 22 Dec.');
    expect(text.style?.color, isNot(PingganColors.light.warning));
  });

  testWidgets('prices over a week old: a warning', (tester) async {
    final text = await footer(tester, newest: '2026-12-12');
    expect(
      text.data,
      'Price data updated 12 Dec, 11 days ago. '
      'Food costs may be out of date.',
    );
    expect(text.style?.color, PingganColors.light.warning);
  });
}
