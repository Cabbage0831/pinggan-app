import 'package:material_ui/material_ui.dart';

import '../../theme/app_theme.dart';
import 'count_up.dart';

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
  }) : amount = null,
       format = null;

  /// A line whose [amount] counts to each new value (see [CountUp]): for
  /// the receipt's few headline totals.
  ReceiptLine.counting(
    this.label, {
    super.key,
    required double this.amount,
    required String Function(double) this.format,
    this.bold = false,
    this.semanticsLabel,
  }) : value = format(amount);

  final String label;
  final String value;
  final bool bold;
  final String? semanticsLabel;
  final double? amount;
  final String Function(double)? format;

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
            switch ((amount, format)) {
              (final a?, final f?) => CountUp(
                value: a,
                format: f,
                style: style?.copyWith(fontWeight: FontWeight.w700),
              ),
              _ => Text(
                value,
                style: style?.copyWith(fontWeight: FontWeight.w700),
              ),
            },
          ],
        ),
      ),
    );
  }
}

/// The app's one celebration (item 18, §2.4): while [play] is set,
/// [child] (a receipt) slides down out of the till's slot at its top edge,
/// then a rubber [stamp] lands on it and [onStamp] runs. Put the buzz there,
/// so you feel the stamp, not the tap, and clear [play] there, so it plays
/// once even if the receipt is rebuilt (or scrolled away and back) while
/// it prints. The stamp stays while [printed]. Nothing moves when motion is
/// reduced: the stamp is simply there.
class ReceiptPrint extends StatefulWidget {
  const ReceiptPrint({
    super.key,
    required this.printed,
    required this.play,
    required this.stamp,
    required this.child,
    this.onStamp,
  });

  final bool printed;
  final bool play;
  final String stamp;
  final Widget child;
  final VoidCallback? onStamp;

  @override
  State<ReceiptPrint> createState() => _ReceiptPrintState();
}

class _ReceiptPrintState extends State<ReceiptPrint>
    with SingleTickerProviderStateMixin {
  /// The share of the whole print that's the slide; the stamp is the rest.
  static const _slideShare = 0.75;

  late final _print = AnimationController(
    vsync: this,
    duration: AppMotion.receiptPrint + AppMotion.fast,
    value: widget.printed && !widget.play ? 1 : 0,
  )..addListener(_stampWhenDue);
  late final _slide = CurvedAnimation(
    parent: _print,
    curve: const Interval(0, _slideShare, curve: AppMotion.standard),
  );
  late final _stampIn = CurvedAnimation(
    parent: _print,
    curve: const Interval(_slideShare, 1, curve: AppMotion.standard),
  );
  late final _stampScale = Tween<double>(begin: 1.15, end: 1).animate(_stampIn);
  bool _stamped = false;
  bool _mounted = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Here, not initState: whether motion is reduced comes from context.
    if (_mounted) return;
    _mounted = true;
    if (widget.play) _play();
  }

  @override
  void didUpdateWidget(ReceiptPrint old) {
    super.didUpdateWidget(old);
    if (widget.play && !old.play) _play();
  }

  void _play() {
    _stamped = false;
    if (AppMotion.reduced(context)) {
      _print.value = 1;
    } else {
      _print.forward(from: 0);
    }
  }

  void _stampWhenDue() {
    if (_stamped || _print.value < _slideShare || !widget.printed) return;
    _stamped = true;
    widget.onStamp?.call();
  }

  @override
  void dispose() {
    _slide.dispose();
    _stampIn.dispose();
    _print.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.printed) return widget.child;
    final text = Theme.of(context).textTheme;
    final ink = Theme.of(context).colorScheme.primary;
    return Stack(
      children: [
        // Clipped to its own box, so it rises out of a slot without
        // pushing the rest of the screen around.
        ClipRect(
          child: AnimatedBuilder(
            animation: _slide,
            builder: (context, child) => FractionalTranslation(
              translation: Offset(0, _slide.value - 1),
              child: child,
            ),
            child: widget.child,
          ),
        ),
        Positioned(
          top: 14,
          right: 14,
          // Decoration: the snackbar says "Saved" to screen readers. Kept at
          // its normal size with large text, like an icon, so it never grows
          // over the receipt's title.
          child: ExcludeSemantics(
            child: FadeTransition(
              opacity: _stampIn,
              child: ScaleTransition(
                scale: _stampScale,
                child: Transform.rotate(
                  angle: -0.14,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      border: Border.all(color: ink, width: 2),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      child: Text(
                        widget.stamp,
                        textScaler: TextScaler.noScaling,
                        style: text.labelLarge?.copyWith(
                          color: ink,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 2,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
