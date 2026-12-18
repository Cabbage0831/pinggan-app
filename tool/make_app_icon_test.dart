// Draws Pinggan's launcher icon (a plate from above with a dumbbell across
// it) and writes every Android size. Run it after changing the art:
//
//   flutter test tool/make_app_icon_test.dart
//
// Writes, for the public app (src/main) and Pinggan Dev (src/dev, coral):
// - adaptive layers ic_launcher_background / _foreground / _monochrome
//   (108 dp, Android 8+; monochrome is Android 13's themed icons),
// - ic_launcher.png (48 dp) for older phones,
// - mipmap-anydpi-v26/ic_launcher.xml tying the layers together.
import 'dart:io';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// Background gradient per app: the brand teal; coral for Pinggan Dev.
const _variants = {
  'main': [Color(0xFF0E7466), Color(0xFF0A5A4F)],
  'dev': [Color(0xFFC2410C), Color(0xFF9A330A)],
};

/// The plate's well, and the dumbbell, take the background's colour.
const _well = {'main': Color(0xFFE3F1EE), 'dev': Color(0xFFFDEBE1)};

const _densities = {
  'mdpi': 1.0,
  'hdpi': 1.5,
  'xhdpi': 2.0,
  'xxhdpi': 3.0,
  'xxxhdpi': 4.0,
};

// ---- The art, on the 108-unit adaptive canvas (safe zone: the centre
// 66-unit circle; the plate's radius is 27). ----

void _background(Canvas c, List<Color> colors) => c.drawRect(
  const Rect.fromLTWH(0, 0, 108, 108),
  Paint()
    ..shader = ui.Gradient.linear(Offset.zero, const Offset(108, 108), colors),
);

void _dumbbell(Canvas c, Paint p) {
  c.save();
  c.translate(54, 54);
  c.rotate(-math.pi / 4);
  c.drawRRect(RRect.fromLTRBR(-17, -2.2, 17, 2.2, const Radius.circular(2)), p);
  for (final s in [-1.0, 1.0]) {
    c.drawRRect(
      RRect.fromLTRBR(
        s * 11 - 3,
        -9,
        s * 11 + 3,
        9,
        const Radius.circular(2.4),
      ),
      p,
    );
    c.drawRRect(
      RRect.fromLTRBR(
        s * 16 - 2,
        -5.5,
        s * 16 + 2,
        5.5,
        const Radius.circular(1.6),
      ),
      p,
    );
  }
  c.restore();
}

/// White plate, tinted well, dumbbell in the background colour.
void _foreground(Canvas c, Color well, Color ink) {
  c.drawCircle(const Offset(54, 54), 27, Paint()..color = Colors.white);
  c.drawCircle(const Offset(54, 54), 19, Paint()..color = well);
  _dumbbell(c, Paint()..color = ink);
}

/// One colour, read as a shape: the plate's rim as a ring, and the
/// dumbbell solid inside it.
void _monochrome(Canvas c) {
  final white = Paint()..color = Colors.white;
  c.drawPath(
    Path()
      ..fillType = PathFillType.evenOdd
      ..addOval(Rect.fromCircle(center: const Offset(54, 54), radius: 27))
      ..addOval(Rect.fromCircle(center: const Offset(54, 54), radius: 21)),
    white,
  );
  _dumbbell(c, white);
}

// ---- Output ----

/// Renders [art] (108 units) to a [px]-square PNG. [crop] shows only the
/// middle 72 units, as a launcher does; [corner] rounds the corners.
Future<List<int>> _png(
  int px,
  void Function(Canvas) art, {
  bool crop = false,
  double corner = 0,
}) async {
  final recorder = ui.PictureRecorder();
  final c = Canvas(recorder);
  final units = crop ? 72.0 : 108.0;
  c.scale(px / units);
  if (corner > 0) {
    c.clipRRect(
      RRect.fromLTRBR(0, 0, units, units, Radius.circular(units * corner)),
    );
  }
  if (crop) c.translate(-18, -18);
  art(c);
  final image = await recorder.endRecording().toImage(px, px);
  final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
  return bytes!.buffer.asUint8List();
}

const _adaptiveXml = '''<?xml version="1.0" encoding="utf-8"?>
<!-- Made by tool/make_app_icon_test.dart: run it rather than editing. -->
<adaptive-icon xmlns:android="http://schemas.android.com/apk/res/android">
    <background android:drawable="@mipmap/ic_launcher_background" />
    <foreground android:drawable="@mipmap/ic_launcher_foreground" />
    <monochrome android:drawable="@mipmap/ic_launcher_monochrome" />
</adaptive-icon>
''';

void main() {
  test('write the launcher icons', () async {
    final res = 'android/app/src';
    for (final MapEntry(key: variant, value: colors) in _variants.entries) {
      final ink = colors.first;
      final well = _well[variant]!;
      for (final MapEntry(key: name, value: scale) in _densities.entries) {
        final dir = Directory('$res/$variant/res/mipmap-$name')
          ..createSync(recursive: true);
        final layer = (108 * scale).round();
        final legacy = (48 * scale).round();
        File('${dir.path}/ic_launcher_background.png')
            .writeAsBytesSync(await _png(layer, (c) => _background(c, colors)));
        File(
          '${dir.path}/ic_launcher_foreground.png',
        ).writeAsBytesSync(await _png(layer, (c) => _foreground(c, well, ink)));
        File('${dir.path}/ic_launcher_monochrome.png')
            .writeAsBytesSync(await _png(layer, _monochrome));
        File('${dir.path}/ic_launcher.png').writeAsBytesSync(
          await _png(
            legacy,
            (c) {
              _background(c, colors);
              _foreground(c, well, ink);
            },
            crop: true,
            corner: 0.23,
          ),
        );
      }
      final any = Directory('$res/$variant/res/mipmap-anydpi-v26')
        ..createSync(recursive: true);
      File('${any.path}/ic_launcher.xml').writeAsStringSync(_adaptiveXml);
    }
  });
}
