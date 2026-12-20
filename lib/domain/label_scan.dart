import 'nutrition.dart';

/// One column of a nutrition panel as read from a photo (FR-LOG-12). A
/// null is a value that isn't printed or couldn't be read.
class ScannedColumn {
  const ScannedColumn({
    this.energy,
    this.energyInKj = false,
    this.proteinG,
    this.carbG,
    this.fatG,
    this.sugarG,
    this.fibreG,
    this.sodiumMg,
    this.saltG,
  });

  factory ScannedColumn.fromJson(Map<String, dynamic> j) => ScannedColumn(
    energy: _num(j['energy']),
    energyInKj: '${j['energyUnit']}'.toLowerCase() == 'kj',
    proteinG: _num(j['protein']),
    carbG: _num(j['carbohydrate']),
    fatG: _num(j['fat']),
    sugarG: _num(j['sugar']),
    fibreG: _num(j['fibre']),
    sodiumMg: _num(j['sodiumMg']),
    saltG: _num(j['saltG']),
  );

  final double? energy;
  final bool energyInKj;
  final double? proteinG;
  final double? carbG;
  final double? fatG;
  final double? sugarG;
  final double? fibreG;
  final double? sodiumMg;

  /// Some imported packs print salt instead of sodium.
  final double? saltG;

  /// Sodium as printed, or worked out from salt (1 g salt = 400 mg sodium).
  double? get sodium => sodiumMg ?? (saltG == null ? null : saltG! * 400);

  /// Has at least one of energy, protein, carbs and fat.
  bool get hasValues =>
      energy != null || proteinG != null || carbG != null || fatG != null;
}

/// What Gemini read from a label photo.
class LabelScan {
  const LabelScan({
    this.isNutritionLabel = true,
    this.productName,
    this.brand,
    this.servingDescription,
    this.servingGrams,
    this.netWeightGrams,
    this.inMl = false,
    this.per100g,
    this.perServing,
    this.unreadable = const [],
  });

  factory LabelScan.fromJson(Map<String, dynamic> j) {
    ScannedColumn? column(Object? c) =>
        c is Map<String, dynamic> ? ScannedColumn.fromJson(c) : null;
    return LabelScan(
      isNutritionLabel: j['isNutritionLabel'] != false,
      productName: _text(j['productName']),
      brand: _text(j['brand']),
      servingDescription: _text(j['servingDescription']),
      servingGrams: _num(j['servingSize']),
      netWeightGrams: _num(j['netContents']),
      inMl: '${j['unit']}'.toLowerCase() == 'ml',
      per100g: column(j['per100']),
      perServing: column(j['perServing']),
      unreadable: [
        for (final u in (j['unreadable'] as List?) ?? const []) ?_text(u),
      ],
    );
  }

  final bool isNutritionLabel;
  final String? productName;
  final String? brand;
  final String? servingDescription;
  final double? servingGrams;
  final double? netWeightGrams;

  /// The label is in ml (a drink). Pinggan counts 1 ml as 1 g.
  final bool inMl;
  final ScannedColumn? per100g;
  final ScannedColumn? perServing;
  final List<String> unreadable;

  /// Read at least one column with values in it.
  bool get hasValues =>
      (per100g?.hasValues ?? false) || (perServing?.hasValues ?? false);
}

/// What a scan puts into the Add From Label form: text for each box (keys as
/// in the form), the column, and kcal or kJ. Boxes it didn't read are left
/// out, so what's typed there stays.
class LabelFormFill {
  const LabelFormFill({
    required this.basis,
    required this.energyInKj,
    required this.fields,
    this.inMl = false,
    this.unreadable = const [],
  });

  final LabelBasis basis;
  final bool energyInKj;
  final Map<String, String> fields;
  final bool inMl;
  final List<String> unreadable;
}

/// The per 100 g column when the label prints it (more exact: serving values
/// are rounded), else the per serving one. The serving is kept either way.
LabelFormFill labelScanToForm(LabelScan scan) {
  final use100 = scan.per100g?.hasValues ?? false;
  final col = use100
      ? scan.per100g!
      : (scan.perServing ?? const ScannedColumn());
  final fields = <String, String>{};
  void put(String key, Object? value) {
    final text = switch (value) {
      final String s => s,
      final double d when d >= 0 => formatScanned(d),
      _ => null,
    };
    if (text != null && text.isNotEmpty) fields[key] = text;
  }

  put('name', scan.productName);
  put('brand', scan.brand);
  put('servingName', scan.servingDescription);
  // A serving of 0 can't be used to convert.
  if ((scan.servingGrams ?? 0) > 0) put('servingGrams', scan.servingGrams);
  put('energy', col.energy);
  put('protein', col.proteinG);
  put('carb', col.carbG);
  put('fat', col.fatG);
  put('sugar', col.sugarG);
  put('fibre', col.fibreG);
  put('sodium', col.sodium);
  // Pack size is left for the user: the form needs it together with the
  // price, which no label shows.

  return LabelFormFill(
    basis: use100 ? LabelBasis.per100g : LabelBasis.perServing,
    energyInKj: col.energyInKj,
    fields: fields,
    inMl: scan.inMl,
    unreadable: scan.unreadable,
  );
}

/// 12 → "12", 3.25 → "3.25", 0.1 + 0.2 → "0.3".
String formatScanned(double v) {
  final rounded = double.parse(v.toStringAsFixed(2));
  return rounded == rounded.roundToDouble()
      ? rounded.toInt().toString()
      : rounded.toString();
}

double? _num(Object? v) => switch (v) {
  final num n when n.isFinite => n.toDouble(),
  final String s => double.tryParse(s.trim().replaceAll(',', '.')),
  _ => null,
};

String? _text(Object? v) {
  if (v is! String) return null;
  final s = v.trim();
  return s.isEmpty || s.toLowerCase() == 'null' ? null : s;
}

/// Boxes the form needs that [fill] left empty, so the screen can mark
/// them "Not Read" until they're typed in. Optional boxes (sugar, brand)
/// aren't counted: many labels don't print them.
Set<String> missingAfterScan(LabelFormFill fill) => {
  'name',
  'energy',
  'protein',
  'carb',
  'fat',
  if (fill.basis == LabelBasis.perServing) 'servingGrams',
}.difference(fill.fields.keys.toSet());

/// Boxes to empty before [next] is filled in: ones the last scan filled
/// ([fromPhoto], which only keeps boxes not changed since) that [next]
/// didn't read. Otherwise the old scan's value stays behind without its
/// "From Photo" mark and looks typed.
Set<String> staleScanBoxes(Map<String, String> fromPhoto, LabelFormFill next) =>
    fromPhoto.keys.toSet().difference(next.fields.keys.toSet());
