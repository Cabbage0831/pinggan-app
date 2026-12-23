import 'dart:typed_data';

import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pinggan_app/data/database.dart';
import 'package:pinggan_app/data/label_scanner.dart';
import 'package:pinggan_app/data/meal_scanner.dart';
import 'package:pinggan_app/data/scan_quota.dart';
import 'package:pinggan_app/data/settings_queries.dart';
import 'package:pinggan_app/domain/label_scan.dart';
import 'package:pinggan_app/domain/meal_scan.dart';

import '../support/fake_label_scan.dart';
import '../support/fake_meal_scan.dart';

final _label = LabelScan.fromJson({
  'isNutritionLabel': true,
  'per100': {'energy': 400, 'energyUnit': 'kcal'},
});

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  late AppDatabase db;
  late DateTime now;
  late ScanQuota quota;
  final photo = Uint8List.fromList([0xFF, 0xD8, 0xFF, 0]);

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    now = DateTime(2026, 12, 12, 9);
    quota = ScanQuota(db, now: () => now);
  });
  tearDown(() => db.close());

  Matcher mealFails(MealScanFailure kind) =>
      throwsA(isA<MealScanException>().having((e) => e.kind, 'kind', kind));

  QuotaMealScanner meals([MealScanException? error]) => QuotaMealScanner(
    FakeMealScanner(result: nasiLemakScan(), error: error),
    quota,
  );

  test('label and meal scans share one daily count', () async {
    final label = FakeLabelScanner(result: _label);
    final labels = QuotaLabelScanner(label, quota);
    for (var i = 0; i < scansPerDay - 1; i++) {
      await labels.scan(photo);
    }
    await meals().scan(photo);
    expect(await quota.usedToday(), scansPerDay);

    await expectLater(
      meals().scan(photo),
      mealFails(MealScanFailure.limitReached),
    );
    await expectLater(
      labels.scan(photo),
      throwsA(
        isA<LabelScanException>().having(
          (e) => e.kind,
          'kind',
          LabelScanFailure.limitReached,
        ),
      ),
    );
    // Stopped before anything was sent.
    expect(label.scans, scansPerDay - 1);
  });

  test('scans that never reached Gemini are given back', () async {
    for (final kind in [
      MealScanFailure.offline,
      MealScanFailure.timeout,
      MealScanFailure.busy,
      MealScanFailure.notSetUp,
    ]) {
      await expectLater(
        meals(MealScanException(kind)).scan(photo),
        mealFails(kind),
      );
    }
    expect(await quota.usedToday(), 0);

    // Gemini looked at it, so it counts.
    await expectLater(
      meals(const MealScanException(MealScanFailure.notFood)).scan(photo),
      mealFails(MealScanFailure.notFood),
    );
    expect(await quota.usedToday(), 1);
  });

  test('starts again the next day', () async {
    await meals().scan(photo);
    await meals().scan(photo);
    now = DateTime(2026, 12, 13, 0, 1);
    expect(await quota.usedToday(), 0);
    await meals().scan(photo);
    expect(await quota.usedToday(), 1);
  });

  test('a count from an older version reads as a new day', () async {
    await db.writeMeta(scanQuotaKey, '2026-12-12|2|20');
    expect(await quota.usedToday(), 0);
    await meals().scan(photo);
    expect(await quota.usedToday(), 1);
  });

  test('a scan that fails after midnight leaves the new day alone', () async {
    now = DateTime(2026, 12, 12, 23, 59);
    final offline = QuotaMealScanner(
      _MidnightScanner(() async {
        now = DateTime(2026, 12, 13, 0, 1);
        await quota.book(); // The new day's first scan.
      }, error: const MealScanException(MealScanFailure.offline)),
      quota,
    );
    await expectLater(offline.scan(photo), mealFails(MealScanFailure.offline));
    expect(await quota.usedToday(), 1);
  });
}

/// A meal scan that runs past midnight: [crossMidnight] moves the clock
/// while it's in flight.
class _MidnightScanner extends FakeMealScanner {
  _MidnightScanner(this.crossMidnight, {super.error});
  final Future<void> Function() crossMidnight;

  @override
  Future<MealScan> scan(
    Uint8List jpeg, {
    String? note,
    List<String> myDishes = const [],
  }) async {
    await crossMidnight();
    return super.scan(jpeg, note: note, myDishes: myDishes);
  }
}
