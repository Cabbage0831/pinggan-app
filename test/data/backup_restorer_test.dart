import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pinggan_app/data/backup.dart';
import 'package:pinggan_app/data/backup_restorer.dart';
import 'package:pinggan_app/data/database.dart';
import 'package:pinggan_app/data/drive_backup.dart';
import 'package:pinggan_app/data/meal_photos.dart';

import '../support/fake_drive.dart';
import '../support/fake_meal_scan.dart';
import '../support/seed_profile.dart';

/// Drive whose file list stops working once [failLists] is set: the
/// backup downloads, then fetching the photos fails.
class _PhotosFailDrive extends FakeDrive {
  bool failLists = false;

  @override
  Future<List<DriveFile>> list() async {
    if (failLists) throw Exception('dropped');
    return super.list();
  }

  @override
  Future<List<int>> download(String id) async {
    final bytes = await super.download(id);
    failLists = true;
    return bytes;
  }
}

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  late AppDatabase oldPhone;
  late AppDatabase newPhone;
  late MealPhotoStore photos;

  setUp(() async {
    oldPhone = AppDatabase(NativeDatabase.memory());
    newPhone = AppDatabase(NativeDatabase.memory());
    photos = MemoryMealPhotoStore();
    await seedProfile(oldPhone);
  });

  tearDown(() async {
    await oldPhone.close();
    await newPhone.close();
  });

  BackupRestorer restorer(DriveStore drive) =>
      BackupRestorer(newPhone, drive: drive, photos: photos);

  test('a file backup restores onto an empty phone', () async {
    await restorer(FakeDrive()).restoreJson(await oldPhone.exportBackup());

    final profile = await newPhone.select(newPhone.profiles).getSingle();
    expect(profile.district, 'Petaling');
  });

  test('a file that isn\'t a backup changes nothing and says so', () async {
    for (final json in ['not json', '{"format": "something-else"}', '[]']) {
      await expectLater(
        restorer(FakeDrive()).restoreJson(json),
        throwsA(isA<BackupException>()),
        reason: json,
      );
    }
    expect(await newPhone.select(newPhone.profiles).get(), isEmpty);
  });

  test(
    'Drive: cancelling sign-in lists nothing and stays signed out',
    () async {
      final drive = FakeDrive(account: null);

      expect(await restorer(drive).driveBackups(), isNull);
      expect((await newPhone.readDriveStatus()).account, isNull);
    },
  );

  test('Drive: signs in, lists, restores, and never uploads', () async {
    final drive = FakeDrive();
    await oldPhone.backUpToDrive(drive, now: DateTime(2026, 12, 12, 9));
    final uploaded = drive.files.length;

    final r = restorer(drive);
    final files = await r.driveBackups();
    expect(files, hasLength(1));
    await r.restoreJson(await r.download(files!.single));
    expect(await r.restorePhotos(), isTrue);

    expect(await newPhone.select(newPhone.profiles).get(), hasLength(1));
    expect(drive.files, hasLength(uploaded));
  });

  test('Drive: the data comes back even when the photos don\'t', () async {
    final drive = _PhotosFailDrive();
    await oldPhone.backUpToDrive(drive, now: DateTime(2026, 12, 12, 9));
    final file = (await drive.list()).single;

    final r = restorer(drive);
    await r.restoreJson(await r.download(file));
    expect(await r.restorePhotos(), isFalse);
    expect(await newPhone.select(newPhone.profiles).get(), hasLength(1));
  });

  test('a corrupt Drive file is "couldn\'t be read", not a connection '
      'problem (BUG-052)', () async {
    final drive = FakeDrive();
    await drive.upload('pinggan-backup-2026-12-12.json.gz', [1, 2, 3]);
    final file = (await drive.list()).single;

    await expectLater(
      restorer(drive).download(file),
      throwsA(
        isA<BackupException>().having(
          (e) => e.message,
          'message',
          BackupRestorer.unreadable,
        ),
      ),
    );
  });

  test(
    'signing out lets the next list pick another account (BUG-049)',
    () async {
      final drive = FakeDrive(account: 'wrong@example.com');
      final r = restorer(drive);
      expect(await r.driveBackups(), isEmpty);

      await r.signOutOfDrive();
      expect((await newPhone.readDriveStatus()).account, isNull);
      drive.account = 'right@example.com';
      await r.driveBackups();
      expect((await newPhone.readDriveStatus()).account, 'right@example.com');
    },
  );

  test('exportedAt reads the backup\'s date, or null', () async {
    final json = await oldPhone.exportBackup(now: DateTime(2026, 12, 12));
    expect(BackupRestorer.exportedAt(json), '12 Dec 2026');
    expect(BackupRestorer.exportedAt('nope'), isNull);
  });
}
