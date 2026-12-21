import 'dart:convert';

import 'package:intl/intl.dart';

import 'backup.dart';
import 'database.dart';
import 'drive_backup.dart';
import 'meal_photos.dart';

/// Puts a backup back, from a file's text or from Google Drive. Shared by
/// Settings and the Welcome screen; asking first, and reloading what
/// depends on the data, is left to the screen.
class BackupRestorer {
  const BackupRestorer(this._db, {required this.drive, required this.photos});

  final AppDatabase _db;
  final DriveStore drive;
  final MealPhotoStore photos;

  /// Shown when a Drive restore brought the data back but not every photo.
  static const photosMissing =
      'Backup restored. Some meal photos couldn\'t be downloaded.';

  static const unreadable =
      'This backup couldn\'t be read. Nothing was changed.';

  /// Replaces everything with [json]. Throws a [BackupException] whose
  /// message can be shown as is; nothing has changed then.
  Future<void> restoreJson(String json) async {
    try {
      await _db.restoreBackup(json);
    } on BackupException {
      rethrow;
    } on Exception {
      throw const BackupException(unreadable);
    }
  }

  /// Backups in Drive, newest first. Signs in first if needed; null if
  /// the user cancelled signing in. Throws [DriveBackupException] (or a
  /// connection error) if Drive can't be reached.
  Future<List<DriveFile>?> driveBackups() async {
    final status = await _db.readDriveStatus();
    if (status.account == null && !await _db.connectDrive(drive)) return null;
    return _db.listDriveBackups(drive);
  }

  /// Signs out of Drive, so the next [driveBackups] asks which account
  /// (for someone who picked the wrong one).
  Future<void> signOutOfDrive() => _db.disconnectDrive(drive);

  /// The backup [file]'s JSON, for [restoreJson]. A file that isn't
  /// gzipped UTF-8 is a [BackupException], not a connection problem.
  Future<String> download(DriveFile file) async {
    try {
      return await _db.downloadDriveBackup(drive, file);
    } on FormatException {
      throw const BackupException(unreadable);
    }
  }

  /// After a restore: brings back from Drive the meal photos the restored
  /// meals use. False if some couldn't be downloaded (the meals are
  /// restored either way).
  Future<bool> restorePhotos() async {
    try {
      await _db.restorePhotosFromDrive(drive, photos);
      return true;
    } on Exception {
      return false;
    }
  }

  /// When [json] was exported ("12 Dec 2026"), or null if it doesn't say.
  static String? exportedAt(String json) {
    try {
      final at = (jsonDecode(json) as Map)['exportedAt'] as String;
      return DateFormat('d MMM y').format(DateTime.parse(at));
    } on Object {
      return null;
    }
  }
}
