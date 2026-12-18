import 'package:flutter_test/flutter_test.dart';
import 'package:pinggan_app/data/scan_quota.dart';

void main() {
  test('a new day has every scan left', () {
    const fresh = (flash: 0, lite: 0);
    expect(scansLeft(fresh, ScanKind.label), liteScansPerDay);
    expect(scansLeft(fresh, ScanKind.meal), liteScansPerDay + flashScansPerDay);
  });

  test('label scans only count Flash-Lite', () {
    expect(scansLeft((flash: 0, lite: 17), ScanKind.label), 3);
    // Flash left over doesn't help a label scan.
    expect(scansLeft((flash: 0, lite: 20), ScanKind.label), 0);
  });

  test('meal scans count Flash left, then Flash-Lite', () {
    expect(scansLeft((flash: 1, lite: 0), ScanKind.meal), 21);
    expect(scansLeft((flash: 2, lite: 17), ScanKind.meal), 3);
    // Labels used up the Flash-Lite count, but Flash is still there.
    expect(scansLeft((flash: 0, lite: 20), ScanKind.meal), 2);
    expect(scansLeft((flash: 2, lite: 20), ScanKind.meal), 0);
  });

  test('never below zero', () {
    expect(scansLeft((flash: 3, lite: 25), ScanKind.meal), 0);
    expect(scansLeft((flash: 3, lite: 25), ScanKind.label), 0);
  });
}
