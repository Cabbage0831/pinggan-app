import 'dart:convert';
import 'dart:io' show gzip;
import 'dart:typed_data';

import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pinggan_app/data/backup.dart';
import 'package:pinggan_app/data/database.dart';
import 'package:pinggan_app/data/drive_backup.dart';
import 'package:pinggan_app/data/food_queries.dart';
import 'package:pinggan_app/data/meal_scan_queries.dart';
import 'package:pinggan_app/domain/nutrition.dart';
import 'package:pinggan_app/data/progress_queries.dart';
import 'package:pinggan_app/data/queries.dart';

import '../support/fake_drive.dart';
import '../support/fake_meal_scan.dart';

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  late AppDatabase db;
  late FakeDrive drive;
  final now = DateTime(2026, 11, 28, 22, 20, 5);

  setUp(() async {
    db = AppDatabase(NativeDatabase.memory());
    drive = FakeDrive();
    await db.saveOnboarding(
      profile: ProfilesCompanion.insert(
        sex: Sex.female,
        birthYear: 1999,
        heightCm: 160,
        activityLevel: ActivityLevel.onFeetSome,
        trainingDaysPerWeek: 3,
        state: 'Selangor',
        district: 'Petaling',
      ),
      goal: GoalsCompanion.insert(
        type: GoalType.maintain,
        rateKgPerWeek: 0,
        kcalTarget: 1900,
        proteinG: 110,
        carbG: 220,
        fatG: 60,
        startDate: '2026-11-01',
      ),
      weight: BodyMetricsCompanion.insert(date: '2026-11-01', weightKg: 58),
    );
  });
  tearDown(() => db.close());

  test(
    'a backup file is named by time and gzipped JSON of the export',
    () async {
      expect(
        driveBackupName(now),
        'pinggan-backup-2026-11-28T22-20-05.json.gz',
      );
      expect(await db.connectDrive(drive), isTrue);

      await db.backUpToDrive(drive, now: now);

      final (name, bytes, _) = drive.files.values.single;
      expect(name, 'pinggan-backup-2026-11-28T22-20-05.json.gz');
      final json = utf8.decode(gzip.decode(bytes));
      expect(
        (jsonDecode(json) as Map<String, dynamic>)['format'],
        backupFormat,
      );
      final s = await db.readDriveStatus();
      expect(s.account, 'me@example.com');
      expect(s.lastOk, now);
      expect(s.lastError, isNull);
    },
  );

  test('only the newest backups are kept', () async {
    await db.connectDrive(drive);
    for (var i = 0; i < keepDriveBackups + 3; i++) {
      await db.backUpToDrive(drive, now: now.add(Duration(days: i)));
    }
    final kept = await drive.list();
    expect(kept, hasLength(keepDriveBackups));
    // The newest one is the last made.
    expect(kept.first.name, driveBackupName(now.add(const Duration(days: 9))));
  });

  test(
    'a failed backup is recorded, and cleared by the next good one',
    () async {
      await db.connectDrive(drive);
      drive.failing = true;
      await expectLater(db.backUpToDrive(drive, now: now), throwsException);
      expect((await db.readDriveStatus()).lastError, contains('no connection'));

      drive.failing = false;
      await db.backUpToDrive(drive, now: now);
      expect((await db.readDriveStatus()).lastError, isNull);
    },
  );

  group('automatic backup', () {
    test('needs it switched on and Drive connected', () async {
      expect(await db.autoBackUpToDrive(drive, now: now), isFalse);
      await db.setAutoDriveBackup(true);
      expect(await db.autoBackUpToDrive(drive, now: now), isFalse);
      await db.connectDrive(drive);
      expect(await db.autoBackUpToDrive(drive, now: now), isTrue);
      expect(drive.files, hasLength(1));
    });

    test('runs once a day at most', () async {
      await db.connectDrive(drive);
      await db.setAutoDriveBackup(true);
      expect(await db.autoBackUpToDrive(drive, now: now), isTrue);
      final later = now.add(const Duration(hours: 23));
      expect(await db.autoBackUpToDrive(drive, now: later), isFalse);
      final nextDay = now.add(const Duration(hours: 24));
      expect(await db.autoBackUpToDrive(drive, now: nextDay), isTrue);
      expect(drive.files, hasLength(2));
    });

    test('never throws; the failure shows in the status', () async {
      await db.connectDrive(drive);
      await db.setAutoDriveBackup(true);
      drive.failing = true;
      expect(await db.autoBackUpToDrive(drive, now: now), isFalse);
      expect((await db.readDriveStatus()).lastError, isNotNull);
    });
  });

  test('a Drive backup restores the data it was made from', () async {
    await db.connectDrive(drive);
    await db.backUpToDrive(drive, now: now);
    // Something logged after the backup is gone once it's restored.
    await db.saveWeight(date: '2026-11-28', kg: 57.4);

    final file = (await drive.list()).single;
    await db.restoreBackup(await db.downloadDriveBackup(drive, file));

    final weights = await db
        .watchWeightsBetween('2026-11-01', '2026-11-30')
        .first;
    expect(weights.map((w) => w.weightKg), [58]);
    // Restoring doesn't disconnect Drive or forget the last backup.
    final s = await db.readDriveStatus();
    expect(s.account, 'me@example.com');
    expect(s.lastOk, now);
  });

  test('disconnecting forgets the account and turns automatic off', () async {
    await db.connectDrive(drive);
    await db.setAutoDriveBackup(true);
    await db.disconnectDrive(drive);
    final s = await db.readDriveStatus();
    expect(s.account, isNull);
    expect(s.auto, isFalse);
    expect(drive.connected, isFalse);
  });

  test('cancelling sign-in connects nothing', () async {
    drive.account = null;
    expect(await db.connectDrive(drive), isFalse);
    expect((await db.readDriveStatus()).account, isNull);
  });

  test('without the Google setup, Drive says so', () async {
    expect(
      db.connectDrive(const UnavailableDriveStore()),
      throwsA(isA<DriveBackupException>()),
    );
  });

  group('meal photos', () {
    late MemoryMealPhotoStore photos;
    final bytes = Uint8List.fromList([0xFF, 0xD8, 1]);
    const plate = Macros(kcal: 700, proteinG: 30, carbG: 80, fatG: 28);

    setUp(() async {
      photos = MemoryMealPhotoStore();
      await db.connectDrive(drive);
    });

    Future<void> scan(String photo) async {
      await photos.save(photo, bytes);
      await db.logScannedMeal(
        day: '2026-11-28',
        slot: MealSlot.lunch,
        name: 'Laksa',
        plate: plate,
        photo: photo,
      );
    }

    List<String> names() => [for (final f in drive.files.values) f.$1];

    test('go up once each, and aren\'t counted as backups', () async {
      await scan('a.jpg');
      for (var i = 0; i < keepDriveBackups + 2; i++) {
        await db.backUpToDrive(
          drive,
          now: now.add(Duration(days: i)),
          photos: photos,
        );
      }
      expect(names().where((n) => n.startsWith(drivePhotoPrefix)), [
        '${drivePhotoPrefix}a.jpg',
      ]);
      expect(await db.listDriveBackups(drive), hasLength(keepDriveBackups));
    });

    test('a deleted meal\'s photo leaves Drive at the next backup', () async {
      await scan('a.jpg');
      await db.backUpToDrive(drive, now: now, photos: photos);
      await db.deleteEntries([
        (await db.watchEntriesForDay('2026-11-28').first).single.id,
      ]);
      await db.backUpToDrive(drive, now: now, photos: photos);
      expect(names().where((n) => n.startsWith(drivePhotoPrefix)), isEmpty);
    });

    test('with auto-delete on, photos aren\'t backed up', () async {
      await db.savePhotoAutoDeleteDays(90);
      await scan('a.jpg');
      await db.backUpToDrive(drive, now: now, photos: photos);
      expect(names().where((n) => n.startsWith(drivePhotoPrefix)), isEmpty);
    });

    test('come back after a restore on a new phone', () async {
      await scan('a.jpg');
      await db.backUpToDrive(drive, now: now, photos: photos);
      final backup = await db.downloadDriveBackup(
        drive,
        (await db.listDriveBackups(drive)).single,
      );

      final newPhone = AppDatabase(NativeDatabase.memory());
      addTearDown(newPhone.close);
      final newPhotos = MemoryMealPhotoStore();
      await newPhone.restoreBackup(backup);
      expect(await newPhone.restorePhotosFromDrive(drive, newPhotos), 1);
      expect(newPhotos.photos['a.jpg'], bytes);
      // Already there: nothing to fetch.
      expect(await newPhone.restorePhotosFromDrive(drive, newPhotos), 0);
    });
  });
}
