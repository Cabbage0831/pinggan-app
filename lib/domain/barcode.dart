/// Product barcodes (FR-LOG-13): the EAN and UPC codes printed on packs.
library;

/// The kinds of product barcode the camera looks for. The kind matters:
/// an 8-digit EAN-8 and an 8-digit UPC-E are read differently.
enum BarcodeKind { ean13, ean8, upcA, upcE }

/// One barcode as the camera read it.
typedef BarcodeRead = ({String digits, BarcodeKind kind});

final _digitsOnly = RegExp(r'^[0-9]+$');

/// [read] as the 13 digits Pinggan stores, or null for a misread.
///
/// The same pack can be read as a 12-digit UPC-A or as a 13-digit EAN-13
/// starting with 0, so every kind is stored in one form: shorter codes get
/// zeros in front (GS1's own rule), and UPC-E is expanded to UPC-A first.
String? productBarcode(BarcodeRead read) {
  final d = read.digits;
  if (!_digitsOnly.hasMatch(d)) return null;
  final full = switch (read.kind) {
    BarcodeKind.ean13 when d.length == 13 => d,
    BarcodeKind.ean8 when d.length == 8 => d,
    // Some readers give UPC-A as EAN-13, and UPC-E already expanded.
    BarcodeKind.upcA when d.length == 12 || d.length == 13 => d,
    BarcodeKind.upcE when d.length == 12 => d,
    BarcodeKind.upcE when d.length == 8 => _expandUpcE(d),
    _ => null,
  };
  if (full == null) return null;
  final code = full.padLeft(13, '0');
  return _checkDigitFits(code) ? code : null;
}

/// The product barcode in one camera frame. Null when there is none, or
/// when different products are in view and it can't tell which is meant.
String? soleProductBarcode(Iterable<BarcodeRead> reads) {
  final codes = {for (final r in reads) ?productBarcode(r)};
  return codes.length == 1 ? codes.single : null;
}

/// UPC-E leaves out a run of zeros from a UPC-A code; its second-last digit
/// says where they go. The first and last digits are kept as they are.
String _expandUpcE(String d) {
  final m = d.substring(1, 7);
  final body = switch (m[5]) {
    '0' || '1' || '2' => '${m.substring(0, 2)}${m[5]}0000${m.substring(2, 5)}',
    '3' => '${m.substring(0, 3)}00000${m.substring(3, 5)}',
    '4' => '${m.substring(0, 4)}00000${m[4]}',
    _ => '${m.substring(0, 5)}0000${m[5]}',
  };
  return '${d[0]}$body${d[7]}';
}

/// The last digit is worked out from the others (weights 1 and 3 in turn),
/// so a wrongly read digit is caught.
bool _checkDigitFits(String code) {
  var sum = 0;
  for (var i = 0; i < 12; i++) {
    sum += int.parse(code[i]) * (i.isEven ? 1 : 3);
  }
  return (10 - sum % 10) % 10 == int.parse(code[12]);
}
