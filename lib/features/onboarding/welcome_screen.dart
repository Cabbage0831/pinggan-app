import 'package:material_ui/material_ui.dart';

import '../../theme/app_theme.dart';
import '../../theme/brand_mark.dart';
import '../common/receipt.dart';
import 'about_you_screen.dart';
import 'restore_sheet.dart';

/// The first screen on a new install (and after Delete All Data): what
/// Pinggan is for, shown with a sample receipt, then Get Started or
/// restore a backup.
class WelcomeScreen extends StatefulWidget {
  const WelcomeScreen({super.key});

  @override
  State<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends State<WelcomeScreen> {
  /// The sample receipt prints once, when the screen first shows. Cleared
  /// on the stamp without setState: nothing on screen changes, and under
  /// reduced motion the stamp lands while the receipt is still being
  /// built, where setState isn't allowed (BUG-048).
  bool _print = true;

  /// A made-up day: what each food cost and its protein.
  static const _sampleDay = [
    ('Nasi Lemak Ayam', 7.00, 28),
    ('2 Eggs', 1.00, 12),
    ('Chicken Breast 200 g', 4.20, 62),
    ('Tempeh 100 g', 1.50, 19),
  ];

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final colors = context.colors;
    final scheme = Theme.of(context).colorScheme;
    final spent = _sampleDay.fold(0.0, (s, f) => s + f.$2);
    final protein = _sampleDay.fold(0, (s, f) => s + f.$3);

    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 24, 20, 24),
          children: [
            Row(
              spacing: 10,
              children: [
                ExcludeSemantics(
                  child: SizedBox.square(
                    dimension: 40,
                    child: CustomPaint(
                      // The deep accent-card teal in both themes (ADR
                      // 0003), like the launcher icon.
                      painter: BrandMarkPainter(
                        background: accentCardGradient(scheme).colors,
                        plate: colors.onAccentCard,
                        well: Color.lerp(
                          colors.onAccentCard,
                          scheme.primaryFixed,
                          0.12,
                        )!,
                        ink: scheme.primaryFixed,
                      ),
                    ),
                  ),
                ),
                Flexible(child: Text('Pinggan', style: text.titleLarge)),
              ],
            ),
            const SizedBox(height: 20),
            Semantics(
              header: true,
              child: Text('Eat well for less.', style: text.headlineLarge),
            ),
            const SizedBox(height: 8),
            Text(
              'Protein per ringgit, a weekly plan and a shopping list from '
              'real Malaysian prices.',
              style: text.bodyLarge?.copyWith(color: colors.textMuted),
            ),
            const SizedBox(height: 20),
            ReceiptPrint(
              printed: true,
              play: _print,
              stamp: 'SAMPLE',
              onStamp: () => _print = false,
              child: ReceiptCard(
                gap: 10,
                children: [
                  Text('Sample Day', style: text.titleSmall),
                  for (final (name, rm, _) in _sampleDay)
                    ReceiptLine(name, 'RM ${rm.toStringAsFixed(2)}'),
                  const DashedRule(),
                  ReceiptLine(
                    'Spent',
                    'RM ${spent.toStringAsFixed(2)}',
                    bold: true,
                  ),
                  ReceiptLine('Protein', '$protein g'),
                  ReceiptLine(
                    'Protein per RM',
                    '${(protein / spent).toStringAsFixed(1)} g',
                  ),
                ],
              ),
            ),
            const SizedBox(height: 6),
            Text(
              'Sample day. Prices vary by shop.',
              style: text.bodySmall?.copyWith(color: colors.textMuted),
            ),
            const SizedBox(height: 20),
            for (final (icon, line) in const [
              (Icons.receipt_long_outlined, 'Track food and what it costs'),
              (Icons.event_note_outlined, 'Plan a cheap, high-protein week'),
              (Icons.fitness_center, 'Train with a plan'),
            ])
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Row(
                  spacing: 12,
                  children: [
                    ExcludeSemantics(child: Icon(icon, color: colors.brand)),
                    Expanded(child: Text(line, style: text.bodyLarge)),
                  ],
                ),
              ),
            const SizedBox(height: 6),
            Text(
              'No account. Everything stays on this phone.',
              style: text.bodySmall?.copyWith(color: colors.textMuted),
            ),
          ],
        ),
      ),
      bottomNavigationBar: DecoratedBox(
        decoration: BoxDecoration(
          color: colors.surface,
          border: Border(top: BorderSide(color: colors.border)),
        ),
        child: SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 8,
              children: [
                FilledButton(
                  onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => const AboutYouScreen(),
                    ),
                  ),
                  child: const Text('Get Started'),
                ),
                OutlinedButton(
                  onPressed: () => showModalBottomSheet<void>(
                    context: context,
                    isScrollControlled: true,
                    useSafeArea: true,
                    builder: (_) => const RestoreSheet(),
                  ),
                  child: const Text('I Have a Backup'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
