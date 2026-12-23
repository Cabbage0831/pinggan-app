import 'dart:async';

import 'package:drift/drift.dart' show DatabaseConnection;
import 'package:drift/native.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pinggan_app/app/providers.dart';
import 'package:pinggan_app/data/database.dart';
import 'package:pinggan_app/data/prices/price_sync.dart';
import 'package:pinggan_app/data/settings_queries.dart';

import '../support/fake_prices.dart';
import '../support/seed_profile.dart';

/// Prices don't wait on, or fail with, the bundled list of shop locations.
/// That list is read once per run, so these tests keep a file of their own.
void main() {
  testWidgets('prices still sync when the shop locations can\'t be read', (
    tester,
  ) async {
    tester.binding.defaultBinaryMessenger.setMockMessageHandler(
      'flutter/assets',
      (_) async => null,
    );
    addTearDown(
      () => tester.binding.defaultBinaryMessenger.setMockMessageHandler(
        'flutter/assets',
        null,
      ),
    );
    final db = AppDatabase(
      DatabaseConnection(
        NativeDatabase.memory(),
        closeStreamsSynchronously: true,
      ),
    );
    await tester.runAsync(() async {
      await seedProfile(db);
      await db.saveFavouriteShop(17764);
    });

    late WidgetRef ref;
    AsyncValue<PriceSyncResult>? sync;
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          databaseProvider.overrideWithValue(db),
          httpClientProvider.overrideWithValue(offlineClient()),
        ],
        child: Consumer(
          builder: (_, r, _) {
            ref = r;
            sync = r.watch(priceSyncProvider);
            return const SizedBox.shrink();
          },
        ),
      ),
    );
    Future<void> settle() async {
      for (var i = 0; i < 10; i++) {
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 10)),
        );
        await tester.pump(const Duration(milliseconds: 20));
      }
    }

    await settle();
    expect(ref.read(profileProvider).value?.favouritePremiseCode, 17764);
    // Offline, so each gets as far as the download and stops there.
    expect(sync?.value, PriceSyncResult.failed);

    PriceSyncResult? check;
    unawaited(checkForNewPrices(ref).then((r) => check = r));
    await settle();
    expect(check, PriceSyncResult.failed);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.runAsync(db.close);
  });
}
