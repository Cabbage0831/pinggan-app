import 'dart:typed_data';

import '../domain/label_scan.dart';
import '../domain/meal_scan.dart';
import 'database.dart';
import 'label_scanner.dart';
import 'meal_scanner.dart';
import 'settings_queries.dart';

/// AppMeta key for today's scan count: "yyyy-mm-dd|flash|lite".
const scanQuotaKey = 'scan_quota';

/// Scans one phone may make a day (MEAL_SCAN_PLAN.md M10). Meal scans use
/// Flash first, then Flash-Lite; label scans only use Flash-Lite, so they
/// share the Flash-Lite count. Counted on the phone only, so clearing the
/// app's data resets it; the key's free quota caps everyone anyway.
const flashScansPerDay = 2;
const liteScansPerDay = 20;

/// "N scans left today" only shows at this many or fewer
/// (SCAN_REDESIGN_PLAN.md Q3), so most days stay quiet.
const fewScansLeft = 5;

/// Which scan is asking how many are left.
enum ScanKind { label, meal }

/// Scans this phone can still make today. A label scan only uses
/// Flash-Lite. A meal scan uses any Flash left, then Flash-Lite, so it can
/// still go after the Flash-Lite count runs out if Flash hasn't.
int scansLeft(ScanUse use, ScanKind kind) {
  final lite = liteScansPerDay - use.lite;
  final flash = flashScansPerDay - use.flash;
  final left = switch (kind) {
    ScanKind.label => lite,
    ScanKind.meal => lite + (flash > 0 ? flash : 0),
  };
  return left > 0 ? left : 0;
}

/// Which model a scan was booked against.
enum ScanTier { flash, lite }

/// Today's use, from [ScanQuota].
typedef ScanUse = ({int flash, int lite});

/// A scan booked against [tier] on [day] ('yyyy-mm-dd').
typedef ScanBooking = ({ScanTier tier, String day});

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

  /// Today's counts; zero on a new day.
  Future<ScanUse> today() async {
    final parts = (await db.readMeta(scanQuotaKey))?.split('|') ?? const [];
    if (parts.length != 3 || parts[0] != _today) return (flash: 0, lite: 0);
    return (
      flash: int.tryParse(parts[1]) ?? 0,
      lite: int.tryParse(parts[2]) ?? 0,
    );
  }

  Future<void> _write(ScanUse use) => db.writeMeta(
    scanQuotaKey,
    '$_today|${use.flash < 0 ? 0 : use.flash}|${use.lite < 0 ? 0 : use.lite}',
  );

  /// Books one scan before it's sent: Flash while [wantFlash] and any are
  /// left, else Flash-Lite. Null when the day's scans are used up.
  Future<ScanBooking?> book({required bool wantFlash}) =>
      db.transaction(() async {
        final use = await today();
        if (wantFlash && use.flash < flashScansPerDay) {
          await _write((flash: use.flash + 1, lite: use.lite));
          return (tier: ScanTier.flash, day: _today);
        }
        if (use.lite < liteScansPerDay) {
          await _write((flash: use.flash, lite: use.lite + 1));
          return (tier: ScanTier.lite, day: _today);
        }
        return null;
      });

  /// Gives a booked scan back, when it never reached Gemini. A scan booked
  /// before midnight was counted on a day that's over, so the new day's
  /// count is left alone.
  Future<void> refund(ScanBooking booking) => db.transaction(() async {
    if (booking.day != _today) return;
    final use = await today();
    await _write(switch (booking.tier) {
      ScanTier.flash => (flash: use.flash - 1, lite: use.lite),
      ScanTier.lite => (flash: use.flash, lite: use.lite - 1),
    });
  });

  /// A Flash booking that the Worker answered with Flash-Lite (Flash was
  /// busy): it counts as Flash-Lite instead, on the day it was booked. When
  /// Flash-Lite is already used up it stays counted as Flash, so falling
  /// back can't hand the Flash scan back and go past the day's limit.
  Future<void> movedToLite(ScanBooking booking) => db.transaction(() async {
    if (booking.day != _today) return;
    final use = await today();
    if (use.lite >= liteScansPerDay) return;
    await _write((flash: use.flash - 1, lite: use.lite + 1));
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

/// Meal scans within the daily limit: Flash for the first
/// [flashScansPerDay], then Flash-Lite only.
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
    bool liteOnly = false,
  }) async {
    final booking = await quota.book(wantFlash: !liteOnly);
    if (booking == null) {
      throw const MealScanException(MealScanFailure.limitReached);
    }
    try {
      final scan = await inner.scan(
        jpeg,
        note: note,
        myDishes: myDishes,
        liteOnly: booking.tier == ScanTier.lite,
      );
      if (booking.tier == ScanTier.flash && scan.byLiteModel) {
        await quota.movedToLite(booking);
      }
      return scan;
    } on MealScanException catch (e) {
      if (_notCounted(e.kind)) await quota.refund(booking);
      rethrow;
    }
  }
}

/// Label scans within the daily Flash-Lite limit.
class QuotaLabelScanner implements LabelScanner {
  QuotaLabelScanner(this.inner, this.quota);

  final LabelScanner inner;
  final ScanQuota quota;

  @override
  bool get isAvailable => inner.isAvailable;

  @override
  Future<LabelScan> scan(Uint8List jpeg) async {
    final booking = await quota.book(wantFlash: false);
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
