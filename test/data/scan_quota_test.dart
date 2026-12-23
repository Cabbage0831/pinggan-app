import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pinggan_app/data/database.dart';
import 'package:pinggan_app/data/scan_quota.dart';
import 'package:pinggan_app/data/settings_queries.dart';

void main() {
  late AppDatabase db;
  late DateTime now;
  late ScanQuota quota;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    now = DateTime(2026, 12, 12, 9);
    quota = ScanQuota(db, now: () => now);
  });
  tearDown(() => db.close());

  test('books up to the daily limit', () async {
    for (var i = 0; i < scansPerDay; i++) {
      expect(await quota.book(), '2026-12-12');
    }
    expect(await quota.book(), isNull);
    expect(await quota.usedToday(), scansPerDay);
  });

  test('gives a scan back, but only on the day it was booked', () async {
    final day = (await quota.book())!;
    await quota.refund(day);
    expect(await quota.usedToday(), 0);

    final yesterday = (await quota.book())!;
    now = DateTime(2026, 12, 13, 0, 1);
    await quota.book();
    await quota.refund(yesterday);
    expect(await quota.usedToday(), 1);
  });

  test('starts again the next day', () async {
    await quota.book();
    await quota.book();
    now = DateTime(2026, 12, 13, 0, 1);
    expect(await quota.usedToday(), 0);
    await quota.book();
    expect(await quota.usedToday(), 1);
  });

  test('a count from an older version reads as a new day', () async {
    await db.writeMeta(scanQuotaKey, '2026-12-12|2|20');
    expect(await quota.usedToday(), 0);
    await quota.book();
    expect(await quota.usedToday(), 1);
  });
}
