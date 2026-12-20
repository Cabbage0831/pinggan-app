import 'package:flutter_test/flutter_test.dart';
import 'package:pinggan_app/domain/label_scan.dart';
import 'package:pinggan_app/domain/nutrition.dart';

void main() {
  group('labelScanToForm', () {
    test('uses the per 100 g column and keeps the serving', () {
      final scan = LabelScan.fromJson({
        'isNutritionLabel': true,
        'productName': 'Oat Bar',
        'brand': 'Munchy',
        'servingDescription': '1 bar',
        'servingSize': 30,
        'netContents': 180,
        'unit': 'g',
        'per100': {
          'energy': 400,
          'energyUnit': 'kcal',
          'protein': 20,
          'carbohydrate': 50.5,
          'fat': 13.25,
          'sugar': null,
          'sodiumMg': 210,
        },
        'perServing': {
          'energy': 120,
          'energyUnit': 'kcal',
          'protein': 6,
          'carbohydrate': 15,
          'fat': 4,
        },
        'unreadable': ['fibre'],
      });
      final fill = labelScanToForm(scan);
      expect(fill.basis, LabelBasis.per100g);
      expect(fill.energyInKj, isFalse);
      expect(fill.fields, {
        'name': 'Oat Bar',
        'brand': 'Munchy',
        'servingName': '1 bar',
        'servingGrams': '30',
        'energy': '400',
        'protein': '20',
        'carb': '50.5',
        'fat': '13.25',
        'sodium': '210',
      });
      expect(fill.unreadable, ['fibre']);
      expect(fill.inMl, isFalse);
    });

    test('falls back to per serving, in kJ', () {
      final fill = labelScanToForm(
        LabelScan.fromJson({
          'isNutritionLabel': true,
          'unit': 'g',
          'per100': null,
          'perServing': {
            'energy': 502,
            'energyUnit': 'kJ',
            'protein': 6,
            'carbohydrate': 15,
            'fat': 4,
          },
        }),
      );
      expect(fill.basis, LabelBasis.perServing);
      expect(fill.energyInKj, isTrue);
      expect(fill.fields['energy'], '502');
    });

    test('an empty per 100 g column counts as missing', () {
      final fill = labelScanToForm(
        LabelScan.fromJson({
          'per100': {'energy': null, 'protein': null},
          'perServing': {'energy': 100, 'protein': 1},
        }),
      );
      expect(fill.basis, LabelBasis.perServing);
    });

    test('salt becomes sodium; ml labels are flagged', () {
      final fill = labelScanToForm(
        LabelScan.fromJson({
          'unit': 'ml',
          'per100': {
            'energy': 42,
            'protein': 0,
            'carbohydrate': 10.6,
            'fat': 0,
            'saltG': 0.02,
          },
        }),
      );
      expect(fill.fields['sodium'], '8');
      expect(fill.fields['protein'], '0');
      expect(fill.inMl, isTrue);
    });

    test('drops negative, missing and garbage values', () {
      final fill = labelScanToForm(
        LabelScan.fromJson({
          'productName': '  ',
          'servingSize': 0,
          'netContents': -5,
          'per100': {
            'energy': '250',
            'protein': -1,
            'carbohydrate': 'abc',
            'fat': '3,5',
          },
        }),
      );
      expect(fill.fields, {'energy': '250', 'fat': '3.5'});
    });
  });

  test('isNutritionLabel and hasValues', () {
    expect(
      LabelScan.fromJson({'isNutritionLabel': false}).isNutritionLabel,
      isFalse,
    );
    expect(LabelScan.fromJson({}).isNutritionLabel, isTrue);
    expect(LabelScan.fromJson({}).hasValues, isFalse);
    expect(
      LabelScan.fromJson({
        'perServing': {'fat': 1},
      }).hasValues,
      isTrue,
    );
  });

  test(
    'staleScanBoxes: boxes the last scan filled that the next one missed',
    () {
      final next = labelScanToForm(
        LabelScan.fromJson({
          'productName': 'Rice Cake',
          'per100': {'energy': 380, 'protein': 8},
        }),
      );
      expect(
        staleScanBoxes({
          'name': 'Oat Bar',
          'servingGrams': '30',
          'energy': '400',
          'sugar': '12',
        }, next),
        {'servingGrams', 'sugar'},
      );
      expect(staleScanBoxes({}, next), isEmpty);
    },
  );

  test('formatScanned', () {
    expect(formatScanned(12), '12');
    expect(formatScanned(3.25), '3.25');
    expect(formatScanned(0.1 + 0.2), '0.3');
    expect(formatScanned(1.999), '2');
  });
}
