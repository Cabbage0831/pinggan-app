import 'dart:math' as math;

import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/enums.dart';
import '../../theme/app_theme.dart';

final _thousands = NumberFormat.decimalPattern('en');

/// 2450 -> "2,450".
String groupDigits(num n) => _thousands.format(n);

/// "Cut · −0.5 kg/week", as on the Today badge.
String goalLabel(GoalType type, double rateKgPerWeek) {
  String rate(String sign) => '$sign${_trim(rateKgPerWeek)} kg/week';
  return switch (type) {
    GoalType.maintain => 'Maintain',
    GoalType.cut => 'Cut · ${rate('−')}',
    GoalType.recomp => 'Recomp · ${rate('−')}',
    GoalType.bulk => 'Bulk · ${rate('+')}',
  };
}

String _trim(double v) => v == v.roundToDouble() ? v.toStringAsFixed(0) : '$v';

String slotName(MealSlot slot) => switch (slot) {
  MealSlot.breakfast => 'Breakfast',
  MealSlot.lunch => 'Lunch',
  MealSlot.dinner => 'Dinner',
  MealSlot.snack => 'Snack',
  MealSlot.preWorkout => 'Pre-workout',
  MealSlot.postWorkout => 'Post-workout',
};

/// Grams shown to 0.1 g under 10 g, else whole (NFR-ACC-2 rounding).
String grams(num g) => g < 10 && g != g.roundToDouble()
    ? '${g.toStringAsFixed(1)} g'
    : '${g.round()} g';

/// Whole kilocalories with thousands separators.
String kcal(num k) => '${groupDigits(k.round())} kcal';

/// 2.8 -> "RM 2.80".
String rm(num v) => 'RM ${NumberFormat('#,##0.00', 'en').format(v)}';

/// '2026-11-12' -> "12 Nov".
String shortDate(String isoDate) =>
    DateFormat('d MMM').format(DateTime.parse(isoDate));

/// Where a price came from (FR-COST-4), e.g. "District median, Petaling".
String priceLevelName(PriceLevel level, {String? area}) => switch (level) {
  PriceLevel.personal => 'Your price',
  PriceLevel.receipt => 'Your receipt',
  PriceLevel.premise => area ?? 'Your shop',
  PriceLevel.nearbyShop => 'Nearest shop${area == null ? '' : ', $area'}',
  PriceLevel.district => 'District median${area == null ? '' : ', $area'}',
  PriceLevel.state => 'State median${area == null ? '' : ', $area'}',
  PriceLevel.national => 'National median',
  PriceLevel.mealPrice => 'Price paid',
};

/// True for prices that come from DOSM PriceCatcher.
bool isPriceCatcher(PriceLevel level) => switch (level) {
  PriceLevel.premise ||
  PriceLevel.nearbyShop ||
  PriceLevel.district ||
  PriceLevel.state ||
  PriceLevel.national => true,
  _ => false,
};

/// FR-COST-4: shown with every PriceCatcher price.
const priceCatcherCredit = 'Source: DOSM PriceCatcher';

/// A barcode in a camera frame. Material has no barcode icon, so it comes
/// from the cupertino_icons font the app already ships.
const barcodeIcon = IconData(
  0xf587,
  fontFamily: 'CupertinoIcons',
  fontPackage: 'cupertino_icons',
);

/// White rounded card with the design's border and padding.
class SectionCard extends StatelessWidget {
  const SectionCard({
    super.key,
    required this.children,
    this.dark = false,
    this.accent = false,
    this.gap = 16,
  });
  final List<Widget> children;
  final bool dark;

  /// A bold card in the tab's colour (a gradient), for white text: the
  /// headline card of a page, like Workout's session card.
  final bool accent;
  final double gap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: accent
            ? null
            : dark
            ? context.colors.highlight
            : context.colors.surface,
        gradient: accent ? accentCardGradient(scheme) : null,
        border: accent
            ? null
            : Border.all(
                color: dark
                    ? context.colors.highlightBorder
                    : context.colors.border,
              ),
        borderRadius: BorderRadius.circular(AppRadii.card),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: gap,
        children: children,
      ),
    );
  }
}

/// A card's title with a small icon chip in the tab's colour:
/// "(◔) Today's Macros". [trailing] sits at the right (an average, a count).
class CardTitle extends StatelessWidget {
  const CardTitle(this.icon, this.text, {super.key, this.trailing})
    : glyph = null;

  /// With a drawn glyph instead of a Material icon; [glyph] gets the
  /// chip's colour and size, as an icon would.
  const CardTitle.glyph(this.glyph, this.text, {super.key, this.trailing})
    : icon = null;

  final IconData? icon;
  final Widget Function(Color color, double size)? glyph;
  final String text;
  final Widget? trailing;

  /// From this text size up, [trailing] moves under the title: side by
  /// side, the title would be squeezed until it broke mid-word.
  static const _stackFromScale = 1.5;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final stack =
        trailing != null &&
        MediaQuery.textScalerOf(context).scale(1) >= _stackFromScale;
    final row = Row(
      children: [
        Container(
          width: 28,
          height: 28,
          decoration: BoxDecoration(
            color: scheme.primaryContainer,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Center(
            child:
                glyph?.call(scheme.primary, 17) ??
                Icon(icon, size: 17, color: scheme.primary),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Text(text, style: Theme.of(context).textTheme.titleMedium),
        ),
        if (!stack) ?trailing,
      ],
    );
    if (!stack) return row;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 4,
      children: [
        row,
        // Lined up with the title, past the 28 dp chip and its 10 dp gap.
        Padding(padding: const EdgeInsets.only(left: 38), child: trailing),
      ],
    );
  }
}

/// A plate seen from the side with three wisps of steam: a serving of
/// food. Drawn on a 24-unit grid like a Material icon, in [color].
class SteamingPlateIcon extends StatelessWidget {
  const SteamingPlateIcon({super.key, required this.color, this.size = 24});
  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) => SizedBox.square(
    dimension: size,
    child: CustomPaint(painter: _SteamingPlatePainter(color)),
  );
}

class _SteamingPlatePainter extends CustomPainter {
  _SteamingPlatePainter(this.color);
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 24, size.height / 24);
    final fill = Paint()..color = color;

    // The rim: a flat bar, slightly wider than the bowl.
    canvas.drawRRect(
      RRect.fromLTRBR(1.5, 12.2, 22.5, 13.8, const Radius.circular(0.8)),
      fill,
    );
    // The shallow bowl under it (overlapping the rim, so no seam shows),
    // and its foot.
    canvas.drawPath(
      Path()
        ..moveTo(3, 13.3)
        ..lineTo(3.2, 13.8)
        ..quadraticBezierTo(4.5, 18, 8.5, 18.2)
        ..lineTo(15.5, 18.2)
        ..quadraticBezierTo(19.5, 18, 20.8, 13.8)
        ..lineTo(21, 13.3)
        ..close(),
      fill,
    );
    canvas.drawRRect(
      RRect.fromLTRBR(9, 18.6, 15, 20, const Radius.circular(0.7)),
      fill,
    );

    // Three wisps of steam.
    final steam = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6
      ..strokeCap = StrokeCap.round;
    for (final x in [8.0, 12.0, 16.0]) {
      canvas.drawPath(
        Path()
          ..moveTo(x, 10.2)
          ..cubicTo(x - 1.6, 9, x + 1.6, 7.4, x, 6.2)
          ..cubicTo(x - 1.4, 5.2, x + 1.2, 4, x, 3),
        steam,
      );
    }
  }

  @override
  bool shouldRepaint(_SteamingPlatePainter old) => old.color != color;
}

/// A kitchen scale with a round dial: food weighed per 100 g. Outlined,
/// on a 24-unit grid like a Material icon, in [color].
class KitchenScaleIcon extends StatelessWidget {
  const KitchenScaleIcon({super.key, required this.color, this.size = 24});
  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) => SizedBox.square(
    dimension: size,
    child: CustomPaint(painter: _KitchenScalePainter(color)),
  );
}

class _KitchenScalePainter extends CustomPainter {
  _KitchenScalePainter(this.color);
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 24, size.height / 24);
    final line = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    // The tray on top, and the neck holding it.
    canvas.drawRRect(
      RRect.fromLTRBR(4, 2, 20, 4.2, const Radius.circular(1.1)),
      line,
    );
    canvas.drawLine(const Offset(10.5, 4.2), const Offset(10.5, 6.4), line);
    canvas.drawLine(const Offset(13.5, 4.2), const Offset(13.5, 6.4), line);

    // The body: narrower at the top, rounded corners.
    canvas.drawPath(
      Path()
        ..moveTo(7.4, 6.4)
        ..lineTo(16.6, 6.4)
        ..quadraticBezierTo(18.1, 6.4, 18.4, 7.9)
        ..lineTo(20.4, 19.6)
        ..quadraticBezierTo(20.7, 21.5, 18.8, 21.5)
        ..lineTo(5.2, 21.5)
        ..quadraticBezierTo(3.3, 21.5, 3.6, 19.6)
        ..lineTo(5.6, 7.9)
        ..quadraticBezierTo(5.9, 6.4, 7.4, 6.4)
        ..close(),
      line,
    );

    // The dial: a ring, tick marks, and the needle.
    const c = Offset(12, 14);
    canvas.drawCircle(c, 4.6, line);
    final tick = Paint()
      ..color = color
      ..strokeWidth = 0.9
      ..strokeCap = StrokeCap.round;
    for (var i = 0; i < 8; i++) {
      final a = i * math.pi / 4;
      final d = Offset(math.sin(a), -math.cos(a));
      canvas.drawLine(c + d * 3.1, c + d * 3.7, tick);
    }
    const needle = -0.75; // radians from 12 o'clock
    canvas.drawLine(
      c,
      c + Offset(math.sin(needle), -math.cos(needle)) * 3,
      line..strokeWidth = 1.3,
    );
    canvas.drawCircle(c, 0.9, Paint()..color = color);
  }

  @override
  bool shouldRepaint(_KitchenScalePainter old) => old.color != color;
}

/// A tab page: its header on a band tinted in the tab's colour that runs
/// up under the status bar and fades into the background, then [children]
/// with the usual 16 dp margins.
class TabPage extends StatefulWidget {
  const TabPage({
    super.key,
    required this.header,
    required this.children,
    this.shown = true,
  });
  final Widget header;
  final List<Widget> children;

  /// Whether the tab is the one on screen. Tabs are built at start-up, off
  /// screen; rebuilding the content when the tab is shown makes its bars
  /// and rings fill up where you can see them (see [AnimatedFill]).
  final bool shown;

  @override
  State<TabPage> createState() => _TabPageState();
}

class _TabPageState extends State<TabPage> {
  /// Goes up when the tab is shown, not when it's left: the tab being left
  /// is still sliding out, and its bars and rings must not start over.
  int _visit = 0;

  @override
  void didUpdateWidget(TabPage old) {
    super.didUpdateWidget(old);
    if (widget.shown && !old.shown) _visit++;
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.only(bottom: 24),
      children: [
        TabHeaderBand(
          padding: const EdgeInsets.fromLTRB(16, 24, 16, 14),
          child: widget.header,
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Column(
            key: ValueKey(_visit),
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: widget.children,
          ),
        ),
      ],
    );
  }
}

/// The tinted band behind a tab's header: the tab's soft colour at the top,
/// running up under the status bar, fading into the background. [padding]
/// is inside the band, below the status bar; [safeTop] false when the page
/// already sits below it (a pushed screen with a back button).
class TabHeaderBand extends StatelessWidget {
  const TabHeaderBand({
    super.key,
    required this.child,
    this.padding = EdgeInsets.zero,
    this.safeTop = true,
  });
  final Widget child;
  final EdgeInsets padding;
  final bool safeTop;

  @override
  Widget build(BuildContext context) {
    final top = safeTop ? MediaQuery.paddingOf(context).top : 0.0;
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Theme.of(context).colorScheme.primaryContainer,
            context.colors.background,
          ],
        ),
      ),
      child: Padding(
        padding: padding + EdgeInsets.only(top: top),
        child: child,
      ),
    );
  }
}

/// Asks before something that can't be undone: [title], [body], Cancel
/// and a red [action] button. True if confirmed.
Future<bool> confirmDanger(
  BuildContext context, {
  required String title,
  required String body,
  String action = 'Delete',
}) async =>
    await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: Text(body),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: context.colors.danger,
              foregroundColor: context.colors.onDanger,
            ),
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(action),
          ),
        ],
      ),
    ) ??
    false;

/// The white bar pinned to the bottom with the screen's main button.
class BottomAction extends StatelessWidget {
  const BottomAction({super.key, required this.label, required this.onPressed});
  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: context.colors.surface,
        border: Border(top: BorderSide(color: context.colors.border)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
          child: FilledButton(onPressed: onPressed, child: Text(label)),
        ),
      ),
    );
  }
}

/// A labelled progress bar: "Protein   128 / 160 g".
class MacroBar extends StatelessWidget {
  const MacroBar({
    super.key,
    required this.label,
    required this.eaten,
    required this.target,
    required this.color,
    this.unit = 'g',
    this.showLeft = false,
  });
  final String label;
  final num eaten;
  final num target;
  final Color color;
  final String unit;

  /// Also say how much is left under target ("60 g left"), for a day
  /// still being eaten.
  final bool showLeft;

  /// How far past [target] [eaten] is, or 0 when it isn't.
  static num overBy(num eaten, num target) =>
      target > 0 && eaten > target ? eaten - target : 0;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final over = overBy(eaten, target);
    final amount = '${groupDigits(eaten)} / ${groupDigits(target)} $unit';
    return Semantics(
      label:
          '$label, ${groupDigits(eaten)} of ${groupDigits(target)} '
          '${_spoken(unit)}'
          '${over > 0 ? ', ${groupDigits(over)} over' : ''}',
      excludeSemantics: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 5,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              // Label and amount each get up to half the row, so large text never
              // overflows; the gap between them takes what is left.
              // Over target is said in words as well as drawn, so it
              // doesn't depend on seeing the stripes.
              Flexible(
                child: Text.rich(
                  TextSpan(
                    text: label,
                    children: [
                      if (over > 0)
                        TextSpan(
                          // No-break spaces keep each phrase on one line when it wraps.
                          text: '  +${groupDigits(over)}\u00A0$unit\u00A0Over',
                          style: text.bodySmall?.copyWith(
                            color: context.colors.text,
                            fontWeight: FontWeight.w700,
                          ),
                        )
                      else if (showLeft && target > eaten)
                        TextSpan(
                          text:
                              '  ${groupDigits(target - eaten)}\u00A0$unit\u00A0left',
                          style: text.bodySmall,
                        ),
                    ],
                  ),
                  // No line limit: under large text "+22 g Over" wraps
                  // rather than being cut to "+22 g O…".
                  style: text.labelMedium,
                ),
              ),
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  amount,
                  textAlign: TextAlign.right,
                  style: over > 0
                      ? text.bodySmall?.copyWith(
                          color: context.colors.text,
                          fontWeight: FontWeight.w600,
                        )
                      : text.bodySmall,
                ),
              ),
            ],
          ),
          FillBar(
            value: target == 0 ? 0 : (eaten / target).toDouble(),
            color: color,
            striped: over > 0,
          ),
        ],
      ),
    );
  }

  static String _spoken(String unit) => switch (unit) {
    'g' => 'grams',
    'kcal' => 'calories',
    _ => unit,
  };
}

/// How long every bar and ring takes to fill.
const fillDuration = AppMotion.fill;
const fillCurve = AppMotion.standard;

/// Animates a 0–1 fill: up from empty when first shown, then gliding to
/// each new value. Every bar and ring in the app uses it.
class AnimatedFill extends StatelessWidget {
  const AnimatedFill({super.key, required this.value, required this.builder});
  final double value;
  final Widget Function(BuildContext context, double value) builder;

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
    tween: Tween(begin: 0, end: value.clamp(0, 1).toDouble()),
    // No glide when the phone asks for less motion.
    duration: AppMotion.of(context, fillDuration),
    curve: fillCurve,
    builder: (context, v, _) => builder(context, v),
  );
}

/// A rounded progress bar that fills up (see [AnimatedFill]).
class FillBar extends StatelessWidget {
  const FillBar({
    super.key,
    required this.value,
    required this.color,
    this.height = 8,
    this.striped = false,
    this.band,
  });
  final double value;
  final Color color;
  final double height;

  /// Diagonal stripes over the fill: past the target, or outside a range.
  /// A pattern, so the state doesn't rely on colour alone.
  final bool striped;

  /// A target zone, as 0–1 shares of the track, shaded darker under the
  /// fill (e.g. 10–20 sets a week).
  final ({double start, double end})? band;

  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.circular(height / 2),
    child: AnimatedFill(
      value: value,
      builder: (_, v) {
        final zone = band;
        final bar = LinearProgressIndicator(
          value: v,
          minHeight: height,
          color: color,
          // With a band, the track is drawn underneath instead.
          backgroundColor: zone == null
              ? context.colors.barTrack
              : Colors.transparent,
        );
        if (!striped && zone == null) return bar;
        return Stack(
          children: [
            if (zone != null)
              Positioned.fill(
                child: CustomPaint(
                  painter: _BandPainter(
                    track: context.colors.barTrack,
                    band: context.colors.bandTrack,
                    start: zone.start.clamp(0, 1).toDouble(),
                    end: zone.end.clamp(0, 1).toDouble(),
                  ),
                ),
              ),
            bar,
            if (striped)
              Positioned.fill(
                child: FractionallySizedBox(
                  alignment: Alignment.centerLeft,
                  widthFactor: v,
                  child: CustomPaint(
                    painter: _StripesPainter(context.colors.surface),
                  ),
                ),
              ),
          ],
        );
      },
    ),
  );
}

/// The track of a [FillBar] with a band, drawn under the fill: plain
/// [track] with the [start]–[end] share shaded [band].
class _BandPainter extends CustomPainter {
  _BandPainter({
    required this.track,
    required this.band,
    required this.start,
    required this.end,
  });
  final Color track;
  final Color band;
  final double start;
  final double end;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(Offset.zero & size, Paint()..color = track);
    if (end <= start) return;
    canvas.drawRect(
      Rect.fromLTRB(size.width * start, 0, size.width * end, size.height),
      Paint()..color = band,
    );
  }

  @override
  bool shouldRepaint(_BandPainter old) =>
      old.track != track ||
      old.band != band ||
      old.start != start ||
      old.end != end;
}

/// A calorie-style ring that fills from the top, clockwise. Past full it
/// stays full and, like [FillBar], can be [striped] so "over" doesn't
/// depend on colour alone.
class FillRing extends StatelessWidget {
  const FillRing({
    super.key,
    required this.value,
    required this.color,
    this.strokeWidth = 12,
    this.striped = false,
    this.track,
  });
  final double value;
  final Color color;
  final double strokeWidth;
  final bool striped;

  /// The unfilled part; the brand's soft shade when null.
  final Color? track;

  @override
  Widget build(BuildContext context) => AnimatedFill(
    value: value,
    builder: (_, v) => Stack(
      fit: StackFit.expand,
      children: [
        CircularProgressIndicator(
          value: v,
          strokeWidth: strokeWidth,
          strokeCap: StrokeCap.round,
          color: color,
          backgroundColor: track ?? context.colors.brandSoft,
        ),
        if (striped)
          CustomPaint(
            painter: _StripesPainter(
              context.colors.surface,
              ring: (sweep: v.clamp(0.0, 1.0), width: strokeWidth),
            ),
          ),
      ],
    ),
  );
}

/// Thin diagonal lines in [color], 6 dp apart.
/// With [ring], only the filled part of a ring of that stroke width is
/// covered, from the top, clockwise.
class _StripesPainter extends CustomPainter {
  _StripesPainter(this.color, {this.ring});
  final Color color;
  final ({double sweep, double width})? ring;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color.withValues(alpha: 0.55)
      ..strokeWidth = 2;
    if (ring == null) canvas.clipRect(Offset.zero & size);
    if (ring case (:final sweep, :final width)) {
      // CircularProgressIndicator centres its stroke on the box's edge
      // circle, so the band runs half a stroke either side of it.
      final box = Offset.zero & size;
      final outer = box.inflate(width / 2);
      final band = Path()
        ..fillType = PathFillType.evenOdd
        ..addOval(outer)
        ..addOval(box.deflate(width / 2));
      canvas.clipPath(band);
      if (sweep < 1) {
        canvas.clipPath(
          Path()
            ..moveTo(box.center.dx, box.center.dy)
            ..arcTo(outer, -math.pi / 2, sweep * 2 * math.pi, false)
            ..close(),
        );
      }
    }
    // A ring's band reaches past the box, so the lines do too.
    final pad = ring?.width ?? 0;
    final h = size.height + 2 * pad;
    for (var x = -pad - h; x < size.width + pad; x += 6) {
      canvas.drawLine(Offset(x, size.height + pad), Offset(x + h, -pad), paint);
    }
  }

  @override
  bool shouldRepaint(_StripesPainter old) =>
      old.color != color || old.ring != ring;
}

/// A title, an optional line under it and a switch, for cards (a
/// SwitchListTile's ink would be hidden by the card's colour).
class SwitchRow extends StatelessWidget {
  const SwitchRow({
    super.key,
    required this.title,
    this.subtitle,
    required this.value,
    required this.onChanged,
    this.padding = EdgeInsets.zero,
  });
  final String title;
  final String? subtitle;
  final bool value;
  final ValueChanged<bool>? onChanged;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return MergeSemantics(
      child: Padding(
        padding: padding,
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: text.bodyLarge),
                  if (subtitle != null) Text(subtitle!, style: text.bodySmall),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Switch(value: value, onChanged: onChanged),
          ],
        ),
      ),
    );
  }
}

/// A small tag under a name or a box: "My Food", "Good Value", "From
/// Photo". It has text (and maybe an icon), so it never relies on colour
/// alone.
class TagPill extends StatelessWidget {
  const TagPill({
    super.key,
    required this.label,
    required this.background,
    required this.foreground,
    this.icon,
    this.semanticsLabel,
    this.iconOnly = false,
  });
  final String label;
  final String? semanticsLabel;
  final Color background;
  final Color foreground;
  final IconData? icon;

  /// Just the [icon], for a box too narrow for words. [label] becomes its
  /// tooltip, and screen readers still hear the words.
  final bool iconOnly;

  @override
  Widget build(BuildContext context) {
    if (iconOnly && icon != null) {
      return Tooltip(
        message: label,
        excludeFromSemantics: true,
        child: Semantics(
          label: semanticsLabel ?? label,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
            decoration: BoxDecoration(
              color: background,
              borderRadius: BorderRadius.circular(6),
            ),
            child: Icon(
              icon,
              size: MediaQuery.textScalerOf(context).scale(15),
              color: foreground,
            ),
          ),
        ),
      );
    }
    final style = Theme.of(context).textTheme.labelSmall
        ?.copyWith(color: foreground, fontWeight: FontWeight.w600);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: 3,
        children: [
          if (icon case final i?)
            ExcludeSemantics(
              child: Icon(
                i,
                size: MediaQuery.textScalerOf(context).scale(13),
                color: foreground,
              ),
            ),
          // Cut short rather than overflow in a narrow box (three number
          // boxes in a row, or large text).
          Flexible(
            child: Text(
              label,
              style: style,
              semanticsLabel: semanticsLabel,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}

/// A place on a list, "1", in a small circle in the tab's colour
/// (Progress, the shopping list). Drawn with a number, not a medal emoji,
/// so it looks the same on every phone.
class RankBadge extends StatelessWidget {
  const RankBadge(this.place, {super.key});
  final int place;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      width: 26,
      height: 26,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: place == 1 ? scheme.primary : scheme.primaryContainer,
        shape: BoxShape.circle,
      ),
      child: Text(
        '$place',
        style: Theme.of(context).textTheme.labelMedium?.copyWith(
          color: place == 1 ? scheme.onPrimary : scheme.primary,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}
