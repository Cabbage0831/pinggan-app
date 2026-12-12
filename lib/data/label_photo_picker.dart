import 'dart:typed_data';

import 'package:image_picker/image_picker.dart';

/// Gets a label photo from the camera or the gallery. Tests use a fake.
abstract interface class LabelPhotoPicker {
  /// A JPEG, or null if the user backed out.
  Future<Uint8List?> pick({required bool camera});
}

/// Uses the phone's own camera app (so Pinggan needs no camera permission)
/// or photo picker. The photo is shrunk to at most 1600 px on its longest
/// side, enough to read a label and quick to send on mobile data. Nothing
/// is kept after the scan.
class ImagePickerLabelPhotoPicker implements LabelPhotoPicker {
  const ImagePickerLabelPhotoPicker({this.maxSide = 1600, this.quality = 85});

  /// Longest side in pixels and JPEG quality. Meal photos (Snap Meal) use
  /// 1280 px at 80: enough to see a plate, and small to keep.
  final double maxSide;
  final int quality;

  @override
  Future<Uint8List?> pick({required bool camera}) async {
    final file = await ImagePicker().pickImage(
      source: camera ? ImageSource.camera : ImageSource.gallery,
      maxWidth: maxSide,
      maxHeight: maxSide,
      imageQuality: quality,
      requestFullMetadata: false,
    );
    return file?.readAsBytes();
  }
}
