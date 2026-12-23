import 'package:flutter_test/flutter_test.dart';
import 'package:pinggan_app/data/enums.dart';
import 'package:pinggan_app/domain/pricing.dart';

void main() {
  group('split by calories (FR-COST-14)', () {
    test('the SRS example: RM 12.00, chicken 300 of 700 kcal', () {
      final shares = splitByCalories(12, [300, 350, 50]);
      expect(shares[0], 5.14); // 12 × 300 ÷ 700
      expect(shares.reduce((a, b) => a + b), closeTo(12, 1e-9));
    });

    test('shares are whole sen and always add up to the price', () {
      final shares = splitByCalories(10, [1, 1, 1]);
      expect(shares..sort(), [3.33, 3.33, 3.34]);
    });

    test('no calories at all: equal shares; no items: nothing', () {
      expect(splitByCalories(3, [0, 0]), [1.5, 1.5]);
      expect(splitByCalories(3, []), isEmpty);
    });
  });

  group('unit labels', () {
    test('DOSM units read naturally', () {
      expect(unitLabel('1kg', 1000), 'kg');
      expect(unitLabel('10 kg', 10000), '10 kg');
      expect(unitLabel('30 biji', 1875), '30 eggs');
      expect(unitLabel('227g', 227), '227 g');
      expect(unitLabel('425 g', 425), '425 g');
    });

    test('an unknown unit falls back to its weight', () {
      expect(unitLabel('1 tin', 425), '425 g');
      expect(unitLabel(null, 1000), 'kg');
    });
  });

  test('price data is old only after more than 7 days', () {
    int? days(String newest) =>
        oldPriceDataDays(newest: newest, today: '2027-01-03');
    expect(days('2027-01-02'), isNull);
    expect(days('2026-12-27'), isNull); // exactly 7 days
    expect(days('2026-12-26'), 8);
    expect(days('2026-11-19'), 45);
  });

  test('cost uses the edible share: bones and shells are paid for', () {
    const fillet = PriceQuote(
      level: PriceLevel.district,
      rm: 10,
      unitGrams: 1000,
      unitLabel: 'kg',
      date: '2026-11-19',
      ediblePct: 40,
    );
    // 100 g of fillet needs 250 g of whole fish at RM 10/kg.
    expect(fillet.costFor(100), closeTo(2.5, 1e-9));
    expect(fillet.per100g, closeTo(2.5, 1e-9));
  });
}
