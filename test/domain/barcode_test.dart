import 'package:flutter_test/flutter_test.dart';
import 'package:pinggan_app/domain/barcode.dart';

void main() {
  String? read(String digits, BarcodeKind kind) =>
      productBarcode((digits: digits, kind: kind));

  test('an EAN-13 is kept as it is', () {
    expect(read('4006381333931', BarcodeKind.ean13), '4006381333931');
  });

  test('UPC-A and the same code read as EAN-13 are one product', () {
    expect(read('036000291452', BarcodeKind.upcA), '0036000291452');
    expect(read('0036000291452', BarcodeKind.upcA), '0036000291452');
    expect(read('0036000291452', BarcodeKind.ean13), '0036000291452');
  });

  test('EAN-8 gets zeros in front', () {
    expect(read('73513537', BarcodeKind.ean8), '0000073513537');
  });

  test('UPC-E expands to its UPC-A, whichever digit says where zeros go', () {
    for (final (short, long) in [
      ('04252614', '042100005264'),
      ('01234531', '012300000451'),
      ('01234543', '012340000053'),
      ('01234565', '012345000065'),
    ]) {
      final full = read(long, BarcodeKind.upcA);
      expect(full, isNotNull, reason: long);
      expect(read(short, BarcodeKind.upcE), full, reason: short);
    }
    expect(read('042100005264', BarcodeKind.upcE), '0042100005264');
  });

  test('misreads are dropped: a wrong digit, length or character', () {
    expect(read('4006381333932', BarcodeKind.ean13), isNull);
    expect(read('4006381333391', BarcodeKind.ean13), isNull);
    expect(read('400638133393', BarcodeKind.ean13), isNull);
    expect(read('40063813339A1', BarcodeKind.ean13), isNull);
    expect(read('', BarcodeKind.ean8), isNull);
  });

  test('a frame counts only when one product is in view', () {
    const pen = (digits: '4006381333931', kind: BarcodeKind.ean13);
    const tissue = (digits: '036000291452', kind: BarcodeKind.upcA);
    const tissueAsEan = (digits: '0036000291452', kind: BarcodeKind.ean13);
    const misread = (digits: '4006381333932', kind: BarcodeKind.ean13);
    expect(soleProductBarcode([]), isNull);
    expect(soleProductBarcode([pen]), '4006381333931');
    expect(soleProductBarcode([pen, misread]), '4006381333931');
    expect(soleProductBarcode([tissue, tissueAsEan]), '0036000291452');
    expect(soleProductBarcode([pen, tissue]), isNull);
  });
}
