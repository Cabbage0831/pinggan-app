import 'dart:typed_data';

import '../domain/label_scan.dart';
import '../domain/meal_scan.dart';
import 'database.dart';
import 'label_scanner.dart';
import 'meal_scanner.dart';
import 'settings_queries.dart';

/// AppMeta key for today's scan count: "yyyy-mm-dd|count".
const scanQuotaKey = 'scan_quota';

/// Scans one phone may make a day, label and meal scans together. Everyone
/// shares one free Gemini key, whose Flash-Lite quota is about 500 a day, so
/// this lets 25 phones use all of theirs. Counted on the phone only, so
/// clearing the app's data resets it; the key's free quota caps everyone
/// anyway.
const scansPerDay = 20;

/// "N scans left today" only shows at this many or fewer
/// (SCAN_REDESIGN_PLAN.md Q3), so most days stay quiet.
const fewScansLeft = 5;

/// Scans this phone can still make after [used] today.
int scansLeft(int used) => used < scansPerDay ? scansPerDay - used : 0;

/// Counts this phone's scans per local day, in AppMeta.
class ScanQuota {
  ScanQuota(this.db, {DateTime Function()? now}) : _now = now ?? DateTime.now;

  final AppDatabase db;
  final DateTime Function() _now;

  String get _today {
    final d = _now();
    String two(int n) => n.toString().padLeft(2, '0');
    return '${d.year}-${two(d.month)}-${two(d.day)}';
  }

  /// Scans made today; zero on a new day. A count written by 1.3.0 or older
  /// ("day|flash|lite") also reads as zero.
  Future<int> usedToday() async {
    final parts = (await db.readMeta(scanQuotaKey))?.split('|') ?? const [];
    if (parts.length != 2 || parts[0] != _today) return 0;
    return int.tryParse(parts[1]) ?? 0;
  }

  Future<void> _write(int used) =>
      db.writeMeta(scanQuotaKey, '$_today|${used < 0 ? 0 : used}');

  /// Books one scan before it's sent. Returns the day it was counted on, or
  /// null when the day's scans are used up.
  Future<String?> book() => db.transaction(() async {
    final used = await usedToday();
    if (used >= scansPerDay) return null;
    await _write(used + 1);
    return _today;
  });

  /// Gives a scan booked on [day] back, when it never reached Gemini. One
  /// booked before midnight was counted on a day that's over, so the new
  /// day's count is left alone.
  Future<void> refund(String day) => db.transaction(() async {
    if (day != _today) return;
    await _write(await usedToday() - 1);
  });
}

/// Failures where Gemini never answered, so the scan isn't counted.
bool _notCounted(Object kind) =>
    kind == MealScanFailure.offline ||
    kind == MealScanFailure.timeout ||
    kind == MealScanFailure.busy ||
    kind == MealScanFailure.notSetUp ||
    kind == LabelScanFailure.offline ||
    kind == LabelScanFailure.timeout ||
    kind == LabelScanFailure.busy ||
    kind == LabelScanFailure.notSetUp;

/// Meal scans within the daily limit.
class QuotaMealScanner implements MealScanner {
  QuotaMealScanner(this.inner, this.quota);

  final MealScanner inner;
  final ScanQuota quota;

  @override
  bool get isAvailable => inner.isAvailable;

  @override
  Future<MealScan> scan(
    Uint8List jpeg, {
    String? note,
    List<String> myDishes = const [],
  }) async {
    final booking = await quota.book();
    if (booking == null) {
      throw const MealScanException(MealScanFailure.limitReached);
    }
    try {
      return await inner.scan(jpeg, note: note, myDishes: myDishes);
    } on MealScanException catch (e) {
      if (_notCounted(e.kind)) await quota.refund(booking);
      rethrow;
    }
  }
}

/// Label scans within the same daily limit.
class QuotaLabelScanner implements LabelScanner {
  QuotaLabelScanner(this.inner, this.quota);

  final LabelScanner inner;
  final ScanQuota quota;

  @override
  bool get isAvailable => inner.isAvailable;

  @override
  Future<LabelScan> scan(Uint8List jpeg) async {
    final booking = await quota.book();
    if (booking == null) {
      throw const LabelScanException(LabelScanFailure.limitReached);
    }
    try {
      return await inner.scan(jpeg);
    } on LabelScanException catch (e) {
      if (_notCounted(e.kind)) await quota.refund(booking);
      rethrow;
    }
  }
}
