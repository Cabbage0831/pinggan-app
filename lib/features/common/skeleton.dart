import 'package:material_ui/material_ui.dart';

import '../../theme/app_theme.dart';
import 'widgets.dart';

/// A card of grey bars where content is about to appear, e.g. the label
/// form while Gemini reads the photo. The bars pulse gently every 1.5 s,
/// and stay still when the phone asks for reduced motion. Screen readers
/// hear [semanticsLabel] once instead of the bars.
class SkeletonCard extends StatefulWidget {
  const SkeletonCard({super.key, required this.semanticsLabel, this.rows = 3});

  final String semanticsLabel;

  /// Rows of boxes under the title bar.
  final int rows;

  @override
  State<SkeletonCard> createState() => _SkeletonCardState();
}

class _SkeletonCardState extends State<SkeletonCard>
    with SingleTickerProviderStateMixin {
  late final _pulse = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 750),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Checked here, not in initState: the setting can change while the
    // card is up.
    if (MediaQuery.disableAnimationsOf(context)) {
      _pulse
        ..stop()
        ..value = 1;
    } else if (!_pulse.isAnimating) {
      _pulse.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bar = context.colors.segmentTrack;
    Widget box(double height, {double? width}) => Container(
      height: height,
      width: width,
      decoration: BoxDecoration(
        color: bar,
        borderRadius: BorderRadius.circular(AppRadii.input),
      ),
    );
    return Semantics(
      label: widget.semanticsLabel,
      excludeSemantics: true,
      child: FadeTransition(
        // 0.45 → 1 and back: a soft pulse, not a flash.
        opacity: Tween<double>(begin: 0.45, end: 1).animate(_pulse),
        child: SectionCard(
          gap: 14,
          children: [
            box(18, width: 140),
            for (var i = 0; i < widget.rows; i++) box(48),
          ],
        ),
      ),
    );
  }
}
