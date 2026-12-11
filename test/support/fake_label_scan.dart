import 'dart:typed_data';

import 'package:pinggan_app/data/label_photo_picker.dart';
import 'package:pinggan_app/data/label_scanner.dart';
import 'package:pinggan_app/domain/label_scan.dart';

/// Answers every scan with [result], or throws [error].
class FakeLabelScanner implements LabelScanner {
  FakeLabelScanner({this.result, this.error});

  final LabelScan? result;
  final LabelScanException? error;
  int scans = 0;

  @override
  bool get isAvailable => true;

  @override
  Future<LabelScan> scan(Uint8List jpeg) async {
    scans++;
    if (error case final e?) throw e;
    return result!;
  }
}

/// "Takes" a tiny JPEG, or nothing when [cancel] is set.
class FakeLabelPhotoPicker implements LabelPhotoPicker {
  FakeLabelPhotoPicker({this.cancel = false});

  final bool cancel;
  bool? lastCamera;

  @override
  Future<Uint8List?> pick({required bool camera}) async {
    lastCamera = camera;
    return cancel ? null : Uint8List.fromList([0xFF, 0xD8, 0xFF, 0]);
  }
}
