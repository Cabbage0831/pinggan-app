import 'package:clock/clock.dart';

import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:drift/drift.dart';
import 'package:http/http.dart' as http;

import '../../domain/pricing.dart';
import '../database.dart';

/// Where the nightly price job publishes (repo `pinggan-prices`, SRS 6.2).
final priceFilesBase = Uri.parse(
  'https://cabbage0831.github.io/pinggan-prices/',
);

/// The price file format this app reads. A newer one needs an app update.
const priceSchemaVersion = 1;

/// How often to look for new prices. The job runs nightly; the manifest is
/// a small file and unchanged ones aren't downloaded again (ETag).
const priceCheckInterval = Duration(hours: 20);

// AppMeta keys.
const _checkedKey = 'prices_checked_at';
const _stateKey = 'prices_state';
const _generatedKey = 'prices_generated_at';
const _etagKey = 'prices_manifest_etag';
const _shopStateKey = 'prices_shop_state';
const windowToKey = 'prices_window_to';

enum PriceSyncResult { notDue, upToDate, updated, failed }

/// Downloads the user's state file and the national file when there are new
/// ones, and loads them into [AppDatabase.priceSnapshots]. When the
/// favourite shop is in another state, that state's file comes too, for
/// its shops' prices only. On any error the prices already on the phone
/// stay as they are.
class PriceSync {
  PriceSync(this.db, this.client, {Uri? base}) : base = base ?? priceFilesBase;

  final AppDatabase db;
  final http.Client client;
  final Uri base;

  /// The last error, for debugging.
  Object? lastError;

  Future<PriceSyncResult> refresh({
    required String state,
    String? shopState,
    DateTime? now,
    bool force = false,
  }) async {
    final at = now ?? clock.now();
    final meta = await _meta();
    final extra = shopState == state ? null : shopState;
    final sameState =
        meta[_stateKey] == state &&
        (meta[_shopStateKey] ?? '') == (extra ?? '');
    final checked = DateTime.tryParse(meta[_checkedKey] ?? '');
    if (!force &&
        sameState &&
        checked != null &&
        at.difference(checked) < priceCheckInterval) {
      return PriceSyncResult.notDue;
    }

    try {
      final res = await _get('manifest.json', {
        if (sameState && meta[_etagKey] != null)
          'If-None-Match': meta[_etagKey]!,
      });
      if (res.statusCode == 304) {
        await _setMeta({_checkedKey: at.toIso8601String()});
        return PriceSyncResult.upToDate;
      }
      _ok(res, 'manifest.json');
      final manifest = jsonDecode(utf8.decode(res.bodyBytes)) as Map;
      if (manifest['schema'] != priceSchemaVersion) {
        throw FormatException('price files schema ${manifest['schema']}');
      }
      final generated = manifest['generatedAt'] as String;
      final etag = res.headers['etag'];
      if (sameState && meta[_generatedKey] == generated) {
        await _setMeta({_checkedKey: at.toIso8601String(), _etagKey: ?etag});
        return PriceSyncResult.upToDate;
      }

      final files = (manifest['files'] as List).cast<Map<String, dynamic>>();
      Map<String, dynamic>? entryFor(String? s) =>
          files.where((f) => f['state'] == s).firstOrNull;
      final national = await _download(entryFor(null));
      final stateEntry = entryFor(state);
      final local = stateEntry == null ? null : await _download(stateEntry);
      final extraEntry = extra == null ? null : entryFor(extra);
      final shopFile = extraEntry == null ? null : await _download(extraEntry);

      await db.transaction(() async {
        await db.delete(db.priceSnapshots).go();
        await _loadItems(
          (national['items'] as Map).cast<String, dynamic>(),
          national: true,
        );
        await db.delete(db.pcPremises).go();
        if (local != null) {
          await _loadItems(
            (local['items'] as Map).cast<String, dynamic>(),
            state: state,
          );
          await _loadShops(local, state);
        }
        if (shopFile != null) {
          await _loadItems(
            (shopFile['items'] as Map).cast<String, dynamic>(),
            state: extra,
            shopsOnly: true,
          );
          await _loadShops(shopFile, extra!);
        }
        await _setMeta({
          _checkedKey: at.toIso8601String(),
          _stateKey: state,
          _generatedKey: generated,
          windowToKey: (manifest['window'] as Map)['to'] as String,
          _etagKey: ?etag,
          _shopStateKey: extra ?? '',
        });
      });
      return PriceSyncResult.updated;
    } on Object catch (e) {
      lastError = e;
      return PriceSyncResult.failed;
    }
  }

  Future<void> _loadShops(Map<String, dynamic> file, String state) async {
    final shops = (file['premises'] as Map).cast<String, dynamic>();
    for (final MapEntry(:key, :value) in shops.entries) {
      final p = (value as Map).cast<String, dynamic>();
      await db
          .into(db.pcPremises)
          .insertOnConflictUpdate(
            PcPremisesCompanion.insert(
              premiseCode: Value(int.parse(key)),
              premise: p['name'] as String,
              premiseType: Value(p['type'] as String?),
              district: p['district'] as String,
              state: state,
            ),
          );
    }
  }

  /// With [shopsOnly], only the shops' prices: the user's district and
  /// state medians come from their own state.
  Future<void> _loadItems(
    Map<String, dynamic> items, {
    bool national = false,
    String? state,
    bool shopsOnly = false,
  }) async {
    Future<void> put(int code, SnapshotLevel level, String key, Object? s) {
      if (s == null) return Future.value(); // too few prices (job sets null)
      final m = (s as Map).cast<String, dynamic>();
      return db
          .into(db.priceSnapshots)
          .insertOnConflictUpdate(
            PriceSnapshotsCompanion.insert(
              itemCode: code,
              level: level,
              areaKey: key,
              medianRm: (m['median'] as num).toDouble(),
              minRm: (m['min'] as num).toDouble(),
              maxRm: (m['max'] as num).toDouble(),
              nObs: m['n'] as int,
              asOfDate: m['asOf'] as String,
            ),
          );
    }

    for (final MapEntry(:key, :value) in items.entries) {
      final code = int.parse(key);
      if (national) {
        await put(code, SnapshotLevel.national, nationalAreaKey, value);
        continue;
      }
      final item = (value as Map).cast<String, dynamic>();
      if (!shopsOnly) {
        await put(code, SnapshotLevel.state, state!, item['state']);
        for (final d in (item['districts'] as Map).entries) {
          await put(code, SnapshotLevel.district, d.key as String, d.value);
        }
      }
      for (final p in (item['premises'] as Map).entries) {
        await put(code, SnapshotLevel.premise, p.key as String, p.value);
      }
    }
  }

  /// Downloads one file named in the manifest and checks its SHA-256.
  Future<Map<String, dynamic>> _download(Map<String, dynamic>? entry) async {
    if (entry == null) {
      throw const FormatException('file missing from manifest');
    }
    final path = entry['path'] as String;
    final res = await _get(path);
    _ok(res, path);
    if (sha256.convert(res.bodyBytes).toString() != entry['sha256']) {
      throw FormatException('$path does not match the manifest');
    }
    return (jsonDecode(utf8.decode(res.bodyBytes)) as Map)
        .cast<String, dynamic>();
  }

  Future<http.Response> _get(String path, [Map<String, String>? headers]) =>
      client
          .get(base.resolve(path), headers: headers)
          .timeout(const Duration(seconds: 30));

  void _ok(http.Response res, String path) {
    if (res.statusCode != 200) {
      throw http.ClientException('HTTP ${res.statusCode} for $path');
    }
  }

  Future<Map<String, String>> _meta() async => {
    for (final m in await (db.select(
      db.appMeta,
    )..where((m) => m.key.like('prices_%'))).get())
      m.key: m.value,
  };

  Future<void> _setMeta(Map<String, String> values) async {
    for (final MapEntry(:key, :value) in values.entries) {
      await db
          .into(db.appMeta)
          .insertOnConflictUpdate(
            AppMetaCompanion.insert(key: key, value: value),
          );
    }
  }
}
