import 'dart:io';
import 'dart:typed_data';

/// Meal photos from Snap Meal (roadmap item 11), kept on the phone in the
/// app's own folder (not the gallery). Entries refer to a photo by its file
/// name, so a backup restored on another phone still finds photos brought
/// back from Google Drive.
abstract interface class MealPhotoStore {
  Future<void> save(String name, Uint8List bytes);

  /// The photo's file, or null when it isn't on this phone (deleted, or a
  /// backup restored without it).
  Future<File?> file(String name);

  Future<void> delete(String name);

  /// Every photo file on the phone.
  Future<List<String>> names();
}

/// Photos in one folder, e.g. the app documents folder's `meal_photos`.
class FolderMealPhotoStore implements MealPhotoStore {
  FolderMealPhotoStore(this._folder);

  final Future<Directory> Function() _folder;
  Directory? _dir;

  Future<Directory> _ready() async =>
      _dir ??= await (await _folder()).create(recursive: true);

  /// Only plain names, so a name read from a backup can't reach outside the
  /// folder.
  static bool _safe(String name) =>
      RegExp(r'^[A-Za-z0-9_-]+\.jpg$').hasMatch(name);

  @override
  Future<void> save(String name, Uint8List bytes) async {
    if (!_safe(name)) throw ArgumentError.value(name, 'name');
    final dir = await _ready();
    await File('${dir.path}/$name').writeAsBytes(bytes, flush: true);
  }

  @override
  Future<File?> file(String name) async {
    if (!_safe(name)) return null;
    final f = File('${(await _ready()).path}/$name');
    return await f.exists() ? f : null;
  }

  @override
  Future<void> delete(String name) async {
    if ((await file(name)) case final f?) await f.delete();
  }

  @override
  Future<List<String>> names() async {
    final dir = await _ready();
    return [
      await for (final e in dir.list())
        if (e is File) e.uri.pathSegments.last,
    ].where(_safe).toList();
  }
}
