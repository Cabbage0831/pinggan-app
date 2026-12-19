import 'package:material_ui/material_ui.dart';

import '../../theme/app_theme.dart';

/// The outline of a shop receipt: a square top and a torn, zig-zag bottom
/// edge. Pinggan's signature, kept to three places (Today's Day Receipt,
/// the plan's Week Receipt and the shopping list) so it stays special.
class ReceiptBorder extends ShapeBorder {
  const ReceiptBorder({
    this.side = BorderSide.none,
    this.toothWidth = 12,
    this.toothDepth = 6,
  });

  final BorderSide side;

  /// About how wide each tooth is; the count is rounded so the teeth fill
  /// the width exactly.
  final double toothWidth;
  final double toothDepth;

  @override
  EdgeInsetsGeometry get dimensions =>
      EdgeInsets.only(bottom: toothDepth) + EdgeInsets.all(side.width);

  @override
  Path getOuterPath(Rect rect, {TextDirection? textDirection}) {
    // Scaled to nothing (or a rect with no width): one tooth, not a
    // division by zero.
    final n = toothWidth > 0 && rect.width > 0
        ? (rect.width / toothWidth).round().clamp(1, 1000)
        : 1;
    final w = rect.width / n;
    final path = Path()
      ..moveTo(rect.left, rect.top)
      ..lineTo(rect.right, rect.top)
      ..lineTo(rect.right, rect.bottom - toothDepth);
    for (var i = 0; i < n; i++) {
      path
        ..lineTo(rect.right - (i + 0.5) * w, rect.bottom)
        ..lineTo(rect.right - (i + 1) * w, rect.bottom - toothDepth);
    }
    return path..close();
  }

  @override
  Path getInnerPath(Rect rect, {TextDirection? textDirection}) =>
      getOuterPath(rect.deflate(side.width), textDirection: textDirection);

  @override
  void paint(Canvas canvas, Rect rect, {TextDirection? textDirection}) {
    if (side.style == BorderStyle.none) return;
    canvas.drawPath(
      getOuterPath(rect.deflate(side.width / 2)),
      side.toPaint()..strokeJoin = StrokeJoin.miter,
    );
  }

  @override
  ShapeBorder scale(double t) => ReceiptBorder(
    side: side.scale(t),
    toothWidth: toothWidth * t,
    toothDepth: toothDepth * t,
  );

  // Equal borders let a rebuild skip repainting the card.
  @override
  bool operator ==(Object other) =>
      other is ReceiptBorder &&
      other.side == side &&
      other.toothWidth == toothWidth &&
      other.toothDepth == toothDepth;

  @override
  int get hashCode => Object.hash(side, toothWidth, toothDepth);
}

/// A card printed on receipt paper, with the torn bottom edge.
class ReceiptCard extends StatelessWidget {
  const ReceiptCard({super.key, required this.children, this.gap = 14});
  final List<Widget> children;
  final double gap;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: ShapeDecoration(
      color: context.colors.receipt,
      shape: ReceiptBorder(side: BorderSide(color: context.colors.border)),
    ),
    // Taps inside draw their ripple on this, above the paper; without it
    // they'd draw on the page underneath, hidden by the paper.
    child: Material(
      type: MaterialType.transparency,
      child: Padding(
        // The bottom clears the teeth.
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 22),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: gap,
          children: children,
        ),
      ),
    ),
  );
}

/// The dashed line a till prints above the totals.
class DashedRule extends StatelessWidget {
  const DashedRule({super.key});

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: SizedBox(
      height: 1,
      width: double.infinity,
      child: CustomPaint(painter: _DashPainter(context.colors.textMuted)),
    ),
  );
}

class _DashPainter extends CustomPainter {
  _DashPainter(this.color);
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color.withValues(alpha: 0.6)
      ..strokeWidth = 1;
    for (var x = 0.0; x < size.width; x += 7) {
      canvas.drawLine(
        Offset(x, 0.5),
        Offset((x + 4).clamp(0, size.width), 0.5),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(_DashPainter old) => old.color != color;
}

/// One line of a receipt: a label on the left, its amount on the right in
/// tabular figures. When large text leaves no room for both, the amount
/// drops under the label rather than either being cut off.
class ReceiptLine extends StatelessWidget {
  const ReceiptLine(
    this.label,
    this.value, {
    super.key,
    this.bold = false,
    this.semanticsLabel,
  });
  final String label;
  final String value;
  final bool bold;
  final String? semanticsLabel;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final style = bold
        ? text.titleMedium?.copyWith(fontWeight: FontWeight.w700)
        : text.bodyMedium;
    return Semantics(
      label: semanticsLabel ?? '$label, $value',
      excludeSemantics: true,
      child: SizedBox(
        width: double.infinity,
        child: Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 8,
          children: [
            Text(
              label,
              style: bold
                  ? style
                  : style?.copyWith(color: context.colors.textMuted),
            ),
            Text(value, style: style?.copyWith(fontWeight: FontWeight.w700)),
          ],
        ),
      ),
    );
  }
}
