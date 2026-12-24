import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

import '../domain/barcode.dart';

/// Why the camera isn't showing.
enum BarcodeCameraProblem {
  /// The user hasn't allowed the camera.
  notAllowed,

  /// No camera, or it failed to start.
  unavailable,
}

/// What the scan screen needs to draw over the camera, or instead of it.
class BarcodeCameraStatus {
  const BarcodeCameraStatus({
    this.problem,
    this.torchOn,
    required this.toggleTorch,
    required this.retry,
    required this.openSettings,
  });

  final BarcodeCameraProblem? problem;

  /// Null when the phone has no light, or the camera isn't on yet.
  final bool? torchOn;
  final VoidCallback toggleTorch;
  final VoidCallback retry;

  /// Opens the phone's settings for Pinggan, and tries again on return.
  final VoidCallback openSettings;
}

/// A live camera that reads product barcodes on the phone. Tests use a fake.
abstract interface class BarcodeCamera {
  /// Fills its space with the camera. [onRead] gets the barcodes in each
  /// frame; [overlay] is drawn on top.
  Widget build({
    required ValueChanged<List<BarcodeRead>> onRead,
    required Widget Function(BuildContext, BarcodeCameraStatus) overlay,
  });
}

/// Tests override it.
final barcodeCameraProvider = Provider<BarcodeCamera>(
  (ref) => const MobileScannerBarcodeCamera(),
);

/// mobile_scanner with Google's barcode reader built into the app, so it
/// works offline from the first scan. No picture is kept or sent.
class MobileScannerBarcodeCamera implements BarcodeCamera {
  const MobileScannerBarcodeCamera();

  @override
  Widget build({
    required ValueChanged<List<BarcodeRead>> onRead,
    required Widget Function(BuildContext, BarcodeCameraStatus) overlay,
  }) => _ScannerView(onRead: onRead, overlay: overlay);
}

const _kinds = {
  BarcodeFormat.ean13: BarcodeKind.ean13,
  BarcodeFormat.ean8: BarcodeKind.ean8,
  BarcodeFormat.upcA: BarcodeKind.upcA,
  BarcodeFormat.upcE: BarcodeKind.upcE,
};

class _ScannerView extends StatefulWidget {
  const _ScannerView({required this.onRead, required this.overlay});
  final ValueChanged<List<BarcodeRead>> onRead;
  final Widget Function(BuildContext, BarcodeCameraStatus) overlay;

  @override
  State<_ScannerView> createState() => _ScannerViewState();
}

class _ScannerViewState extends State<_ScannerView>
    with WidgetsBindingObserver {
  final _controller = MobileScannerController(formats: _kinds.keys.toList());

  /// The user went to the phone's settings: try the camera once on return.
  /// Never on every return, because asking for permission is itself a trip
  /// out of the app and would ask again forever.
  bool _backFromSettings = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    unawaited(_controller.dispose());
    super.dispose();
  }

  /// Gives the camera back while the app is in the background.
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    switch (state) {
      case AppLifecycleState.resumed:
        if (_controller.value.hasCameraPermission || _backFromSettings) {
          _backFromSettings = false;
          _start();
        }
      case AppLifecycleState.inactive:
        unawaited(_controller.stop());
      case AppLifecycleState.detached:
      case AppLifecycleState.hidden:
      case AppLifecycleState.paused:
    }
  }

  void _start() {
    final now = _controller.value;
    if (now.isStarting || now.isRunning) return;
    unawaited(_controller.start());
  }

  void _onDetect(BarcodeCapture capture) => widget.onRead([
    for (final b in capture.barcodes)
      if ((b.rawValue, _kinds[b.format]) case (
        final String digits,
        final BarcodeKind kind,
      ))
        (digits: digits, kind: kind),
  ]);

  @override
  Widget build(BuildContext context) => Stack(
    fit: StackFit.expand,
    children: [
      MobileScanner(
        controller: _controller,
        onDetect: _onDetect,
        // The overlay below says what went wrong.
        errorBuilder: (_, _) => const ColoredBox(color: Color(0xFF000000)),
      ),
      ValueListenableBuilder(
        valueListenable: _controller,
        builder: (context, camera, _) => widget.overlay(
          context,
          BarcodeCameraStatus(
            problem: switch (camera.error?.errorCode) {
              null => null,
              MobileScannerErrorCode.permissionDenied =>
                BarcodeCameraProblem.notAllowed,
              _ => BarcodeCameraProblem.unavailable,
            },
            torchOn: switch (camera.torchState) {
              _ when !camera.isRunning => null,
              TorchState.unavailable => null,
              final torch => torch == TorchState.on,
            },
            toggleTorch: () => unawaited(_controller.toggleTorch()),
            retry: _start,
            openSettings: () {
              _backFromSettings = true;
              unawaited(Geolocator.openAppSettings());
            },
          ),
        ),
      ),
    ],
  );
}
