import 'dart:async';
import 'dart:typed_data';

import 'package:pinggan_app/data/label_photo_picker.dart';
import 'package:pinggan_app/data/label_scanner.dart';
import 'package:pinggan_app/domain/label_scan.dart';

/// Answers every scan with [result], or throws [error]. Change [result]
/// between scans to scan a different label.
class FakeLabelScanner implements LabelScanner {
  FakeLabelScanner({this.result, this.error, this.gate});

  LabelScan? result;
  final LabelScanException? error;

  /// When set, each scan waits for it, to see the screen while it reads.
  final Completer<void>? gate;
  int scans = 0;

  @override
  bool get isAvailable => true;

  @override
  Future<LabelScan> scan(Uint8List jpeg) async {
    scans++;
    if (gate case final g?) await g.future;
    if (error case final e?) throw e;
    return result!;
  }
}

/// "Takes" a tiny JPEG, or nothing when [cancel] is set, or throws
/// [error].
class FakeLabelPhotoPicker implements LabelPhotoPicker {
  FakeLabelPhotoPicker({this.cancel = false, this.error});

  final bool cancel;
  final Exception? error;
  bool? lastCamera;

  @override
  Future<Uint8List?> pick({required bool camera}) async {
    lastCamera = camera;
    if (error case final e?) throw e;
    return cancel ? null : Uint8List.fromList([0xFF, 0xD8, 0xFF, 0]);
  }
}
