import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

/// PriceCatcher item for eggs (30 per tray) in the bundled price map.
const eggItem = 1110;

Map<String, Object?> stats(double median, String asOf, {int n = 50}) => {
  'median': median,
  'min': median - 1,
  'max': median + 1,
  'n': n,
  'asOf': asOf,
};

/// Price files as the nightly job writes them: Selangor plus national.
class FakePriceServer {
  FakePriceServer({
    this.generatedAt = '2026-11-19T21:10:00+00:00',
    Map<String, Object?>? selangorItems,
    Map<String, Object?>? nationalItems,
    Map<String, Object?>? klItems,
  }) : klItems =
           klItems ??
           {
             '$eggItem': {
               'state': stats(15.20, '2026-11-19'),
               'districts': {'Seputeh': stats(15.10, '2026-11-19')},
               'premises': {'17764': stats(16.90, '2026-11-18', n: 3)},
             },
           },
       selangorItems =
           selangorItems ??
           {
             '$eggItem': {
               'state': stats(14.50, '2026-11-19'),
               'districts': {'Petaling': stats(14.19, '2026-11-19')},
               'premises': {'10203': stats(13.90, '2026-11-18', n: 4)},
             },
           },
       nationalItems =
           nationalItems ?? {'$eggItem': stats(14.80, '2026-11-19')};

  final String generatedAt;
  final Map<String, Object?> selangorItems;
  final Map<String, Object?> nationalItems;

  /// Kuala Lumpur, with a Jaya Grocer branch (premise 17764).
  final Map<String, Object?> klItems;

  /// Paths requested, in order.
  final requests = <String>[];

  /// Sent as the manifest's ETag, new with each run; a matching
  /// If-None-Match gets a 304.
  late String etag = '"$generatedAt"';

  /// When set, every request fails with this status.
  int? failWith;

  /// Serve a national file that doesn't match the manifest's checksum.
  bool corrupt = false;

  static const _window = {'from': '2026-10-21', 'to': '2026-11-19', 'days': 30};

  Map<String, List<int>> get files {
    List<int> enc(Object o) => utf8.encode(jsonEncode(o));
    final selangor = enc({
      'schema': 1,
      'state': 'Selangor',
      'window': _window,
      'attribution': 'Source: DOSM PriceCatcher (CC BY 4.0)',
      'items': selangorItems,
      'premises': {
        '10203': {
          'name': 'ECONSAVE KOTA KEMUNING',
          'type': 'Pasar Raya / Supermarket',
          'district': 'Petaling',
        },
      },
    });
    final kl = enc({
      'schema': 1,
      'state': 'W.P. Kuala Lumpur',
      'window': _window,
      'attribution': 'Source: DOSM PriceCatcher (CC BY 4.0)',
      'items': klItems,
      'premises': {
        '17764': {
          'name': 'JAYA GROCER ( PEARL SHOPPING GALERY )',
          'type': 'Pasar Raya / Supermarket',
          'district': 'Seputeh',
        },
      },
    });
    final national = enc({
      'schema': 1,
      'window': _window,
      'attribution': 'Source: DOSM PriceCatcher (CC BY 4.0)',
      'items': nationalItems,
    });
    Map<String, Object?> entry(String? state, String path, List<int> b) => {
      'state': state,
      'path': path,
      'bytes': b.length,
      'sha256': sha256.convert(b).toString(),
    };
    final manifest = enc({
      'schema': 1,
      'generatedAt': generatedAt,
      'window': _window,
      'rowsUsed': 1000,
      'files': [
        entry('Selangor', 'selangor.json', selangor),
        entry('W.P. Kuala Lumpur', 'kl.json', kl),
        entry(null, 'national.json', national),
      ],
    });
    return {
      'manifest.json': manifest,
      'selangor.json': selangor,
      'kl.json': kl,
      'national.json': national,
    };
  }

  http.Client get client => MockClient((req) async {
    final path = req.url.pathSegments.last;
    requests.add(path);
    if (failWith != null) return http.Response('', failWith!);
    if (path == 'manifest.json' && req.headers['If-None-Match'] == etag) {
      return http.Response('', 304);
    }
    var body = files[path];
    if (body == null) return http.Response('', 404);
    if (corrupt && path == 'national.json') body = [...body, 32];
    return http.Response.bytes(
      body,
      200,
      headers: {if (path == 'manifest.json') 'etag': etag},
    );
  });
}

/// A client for tests that should never reach a price server.
http.Client offlineClient() =>
    MockClient((_) async => http.Response('offline', 503));
