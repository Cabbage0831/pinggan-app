import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart' show listEquals;
import 'package:material_ui/material_ui.dart';

/// Pinggan's mark: a plate seen from above with a dumbbell across it. Drawn
/// on Android's 108-unit adaptive-icon canvas (safe zone: the centre
/// 66-unit circle; the plate's radius is 27). The launcher icons
/// (`tool/make_app_icon_test.dart`) and the Welcome screen both draw it
/// from here, each with its own colours.
abstract final class BrandMark {
  /// The canvas size, in units.
  static const size = 108.0;

  /// The middle of the canvas a launcher shows.
  static const visible = 72.0;

  /// A diagonal gradient across the whole canvas.
  static void background(Canvas c, List<Color> colors) => c.drawRect(
    const Rect.fromLTWH(0, 0, size, size),
    Paint()
      ..shader = ui.Gradient.linear(
        Offset.zero,
        const Offset(size, size),
        colors,
      ),
  );

  /// The plate, its tinted well, and the dumbbell in [ink].
  static void foreground(
    Canvas c, {
    required Color plate,
    required Color well,
    required Color ink,
  }) {
    c.drawCircle(const Offset(54, 54), 27, Paint()..color = plate);
    c.drawCircle(const Offset(54, 54), 19, Paint()..color = well);
    _dumbbell(c, Paint()..color = ink);
  }

  /// One colour, read as a shape: the plate's rim as a ring, and the
  /// dumbbell solid inside it (Android 13's themed icons).
  static void monochrome(Canvas c, Color color) {
    final paint = Paint()..color = color;
    c.drawPath(
      Path()
        ..fillType = PathFillType.evenOdd
        ..addOval(Rect.fromCircle(center: const Offset(54, 54), radius: 27))
        ..addOval(Rect.fromCircle(center: const Offset(54, 54), radius: 21)),
      paint,
    );
    _dumbbell(c, paint);
  }

  static void _dumbbell(Canvas c, Paint p) {
    c.save();
    c.translate(54, 54);
    c.rotate(-math.pi / 4);
    c.drawRRect(
      RRect.fromLTRBR(-17, -2.2, 17, 2.2, const Radius.circular(2)),
      p,
    );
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
}

/// The mark as an app icon would show it: the [BrandMark.visible] middle,
/// with rounded corners.
class BrandMarkPainter extends CustomPainter {
  const BrandMarkPainter({
    required this.background,
    required this.plate,
    required this.well,
    required this.ink,
  });

  final List<Color> background;
  final Color plate;
  final Color well;
  final Color ink;

  @override
  void paint(Canvas canvas, Size size) {
    const units = BrandMark.visible;
    canvas
      ..save()
      ..scale(size.shortestSide / units)
      ..clipRRect(
        RRect.fromLTRBR(0, 0, units, units, const Radius.circular(units * .23)),
      )
      ..translate(-(BrandMark.size - units) / 2, -(BrandMark.size - units) / 2);
    BrandMark.background(canvas, background);
    BrandMark.foreground(canvas, plate: plate, well: well, ink: ink);
    canvas.restore();
  }

  @override
  bool shouldRepaint(BrandMarkPainter old) =>
      old.plate != plate ||
      old.well != well ||
      old.ink != ink ||
      !listEquals(old.background, background);
}
