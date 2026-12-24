import 'package:clock/clock.dart';

import 'dart:convert';

import 'package:drift/drift.dart';

import '../domain/training.dart';
import 'database.dart';

/// Export, restore and delete (FR-ACC-10, FR-DASH-5).

/// Marks a Pinggan backup file.
const backupFormat = 'pinggan-backup';

/// Downloaded price data. Left out of backups: it comes back with the next
/// download, and it's most of the file.
const _downloadedTables = {'pc_items', 'pc_premises', 'price_snapshots'};

/// App bookkeeping that belongs to this phone, not the user's data.
const _bookkeeping = 'app_meta';

/// AppMeta keys that are the user's settings and go in a backup.
const _settingKeys = {
  'sets_per_week',
  'own_shop_name',
  'meal_photo_auto_delete',
  'plan_leave_out',
  'haptics',
  'theme_mode',
  'reduce_motion',
  'getting_started',
  'adaptive_targets',
  'check_in_day',
};

/// AppMeta keys that say the bundled lists are loaded. Cleared after a
/// restore so the next start loads them again over the restored foods.
const _bundledKeys = {'bundled_foods_version', 'bundled_exercises_version'};

extension Backup on AppDatabase {
  Iterable<TableInfo<Table, dynamic>> get _backedUp =>
      allTables.where((t) => !_downloadedTables.contains(t.actualTableName));

  /// Everything the user entered, as JSON: each table's rows exactly as
  /// stored, so a restore puts back the same database.
  Future<String> exportBackup({DateTime? now}) async {
    final tables = <String, List<Map<String, Object?>>>{};
    for (final t in _backedUp) {
      final name = t.actualTableName;
      final rows = await customSelect('SELECT * FROM "$name"').get();
      tables[name] = [
        for (final r in rows)
          if (name != _bookkeeping || _settingKeys.contains(r.data['key']))
            r.data,
      ];
    }
    return const JsonEncoder.withIndent(' ').convert({
      'format': backupFormat,
      'schemaVersion': schemaVersion,
      'exportedAt': (now ?? clock.now()).toIso8601String(),
      'tables': tables,
    });
  }

  /// Replaces all the user's data with a backup made by [exportBackup].
  /// All or nothing: a file that doesn't fit leaves the data as it was.
  /// Throws [BackupException] for a file that isn't a Pinggan backup.
  Future<void> restoreBackup(String json) async {
    final Map<String, dynamic> data;
    try {
      data = jsonDecode(json) as Map<String, dynamic>;
    } on FormatException {
      throw const BackupException('This file isn\'t a Pinggan backup.');
    } on TypeError {
      throw const BackupException('This file isn\'t a Pinggan backup.');
    }
    if (data['format'] != backupFormat || data['tables'] is! Map) {
      throw const BackupException('This file isn\'t a Pinggan backup.');
    }
    final version = data['schemaVersion'];
    if (version is! int || version > schemaVersion) {
      throw const BackupException(
        'This backup is from a newer Pinggan. Update the app, then try again.',
      );
    }
    final tables = (data['tables'] as Map).cast<String, dynamic>();

    await transaction(() async {
      // Checked when the transaction ends, so tables can go in any order.
      await customStatement('PRAGMA defer_foreign_keys = ON');
      for (final t in _backedUp) {
        final name = t.actualTableName;
        // Through drift, not raw SQL, so screens watching the tables update.
        if (name == _bookkeeping) {
          await (delete(
            appMeta,
          )..where((m) => m.key.isIn([..._settingKeys, ..._bundledKeys]))).go();
        } else {
          await delete(t).go();
        }
      }
      for (final t in _backedUp) {
        final name = t.actualTableName;
        final columns = {for (final c in t.$columns) c.name};
        for (final row in (tables[name] as List?) ?? const []) {
          // Columns an older backup lacks take their defaults.
          final values = (row as Map).cast<String, Object?>()
            ..removeWhere((k, _) => !columns.contains(k));
          if (name == _bookkeeping && !_settingKeys.contains(values['key'])) {
            continue;
          }
          if (values.isEmpty) continue;
          final cols = values.keys.map((c) => '"$c"').join(', ');
          final marks = List.filled(values.length, '?').join(', ');
          await customInsert(
            'INSERT INTO "$name" ($cols) VALUES ($marks)',
            variables: [for (final v in values.values) Variable(v)],
            updates: {t},
          );
        }
      }
    });
  }

  /// Deletes everything on the phone, downloaded prices included, so the
  /// app starts again from onboarding.
  Future<void> deleteAllData() => transaction(() async {
    await customStatement('PRAGMA defer_foreign_keys = ON');
    for (final t in allTables) {
      await delete(t).go();
    }
  });

  /// The logs from [from] to [to] ('YYYY-MM-DD', both included) as CSV
  /// files, by file name (FR-DASH-5).
  Future<Map<String, String>> exportCsv(String from, String to) async {
    final entries =
        await (select(mealEntries)
              ..where(
                (e) =>
                    e.date.isBetweenValues(from, to) & e.deleted.equals(false),
              )
              ..orderBy([
                (e) => OrderingTerm.asc(e.date),
                (e) => OrderingTerm.asc(e.createdAt),
              ]))
            .get();
    final payments =
        await (select(mealPayments)
              ..where(
                (p) =>
                    p.date.isBetweenValues(from, to) & p.deleted.equals(false),
              )
              ..orderBy([(p) => OrderingTerm.asc(p.date)]))
            .get();
    final weights =
        await (select(bodyMetrics)
              ..where(
                (m) =>
                    m.date.isBetweenValues(from, to) & m.deleted.equals(false),
              )
              ..orderBy([(m) => OrderingTerm.asc(m.date)]))
            .get();
    final sets =
        await (select(setLogs).join([
                innerJoin(
                  workoutSessions,
                  workoutSessions.id.equalsExp(setLogs.sessionId),
                ),
                innerJoin(
                  exercises,
                  exercises.id.equalsExp(setLogs.exerciseId),
                ),
              ])
              ..where(
                setLogs.deleted.equals(false) &
                    workoutSessions.deleted.equals(false) &
                    workoutSessions.finishedAt.isNotNull() &
                    workoutSessions.date.isBetweenValues(from, to),
              )
              ..orderBy([
                OrderingTerm.asc(workoutSessions.date),
                OrderingTerm.asc(workoutSessions.startedAt),
                OrderingTerm.asc(setLogs.loggedAt),
              ]))
            .get();

    String n(double? v, [int digits = 1]) =>
        v == null ? '' : v.toStringAsFixed(digits);
    return {
      'food_log.csv': toCsv([
        [
          'date',
          'meal',
          'food',
          'grams',
          'cooked',
          'kcal',
          'protein_g',
          'carbs_g',
          'fat_g',
          'cost_rm',
          'price_source',
        ],
        for (final e in entries)
          [
            e.date,
            e.slot.name,
            e.name,
            n(e.grams),
            e.isCooked ? 'yes' : 'no',
            n(e.kcal, 0),
            n(e.proteinG),
            n(e.carbG),
            n(e.fatG),
            e.mealPaymentId != null ? '' : n(e.costRm, 2),
            e.mealPaymentId != null ? 'price paid' : e.priceLevel?.name ?? '',
          ],
      ]),
      'meals_eaten_out.csv': toCsv([
        ['date', 'meal', 'price_paid_rm'],
        for (final p in payments) [p.date, p.slot.name, n(p.priceRm, 2)],
      ]),
      'weight.csv': toCsv([
        ['date', 'weight_kg'],
        for (final w in weights) [w.date, n(w.weightKg)],
      ]),
      'workouts.csv': toCsv([
        ['date', 'exercise', 'set', 'kg', 'reps', 'rpe', 'est_1rm_kg'],
        for (final r in sets)
          () {
            final s = r.readTable(setLogs);
            return [
              r.readTable(workoutSessions).date,
              r.readTable(exercises).name,
              '${s.setNo}',
              n(s.loadKg, 2),
              '${s.reps}',
              n(s.rpe),
              n(epley1Rm(s.loadKg, s.reps)),
            ];
          }(),
      ]),
    };
  }
}

class BackupException implements Exception {
  const BackupException(this.message);
  final String message;

  @override
  String toString() => message;
}

/// RFC 4180 CSV: fields with commas, quotes or line breaks are quoted.
String toCsv(List<List<Object?>> rows) => [
  for (final row in rows)
    row
        .map((v) {
          final s = v?.toString() ?? '';
          return s.contains(RegExp('[",\r\n]'))
              ? '"${s.replaceAll('"', '""')}"'
              : s;
        })
        .join(','),
].join('\r\n');
