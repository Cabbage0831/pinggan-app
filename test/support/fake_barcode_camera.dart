import 'package:material_ui/material_ui.dart';
import 'package:pinggan_app/app/barcode_camera.dart';
import 'package:pinggan_app/domain/barcode.dart';

/// A camera that "sees" what the test tells it to with [see].
class FakeBarcodeCamera implements BarcodeCamera {
  FakeBarcodeCamera({this.problem, this.torchOn = false});

  BarcodeCameraProblem? problem;
  bool? torchOn;
  int retries = 0, settingsOpened = 0;
  late ValueChanged<List<BarcodeRead>> _onRead;

  void see(List<String> ean13s) =>
      _onRead([for (final d in ean13s) (digits: d, kind: BarcodeKind.ean13)]);

  @override
  Widget build({
    required ValueChanged<List<BarcodeRead>> onRead,
    required Widget Function(BuildContext, BarcodeCameraStatus) overlay,
  }) {
    _onRead = onRead;
    return StatefulBuilder(
      builder: (context, setState) => Stack(
        fit: StackFit.expand,
        children: [
          const ColoredBox(color: Color(0xFF5B6470)),
          overlay(
            context,
            BarcodeCameraStatus(
              problem: problem,
              torchOn: problem == null ? torchOn : null,
              toggleTorch: () => setState(() => torchOn = !torchOn!),
              retry: () => setState(() {
                retries++;
                problem = null;
              }),
              openSettings: () => settingsOpened++,
            ),
          ),
        ],
      ),
    );
  }
}
