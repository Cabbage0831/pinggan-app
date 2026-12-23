import 'package:drift/drift.dart' show DatabaseConnection, driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pinggan_app/app/gemini_key.dart';
import 'package:pinggan_app/app/providers.dart';
import 'package:pinggan_app/data/backup.dart';
import 'package:pinggan_app/data/database.dart';
import 'package:pinggan_app/data/gemini_key_store.dart';
import 'package:pinggan_app/data/queries.dart';
import 'package:pinggan_app/data/scan_quota.dart';
import 'package:pinggan_app/data/settings_queries.dart';
import 'package:pinggan_app/features/log_food/add_from_label_screen.dart';
import 'package:pinggan_app/features/meals/meal_scan_flow.dart';
import 'package:pinggan_app/features/settings/gemini_key_screen.dart';
import 'package:pinggan_app/theme/app_theme.dart';

import 'support/fake_label_scan.dart';
import 'support/fake_meal_scan.dart';

final _key = 'AQ.Ab8RN6${'k' * 36}WXYZ';

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  late AppDatabase db;
  late List<Uri> opened;
  late List<http.Request> asked;
  late String? clipboard;
  late int clipboardReads;
  const store = GeminiKeyStore();

  setUp(() {
    FlutterSecureStorage.setMockInitialValues({});
    opened = [];
    asked = [];
    clipboard = null;
    clipboardReads = 0;
  });

  Future<void> pump(
    WidgetTester tester,
    Widget home, {
    int googleSays = 200,
    bool browserOpens = true,
    Future<void> Function(AppDatabase db)? seed,
  }) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.75;
    addTearDown(tester.view.reset);
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async {
        if (call.method != 'Clipboard.getData') return null;
        clipboardReads++;
        return clipboard == null ? null : {'text': clipboard};
      },
    );
    addTearDown(
      () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        null,
      ),
    );
    db = AppDatabase(
      DatabaseConnection(
        NativeDatabase.memory(),
        closeStreamsSynchronously: true,
      ),
    );
    if (seed != null) await tester.runAsync(() => seed(db));
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          databaseProvider.overrideWithValue(db),
          httpClientProvider.overrideWithValue(
            MockClient((req) async {
              asked.add(req);
              return http.Response('{}', googleSays);
            }),
          ),
          openInBrowserTabProvider.overrideWithValue((url) async {
            opened.add(url);
            return browserOpens;
          }),
          labelScannerProvider.overrideWithValue(FakeLabelScanner()),
          mealScannerProvider.overrideWithValue(FakeMealScanner()),
        ],
        child: MaterialApp(theme: buildAppTheme(), home: home),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> close(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox());
    await tester.runAsync(db.close);
  }

  /// Leaves the app and comes back, as from a browser tab.
  Future<void> leaveAndReturn(WidgetTester tester) async {
    for (final s in [
      AppLifecycleState.inactive,
      AppLifecycleState.hidden,
      AppLifecycleState.paused,
      AppLifecycleState.hidden,
      AppLifecycleState.inactive,
      AppLifecycleState.resumed,
    ]) {
      tester.binding.handleAppLifecycleStateChanged(s);
    }
    await tester.pumpAndSettle();
  }

  testWidgets('get a key, come back, use the copied one', (tester) async {
    await pump(tester, const GeminiKeyScreen());
    await tester.tap(find.text('Get Free Key'));
    await tester.pumpAndSettle();
    expect(opened, [geminiKeyPage]);

    clipboard = '$_key\n';
    await leaveAndReturn(tester);
    expect(find.text('Use This Key?'), findsOneWidget);
    expect(find.textContaining('…WXYZ'), findsOneWidget);
    // Nothing is sent before they agree.
    expect(asked, isEmpty);

    await tester.tap(find.text('Use Key'));
    await tester.pumpAndSettle();
    expect(asked.single.headers['x-goog-api-key'], _key);
    expect(find.text('Your Key Is On'), findsOneWidget);
    expect(find.textContaining(_key), findsNothing);
    expect(await store.read(), _key);
    // Not in what a backup or export holds.
    final backup = await tester.runAsync(db.exportBackup);
    expect(backup, isNot(contains(_key)));
    await close(tester);
  });

  testWidgets('the clipboard is only read after Get Free Key', (tester) async {
    await pump(tester, const GeminiKeyScreen());
    clipboard = _key;
    await leaveAndReturn(tester);
    expect(clipboardReads, 0);
    expect(find.text('Use This Key?'), findsNothing);
    await close(tester);
  });

  testWidgets('Not Now keeps nothing and does not ask again', (tester) async {
    await pump(tester, const GeminiKeyScreen());
    await tester.tap(find.text('Get Free Key'));
    clipboard = 'nasi lemak';
    await leaveAndReturn(tester);
    expect(find.text('Use This Key?'), findsNothing);

    clipboard = _key;
    await leaveAndReturn(tester);
    await tester.tap(find.text('Not Now'));
    await tester.pumpAndSettle();
    await leaveAndReturn(tester);
    expect(find.text('Use This Key?'), findsNothing);
    expect(await store.read(), isNull);
    await close(tester);
  });

  testWidgets('a pasted key Google rejects is not saved', (tester) async {
    await pump(tester, const GeminiKeyScreen(), googleSays: 401);
    await tester.tap(find.text('Test and Save'));
    await tester.pumpAndSettle();
    expect(find.text('Paste your key first.'), findsOneWidget);

    await tester.enterText(find.byType(TextField), ' $_key ');
    await tester.tap(find.text('Test and Save'));
    await tester.pumpAndSettle();
    expect(asked.single.headers['x-goog-api-key'], _key);
    expect(find.textContaining('didn\'t accept this key'), findsOneWidget);
    // Still there to fix.
    expect(find.text(' $_key '), findsOneWidget);
    expect(await store.read(), isNull);
    await close(tester);
  });

  testWidgets('a shortened key ("…WXYZ") is refused and can be fixed', (
    tester,
  ) async {
    await pump(tester, const GeminiKeyScreen());
    await tester.enterText(find.byType(TextField), '…WXYZ');
    await tester.tap(find.text('Test and Save'));
    await tester.pumpAndSettle();
    expect(find.textContaining('didn\'t accept this key'), findsOneWidget);
    expect(find.textContaining('Testing the key'), findsNothing);
    expect(asked, isEmpty);

    await tester.enterText(find.byType(TextField), _key);
    await tester.tap(find.text('Test and Save'));
    await tester.pumpAndSettle();
    expect(find.text('Your Key Is On'), findsOneWidget);
    await close(tester);
  });

  testWidgets('the clipboard is left alone once a key is saved', (
    tester,
  ) async {
    await pump(tester, const GeminiKeyScreen());
    await tester.tap(find.text('Get Free Key'));
    clipboard = _key;
    await leaveAndReturn(tester);
    await tester.tap(find.text('Use Key'));
    await tester.pumpAndSettle();
    expect(find.text('Your Key Is On'), findsOneWidget);
    final reads = clipboardReads;

    clipboard = 'AQ.Ab8RN6${'z' * 40}';
    await leaveAndReturn(tester);
    expect(clipboardReads, reads);
    expect(find.text('Use This Key?'), findsNothing);
    await close(tester);
  });

  testWidgets('says where to go when no browser opens', (tester) async {
    await pump(tester, const GeminiKeyScreen(), browserOpens: false);
    await tester.tap(find.text('Get Free Key'));
    await tester.pumpAndSettle();
    expect(find.textContaining('aistudio.google.com'), findsOneWidget);
    await close(tester);
  });

  testWidgets('Remove Key asks first, then forgets it', (tester) async {
    FlutterSecureStorage.setMockInitialValues({'gemini_api_key': _key});
    await pump(tester, const GeminiKeyScreen());
    await tester.tap(find.text('Remove Key'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(await store.read(), _key);

    await tester.tap(find.text('Remove Key'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Remove'));
    await tester.pumpAndSettle();
    expect(await store.read(), isNull);
    expect(find.text('Get Free Key'), findsOneWidget);
    await close(tester);
  });

  testWidgets('used up: the label screen offers it, and adding a key turns '
      'scanning back on', (tester) async {
    await pump(
      tester,
      const AddFromLabelScreen(),
      seed: (db) =>
          db.writeMeta(scanQuotaKey, '${isoDay(DateTime.now())}|$scansPerDay'),
    );
    FilledButton takePhoto() =>
        tester.widget(find.widgetWithText(FilledButton, 'Take Photo'));
    expect(takePhoto().onPressed, isNull);

    await tester.tap(find.text('Use Your Own Free Key'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), _key);
    await tester.tap(find.text('Test and Save'));
    await tester.pumpAndSettle();
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(takePhoto().onPressed, isNotNull);
    expect(find.textContaining('used up'), findsNothing);
    await close(tester);
  });

  testWidgets('Lighter Model shows only with your own key', (tester) async {
    final review = MealScanReviewScreen(
      scan: nasiLemakScan(model: 'gemini-3.5-flash-lite'),
      photo: Uint8List.fromList([0xFF, 0xD8, 0xFF, 0]),
      day: '2026-12-12',
      slot: MealSlot.lunch,
      dishes: const [],
    );
    await pump(tester, review);
    expect(find.text('Lighter Model'), findsNothing);
    await close(tester);

    FlutterSecureStorage.setMockInitialValues({'gemini_api_key': _key});
    await pump(tester, review);
    expect(find.text('Lighter Model'), findsOneWidget);
    await close(tester);
  });
}
