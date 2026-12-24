import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/barcode_camera.dart';
import '../../app/haptics.dart';
import '../../domain/barcode.dart';
import '../../theme/app_theme.dart';

/// Scans one product barcode (FR-LOG-13). Returns its 13 digits, or null if
/// the user backed out.
Future<String?> scanBarcode(BuildContext context) => Navigator.of(context)
    .push<String>(MaterialPageRoute(builder: (_) => const ScanBarcodeScreen()));

class ScanBarcodeScreen extends ConsumerStatefulWidget {
  const ScanBarcodeScreen({super.key});

  @override
  ConsumerState<ScanBarcodeScreen> createState() => _ScanBarcodeScreenState();
}

class _ScanBarcodeScreenState extends ConsumerState<ScanBarcodeScreen> {
  /// Frames keep coming while the page closes: only the first one counts.
  bool _done = false;

  void _onRead(List<BarcodeRead> reads) {
    if (_done || !mounted) return;
    final code = soleProductBarcode(reads);
    if (code == null) return;
    _done = true;
    unawaited(ref.read(hapticsProvider).play(Buzz.scanDone));
    Navigator.of(context).pop(code);
  }

  @override
  Widget build(BuildContext context) {
    // Loads the Haptics setting before the buzz.
    ref.watch(hapticsProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Scan Barcode')),
      body: ref
          .watch(barcodeCameraProvider)
          .build(
            onRead: _onRead,
            overlay: (_, status) => switch (status.problem) {
              null => _Aim(status),
              final problem => _Problem(problem, status),
            },
          ),
    );
  }
}

/// The frame to hold the barcode in, a hint, and the light.
class _Aim extends StatelessWidget {
  const _Aim(this.status);
  final BarcodeCameraStatus status;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final torchOn = status.torchOn;
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          spacing: 20,
          children: [
            Flexible(
              child: AspectRatio(
                aspectRatio: 1.6,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    border: Border.all(
                      color: context.colors.onHighlight,
                      width: 3,
                    ),
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
              ),
            ),
            // On its own dark plate: the camera behind can be any colour.
            DecoratedBox(
              decoration: BoxDecoration(
                color: context.colors.highlight.withValues(alpha: 0.8),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Text(
                  'Hold one barcode in the frame.\nIt works offline.',
                  textAlign: TextAlign.center,
                  style: text.bodyMedium?.copyWith(
                    color: context.colors.onHighlight,
                  ),
                ),
              ),
            ),
            if (torchOn != null)
              IconButton.filled(
                tooltip: torchOn ? 'Turn light off' : 'Turn light on',
                constraints: const BoxConstraints(minWidth: 56, minHeight: 56),
                onPressed: status.toggleTorch,
                icon: Icon(torchOn ? Icons.flash_off : Icons.flash_on),
              ),
          ],
        ),
      ),
    );
  }
}

/// Shown over the camera's place when it can't be used.
class _Problem extends StatelessWidget {
  const _Problem(this.problem, this.status);
  final BarcodeCameraProblem problem;
  final BarcodeCameraStatus status;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final notAllowed = problem == BarcodeCameraProblem.notAllowed;
    return ColoredBox(
      color: theme.scaffoldBackgroundColor,
      child: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            spacing: 12,
            children: [
              Text(
                notAllowed ? 'Camera Not Allowed' : 'Camera Not Available',
                style: theme.textTheme.titleMedium,
                textAlign: TextAlign.center,
              ),
              Text(
                notAllowed
                    ? 'Pinggan needs the camera to read barcodes. Nothing it '
                          'sees is saved or sent.'
                    : 'The camera didn\'t start. Another app may be using it.',
                style: theme.textTheme.bodyMedium,
                textAlign: TextAlign.center,
              ),
              if (notAllowed)
                FilledButton(
                  onPressed: status.openSettings,
                  // Wraps at large text sizes.
                  child: const Text(
                    'Open Phone Settings',
                    textAlign: TextAlign.center,
                  ),
                ),
              OutlinedButton(
                onPressed: status.retry,
                child: const Text('Try Again'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
