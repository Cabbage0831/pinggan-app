import 'dart:typed_data';

import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pinggan_app/data/database.dart';
import 'package:pinggan_app/data/label_scanner.dart';
import 'package:pinggan_app/data/meal_scanner.dart';
import 'package:pinggan_app/data/scan_quota.dart';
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

  test('meal scans: 2 on Flash, then Flash-Lite, then the limit', () async {
    final fake = FakeMealScanner(result: nasiLemakScan());
    final meals = QuotaMealScanner(fake, quota);

    for (var i = 0; i < flashScansPerDay; i++) {
      await meals.scan(photo);
      expect(fake.lastLiteOnly, isFalse);
    }
    for (var i = 0; i < liteScansPerDay; i++) {
      await meals.scan(photo);
      expect(fake.lastLiteOnly, isTrue);
    }
    expect(await quota.today(), (flash: 2, lite: 20));
    await expectLater(
      meals.scan(photo),
      throwsA(
        isA<MealScanException>().having(
          (e) => e.kind,
          'kind',
          MealScanFailure.limitReached,
        ),
      ),
    );
  });

  test('label scans share the Flash-Lite count', () async {
    final labels = QuotaLabelScanner(FakeLabelScanner(result: _label), quota);
    final fake = FakeMealScanner(result: nasiLemakScan());
    final meals = QuotaMealScanner(fake, quota);

    for (var i = 0; i < liteScansPerDay; i++) {
      await labels.scan(photo);
    }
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
    // Flash is still there for meals.
    await meals.scan(photo);
    expect(fake.lastLiteOnly, isFalse);
    expect(await quota.today(), (flash: 1, lite: 20));
  });

  test('a Flash scan answered by Flash-Lite counts as Flash-Lite', () async {
    final meals = QuotaMealScanner(
      FakeMealScanner(result: nasiLemakScan(model: 'gemini-3.5-flash-lite')),
      quota,
    );
    await meals.scan(photo);
    expect(await quota.today(), (flash: 0, lite: 1));
  });

  test(
    'falling back once Flash-Lite is used up still counts as Flash',
    () async {
      final labels = QuotaLabelScanner(FakeLabelScanner(result: _label), quota);
      for (var i = 0; i < liteScansPerDay; i++) {
        await labels.scan(photo);
      }
      // Flash is busy every time, so the Worker answers with Flash-Lite.
      final meals = QuotaMealScanner(
        FakeMealScanner(result: nasiLemakScan(model: 'gemini-3.5-flash-lite')),
        quota,
      );
      for (var i = 0; i < flashScansPerDay; i++) {
        await meals.scan(photo);
      }
      expect(await quota.today(), (flash: 2, lite: 20));
      expect(scansLeft(await quota.today(), ScanKind.meal), 0);
      await expectLater(
        meals.scan(photo),
        throwsA(
          isA<MealScanException>().having(
            (e) => e.kind,
            'kind',
            MealScanFailure.limitReached,
          ),
        ),
      );
    },
  );

  test('scans that never reached Gemini are given back', () async {
    for (final kind in [
      MealScanFailure.offline,
      MealScanFailure.timeout,
      MealScanFailure.busy,
    ]) {
      final meals = QuotaMealScanner(
        FakeMealScanner(error: MealScanException(kind)),
        quota,
      );
      await expectLater(meals.scan(photo), throwsA(isA<MealScanException>()));
    }
    expect(await quota.today(), (flash: 0, lite: 0));

    // Gemini looked at it, so it counts.
    final notFood = QuotaMealScanner(
      FakeMealScanner(error: const MealScanException(MealScanFailure.notFood)),
      quota,
    );
    await expectLater(notFood.scan(photo), throwsA(isA<MealScanException>()));
    expect(await quota.today(), (flash: 1, lite: 0));
  });

  test('starts again the next day', () async {
    final meals = QuotaMealScanner(
      FakeMealScanner(result: nasiLemakScan()),
      quota,
    );
    await meals.scan(photo);
    await meals.scan(photo);
    now = DateTime(2026, 12, 13, 0, 1);
    expect(await quota.today(), (flash: 0, lite: 0));
    await meals.scan(photo);
    expect(await quota.today(), (flash: 1, lite: 0));
  });

  test(
    'a scan that ends after midnight changes only the day it was booked',
    () async {
      // Booked on Flash at 23:59, answered by Flash-Lite after midnight.
      final lite = QuotaMealScanner(
        _MidnightScanner(
          () => now = DateTime(2026, 12, 13, 0, 1),
          result: nasiLemakScan(model: 'gemini-3.5-flash-lite'),
        ),
        quota,
      );
      now = DateTime(2026, 12, 12, 23, 59);
      await lite.scan(photo);
      expect(await quota.today(), (flash: 0, lite: 0));

      // A new day's scan, then a failed one booked the night before.
      final meals = QuotaMealScanner(
        FakeMealScanner(result: nasiLemakScan()),
        quota,
      );
      await meals.scan(photo);
      final offline = QuotaMealScanner(
        _MidnightScanner(
          () => now = DateTime(2026, 12, 14, 0, 1),
          error: const MealScanException(MealScanFailure.offline),
        ),
        quota,
      );
      now = DateTime(2026, 12, 13, 23, 59);
      await meals.scan(photo); // 13 Dec: both Flash scans used
      await expectLater(offline.scan(photo), throwsA(isA<MealScanException>()));
      await meals.scan(photo); // 14 Dec's first
      expect(await quota.today(), (flash: 1, lite: 0));
    },
  );
}

/// A meal scan that runs past midnight: [crossMidnight] moves the clock
/// while it's in flight.
class _MidnightScanner extends FakeMealScanner {
  _MidnightScanner(this.crossMidnight, {super.result, super.error});
  final void Function() crossMidnight;

  @override
  Future<MealScan> scan(
    Uint8List jpeg, {
    String? note,
    List<String> myDishes = const [],
    bool liteOnly = false,
  }) {
    crossMidnight();
    return super.scan(jpeg, note: note, myDishes: myDishes, liteOnly: liteOnly);
  }
}
