import 'package:flutter_test/flutter_test.dart';
import 'package:pinggan_app/data/scan_quota.dart';

void main() {
  test('counts down to zero, never below', () {
    expect(scansLeft(0), scansPerDay);
    expect(scansLeft(scansPerDay - 3), 3);
    expect(scansLeft(scansPerDay), 0);
    expect(scansLeft(scansPerDay + 5), 0);
  });
}
