import 'package:drift/drift.dart'
    show DatabaseConnection, Value, driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pinggan_app/app/app.dart';
import 'package:pinggan_app/app/location.dart';
import 'package:pinggan_app/app/providers.dart';
import 'package:pinggan_app/data/database.dart';
import 'package:pinggan_app/data/queries.dart';

import 'support/fake_prices.dart';

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  testWidgets('favourite shop: by name in the district, or nearest first', (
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
    final today = isoDay(DateTime.now());
    await tester.runAsync(() async {
      await db.saveOnboarding(
        profile: ProfilesCompanion.insert(
          sex: Sex.male,
          birthYear: 1996,
          heightCm: 172,
          activityLevel: ActivityLevel.mostlySitting,
          trainingDaysPerWeek: 4,
          state: 'Selangor',
          district: 'Petaling',
        ),
        goal: GoalsCompanion.insert(
          type: GoalType.maintain,
          rateKgPerWeek: 0,
          kcalTarget: 2400,
          proteinG: 140,
          carbG: 280,
          fatG: 75,
          startDate: today,
        ),
        weight: BodyMetricsCompanion.insert(date: today, weightKg: 70),
      );
      // As the price download stores them.
      for (final (code, name, district) in [
        (5179, 'MYDIN SELAYANG', 'Gombak'),
        (3302, 'PASAR SELAYANG BARU', 'Gombak'),
        (5274, 'MYDIN USJ', 'Petaling'),
        (10203, 'ECONSAVE KOTA KEMUNING', 'Petaling'),
        (99999, 'NO LOCATION YET', 'Petaling'),
      ]) {
        await db
            .into(db.pcPremises)
            .insert(
              PcPremisesCompanion.insert(
                premiseCode: Value(code),
                premise: name,
                premiseType: const Value('Hypermarket'),
                district: district,
                state: 'Selangor',
              ),
            );
      }
    });

    Future<void> settle() async {
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
    }

    Future<void> waitFor(Finder finder) async {
      for (var i = 0; i < 200 && finder.evaluate().isEmpty; i++) {
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 50)),
        );
        // Fake time moves with real time, so slides (e.g. to a tab) finish.
        await tester.pump(const Duration(milliseconds: 50));
      }
      expect(finder, findsWidgets);
    }

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          databaseProvider.overrideWithValue(db),
          httpClientProvider.overrideWithValue(offlineClient()),
          // Standing outside Pasar Selayang Baru.
          findMeProvider.overrideWithValue(
            () async => (lat: 3.2443, lng: 101.6650),
          ),
        ],
        child: const PingganApp(),
      ),
    );
    await waitFor(find.text('Settings'));
    await tester.tap(find.text('Settings').last);
    await waitFor(find.text('Favourite Shop'));
    await settle();
    await tester.ensureVisible(find.text('Favourite Shop'));
    await settle();
    await tester.tap(find.text('Favourite Shop'));
    await waitFor(find.text('MYDIN USJ'));
    await settle();

    // By name: Petaling's shops, with their addresses where known.
    expect(find.text('ECONSAVE KOTA KEMUNING'), findsOneWidget);
    expect(find.text('NO LOCATION YET'), findsOneWidget);
    expect(find.text('MYDIN SELAYANG'), findsNothing);

    // Nearest first, across districts and into KL (from the bundled
    // list); shops without a location left out.
    await tester.tap(find.text('Sort by Distance'));
    await waitFor(find.text('PASAR SELAYANG BARU'));
    await settle();
    final titles = tester
        .widgetList<ListTile>(find.byType(ListTile))
        .map((t) => (t.title! as Text).data)
        .toList();
    expect(titles.take(3), [
      'None',
      'PASAR SELAYANG BARU',
      'PASAR HARIAN SELAYANG ( KL )', // just over the border, in KL
    ]);
    expect(titles, contains('MYDIN SELAYANG'));
    expect(titles, isNot(contains('NO LOCATION YET')));
    expect(find.text('40 m · Gombak · Hypermarket'), findsOneWidget);

    await tester.tap(find.text('PASAR SELAYANG BARU'));
    await waitFor(find.text('PASAR SELAYANG BARU'));
    await settle();
    var profile = await tester.runAsync(() => db.watchProfile().first);
    expect(profile!.favouritePremiseCode, 3302);

    await tester.ensureVisible(find.text('Favourite Shop'));
    await settle();
    await tester.tap(find.text('Favourite Shop'));
    await waitFor(find.text('Shop Not Listed?'));
    await settle();
    // The saved shop is marked for TalkBack too, not only by its tick
    // (BUG-041).
    await tester.tap(find.text('Sort by Distance'));
    await waitFor(find.widgetWithText(ListTile, 'PASAR SELAYANG BARU'));
    await settle();
    final selected = tester
        .widgetList<ListTile>(find.byType(ListTile))
        .where((t) => t.selected)
        .map((t) => (t.title! as Text).data);
    expect(selected, ['PASAR SELAYANG BARU']);
    final semantics = tester.ensureSemantics();
    expect(
      tester.getSemantics(find.widgetWithText(ListTile, 'PASAR SELAYANG BARU')),
      isSemantics(isSelected: true),
    );
    semantics.dispose();
    Navigator.of(tester.element(find.text('Shop Not Listed?'))).pop();
    await settle();

    // A shop PriceCatcher doesn't visit, with a KL branch's prices.
    await tester.ensureVisible(find.text('Favourite Shop'));
    await settle();
    await tester.tap(find.text('Favourite Shop'));
    await waitFor(find.text('Shop Not Listed?'));
    await settle();
    await tester.tap(find.text('Shop Not Listed?'));
    await settle();
    await tester.enterText(
      find.widgetWithText(TextField, 'Shop Name'),
      'Jaya Grocer BMC Mall',
    );
    await settle();
    await tester.tap(find.text('Next'));
    await waitFor(find.text('Prices for Jaya Grocer BMC Mall'));
    await settle();
    await tester.enterText(find.byType(TextField), 'jaya grocer');
    await settle();
    expect(find.widgetWithText(ListTile, 'None'), findsNothing);
    await tester.tap(find.text('JAYA GROCER ( PEARL SHOPPING GALERY )'));
    await waitFor(find.text('Jaya Grocer BMC Mall'));
    await settle();
    profile = await tester.runAsync(() => db.watchProfile().first);
    expect(profile!.favouritePremiseCode, 17764);

    await tester.pumpWidget(const SizedBox());
    await tester.runAsync(db.close);
  });
}
