import 'dart:convert';
import 'dart:io' show gzip;

import 'backup.dart';
import 'database.dart';
import 'settings_queries.dart';

/// A backup file kept in the user's Google Drive app folder.
typedef DriveFile = ({String id, String name, DateTime modified, int bytes});

/// The user's Google Drive, as far as backups need it. The real one talks
/// to Google (sign-in, the hidden app-data folder); tests use a fake.
abstract interface class DriveStore {
  /// Asks the user to sign in and allow Drive; their email, or null if
  /// they cancelled.
  Future<String?> connect();

  /// Signs out and forgets the permission.
  Future<void> disconnect();

  Future<void> upload(String name, List<int> bytes);

  /// Backups in the app folder, newest first.
  Future<List<DriveFile>> list();

  Future<List<int>> download(String id);

  Future<void> delete(String id);
}

/// Used until the Google packages and client ID are set up: says so.
class UnavailableDriveStore implements DriveStore {
  const UnavailableDriveStore();

  static const message = 'Google Drive backup isn\'t set up in this build yet.';

  Never _no() => throw const DriveBackupException(message);

  @override
  Future<String?> connect() async => _no();
  @override
  Future<void> disconnect() async {}
  @override
  Future<void> upload(String name, List<int> bytes) async => _no();
  @override
  Future<List<DriveFile>> list() async => _no();
  @override
  Future<List<int>> download(String id) async => _no();
  @override
  Future<void> delete(String id) async => _no();
}

class DriveBackupException implements Exception {
  const DriveBackupException(this.message);
  final String message;
  @override
  String toString() => message;
}

/// What the Settings row shows. Kept on this phone only (app_meta keys
/// that backups leave out, so restoring one doesn't change them).
typedef DriveStatus = ({
  String? account,
  bool auto,
  DateTime? lastOk,
  String? lastError,
});

/// How many backups to keep in Drive; older ones are deleted.
const keepDriveBackups = 7;

/// Automatic backups run when the app opens and the last is older than this.
const autoBackupEvery = Duration(hours: 24);

const _accountKey = 'drive_account';
const _autoKey = 'drive_auto';
const _lastOkKey = 'drive_last_ok';
const _lastErrorKey = 'drive_last_error';
const _keys = [_accountKey, _autoKey, _lastOkKey, _lastErrorKey];

/// "pinggan-backup-2026-11-28T22-20-05.json.gz": sortable, and safe in
/// any file system.
String driveBackupName(DateTime at) =>
    'pinggan-backup-${at.toIso8601String().split('.').first.replaceAll(':', '-')}.json.gz';

extension DriveBackups on AppDatabase {
  Stream<DriveStatus> watchDriveStatus() =>
      (select(appMeta)..where((m) => m.key.isIn(_keys))).watch().map((rows) {
        final v = {for (final r in rows) r.key: r.value};
        return (
          account: v[_accountKey],
          auto: v[_autoKey] == 'on',
          lastOk: DateTime.tryParse(v[_lastOkKey] ?? ''),
          lastError: v[_lastErrorKey],
        );
      });

  Future<DriveStatus> readDriveStatus() => watchDriveStatus().first;

  /// Signs in to Drive; false if the user cancelled.
  Future<bool> connectDrive(DriveStore drive) async {
    final account = await drive.connect();
    if (account == null) return false;
    await writeMeta(_accountKey, account);
    await writeMeta(_lastErrorKey, null);
    return true;
  }

  Future<void> disconnectDrive(DriveStore drive) async {
    await drive.disconnect();
    for (final k in _keys) {
      await writeMeta(k, null);
    }
  }

  Future<void> setAutoDriveBackup(bool on) =>
      writeMeta(_autoKey, on ? 'on' : null);

  /// Uploads a backup now and keeps the newest [keepDriveBackups].
  /// Records the result for the Settings row; rethrows a failure.
  Future<void> backUpToDrive(DriveStore drive, {DateTime? now}) async {
    final at = now ?? DateTime.now();
    try {
      final json = await exportBackup(now: at);
      await drive.upload(driveBackupName(at), gzip.encode(utf8.encode(json)));
      final files = await drive.list();
      for (final old in files.skip(keepDriveBackups)) {
        await drive.delete(old.id);
      }
      await writeMeta(_lastOkKey, at.toIso8601String());
      await writeMeta(_lastErrorKey, null);
    } catch (e) {
      await writeMeta(_lastErrorKey, '$e');
      rethrow;
    }
  }

  /// The automatic daily backup, run when the app opens: only when it's
  /// on, Drive is connected, and the last one is over [autoBackupEvery]
  /// old. Never throws; a failure shows on the Settings row.
  Future<bool> autoBackUpToDrive(DriveStore drive, {DateTime? now}) async {
    final at = now ?? DateTime.now();
    final s = await readDriveStatus();
    if (!s.auto || s.account == null) return false;
    if (s.lastOk case final last? when at.difference(last) < autoBackupEvery) {
      return false;
    }
    try {
      await backUpToDrive(drive, now: at);
      return true;
    } catch (_) {
      return false;
    }
  }

  /// The backup's JSON, ready for [restoreBackup].
  Future<String> downloadDriveBackup(DriveStore drive, DriveFile file) async =>
      utf8.decode(gzip.decode(await drive.download(file.id)));
}
