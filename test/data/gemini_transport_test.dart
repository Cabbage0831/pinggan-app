import 'dart:async';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:pinggan_app/data/database.dart';
import 'package:pinggan_app/data/gemini_transport.dart';
import 'package:pinggan_app/data/scan_quota.dart';

import '../support/fake_gemini.dart';

Matcher failsWith(GeminiFailure kind) =>
    throwsA(isA<GeminiException>().having((e) => e.kind, 'kind', kind));

/// What Google answered on 23 Dec 2026 to a made-up key of each format.
const _badOldKey =
    '{"error":{"code":400,"status":"INVALID_ARGUMENT",'
    '"details":[{"reason":"API_KEY_INVALID"}]}}';
const _badNewKey =
    '{"error":{"code":401,"status":"UNAUTHENTICATED",'
    '"details":[{"reason":"ACCESS_TOKEN_TYPE_UNSUPPORTED"}]}}';

void main() {
  group('WorkerTransport', () {
    WorkerTransport worker(MockClientHandler handler, {String? url}) =>
        WorkerTransport(
          client: MockClient(handler),
          url: url ?? 'https://scan.example',
          token: 'secret',
          timeout: const Duration(milliseconds: 50),
        );

    test('posts to the route with the token and says who answered', () async {
      final sent = <http.Request>[];
      final t = worker((req) async {
        sent.add(req);
        return http.Response(
          'answer',
          200,
          headers: {'x-pinggan-model': geminiFlashLite},
        );
      }, url: 'https://scan.example/');
      expect(await t.send(ScanRoute.label, 'photo'), (
        body: 'answer',
        model: geminiFlashLite,
      ));
      await t.send(ScanRoute.meal, 'photo');
      expect(sent.map((r) => '${r.method} ${r.url}'), [
        'POST https://scan.example/scan',
        'POST https://scan.example/meal',
      ]);
      expect(sent.first.headers['X-Pinggan-Token'], 'secret');
      expect(sent.first.body, 'photo');
    });

    test('maps failures', () async {
      for (final (code, kind) in [
        (429, GeminiFailure.busy),
        (500, GeminiFailure.busy),
        (503, GeminiFailure.busy),
        (401, GeminiFailure.notSetUp),
        (403, GeminiFailure.notSetUp),
        (404, GeminiFailure.notSetUp),
        (400, GeminiFailure.badRequest),
        (413, GeminiFailure.badRequest),
      ]) {
        await expectLater(
          worker((_) async => http.Response('', code)).send(ScanRoute.meal, ''),
          failsWith(kind),
          reason: '$code',
        );
      }
      await expectLater(
        worker((_) async => throw http.ClientException('no network'))
            .send(ScanRoute.meal, ''),
        failsWith(GeminiFailure.offline),
      );
      await expectLater(
        worker((_) async {
          await Future<void>.delayed(const Duration(milliseconds: 200));
          return http.Response('', 200);
        }).send(ScanRoute.meal, ''),
        failsWith(GeminiFailure.timeout),
      );
    });
  });

  group('OwnKeyTransport', () {
    /// Answers each model with its status, and records what was asked.
    (OwnKeyTransport, List<http.Request>) own(
      int lite, [
      int flash = 200,
      String body = 'answer',
    ]) {
      final sent = <http.Request>[];
      final client = MockClient((req) async {
        sent.add(req);
        return http.Response(
          body,
          req.url.path.contains(geminiFlashLite) ? lite : flash,
        );
      });
      return (OwnKeyTransport(client: client, apiKey: 'AQ.mine'), sent);
    }

    test(
      'asks Flash-Lite first, straight from Google, for both kinds',
      () async {
        for (final route in ScanRoute.values) {
          final (t, sent) = own(200);
          expect((await t.send(route, 'photo')).model, geminiFlashLite);
          final req = sent.single;
          expect(
            '${req.url}',
            'https://generativelanguage.googleapis.com/v1beta/models/'
                '$geminiFlashLite:generateContent',
          );
          expect(req.headers['x-goog-api-key'], 'AQ.mine');
          expect(req.body, 'photo');
        }
      },
    );

    test('falls back to Flash when Flash-Lite is used up or gone', () async {
      for (final code in [429, 500, 503, 404]) {
        final (t, sent) = own(code);
        expect((await t.send(ScanRoute.meal, '')).model, geminiFlash);
        expect(sent, hasLength(2));
      }
    });

    /// A transport whose [silent] models take the request and never answer.
    /// [aborted] gets the models whose request was stopped.
    (OwnKeyTransport, List<String>) withSilent(
      Set<String> silent, {
      int limitMs = 20,
      int laterStatus = 200,
      List<String>? aborted,
    }) {
      final asked = <String>[];
      final client = MockClient.streaming((req, _) async {
        final model = req.url.pathSegments.last.split(':').first;
        asked.add(model);
        if (silent.contains(model)) {
          await (req as http.Abortable).abortTrigger;
          aborted?.add(model);
          throw http.RequestAbortedException(req.url);
        }
        return http.StreamedResponse(Stream.value([]), laterStatus);
      });
      final transport = OwnKeyTransport(
        client: client,
        apiKey: 'AQ.mine',
        timeout: const Duration(milliseconds: 200),
        modelLimit: Duration(milliseconds: limitMs),
      );
      return (transport, asked);
    }

    test('a model that never answers leaves time for the next one', () async {
      final aborted = <String>[];
      final (t, asked) = withSilent({geminiFlashLite}, aborted: aborted);
      expect((await t.send(ScanRoute.meal, '')).model, geminiFlash);
      expect(asked, [geminiFlashLite, geminiFlash]);
      expect(aborted, [geminiFlashLite]);
    });

    test('no model answering is a timeout', () async {
      final (t, asked) = withSilent({geminiFlashLite, geminiFlash});
      await expectLater(
        t.send(ScanRoute.meal, ''),
        failsWith(GeminiFailure.timeout),
      );
      expect(asked, hasLength(2));
    });

    test('a silent model, then a busy one, is busy', () async {
      final (t, _) = withSilent({geminiFlashLite}, laterStatus: 429);
      await expectLater(
        t.send(ScanRoute.meal, ''),
        failsWith(GeminiFailure.busy),
      );
    });

    test('no model is asked once the whole scan is out of time', () async {
      final (t, asked) = withSilent({geminiFlashLite}, limitMs: 400);
      await expectLater(
        t.send(ScanRoute.meal, ''),
        failsWith(GeminiFailure.timeout),
      );
      await Future<void>.delayed(const Duration(milliseconds: 300));
      expect(asked, [geminiFlashLite]);
    });

    test('both used up is busy', () async {
      final (t, _) = own(429, 429);
      await expectLater(
        t.send(ScanRoute.meal, ''),
        failsWith(GeminiFailure.busy),
      );
    });

    test('a key no header can carry is rejected, not sent', () async {
      // dart:io throws a FormatException for these; MockClient wouldn't.
      for (final key in ['…WXYZ', 'AQ.abc\ndef', 'AQ.a b', '']) {
        final sent = <http.Request>[];
        final t = OwnKeyTransport(
          client: MockClient((req) async {
            sent.add(req);
            return http.Response('answer', 200);
          }),
          apiKey: key,
        );
        await expectLater(
          t.send(ScanRoute.meal, ''),
          failsWith(GeminiFailure.keyRejected),
          reason: key,
        );
        expect(sent, isEmpty);
      }
    });

    test('a rejected key says so, without trying the next model', () async {
      for (final (code, body) in [
        (400, _badOldKey),
        (401, _badNewKey),
        (403, '{}'),
      ]) {
        final (t, sent) = own(code, 200, body);
        await expectLater(
          t.send(ScanRoute.meal, ''),
          failsWith(GeminiFailure.keyRejected),
        );
        expect(sent, hasLength(1));
      }
    });

    test('another 400 is not blamed on the key', () async {
      final (t, _) = own(400, 200, '{"error":{"status":"INVALID_ARGUMENT"}}');
      await expectLater(
        t.send(ScanRoute.meal, ''),
        failsWith(GeminiFailure.badRequest),
      );
    });

    test('testing a key spends no Flash scan', () async {
      final asked = <String>[];
      await checkGeminiKey(
        MockClient((req) async {
          asked.add(req.url.path);
          return http.Response('{}', 200);
        }),
        'AQ.mine',
      );
      expect(asked.single, contains(geminiFlashLite));
    });
  });

  group('CappedTransport', () {
    late AppDatabase db;
    late DateTime now;
    late ScanQuota quota;
    setUp(() {
      db = AppDatabase(NativeDatabase.memory());
      now = DateTime(2026, 12, 12, 9);
      quota = ScanQuota(db, now: () => now);
    });
    tearDown(() => db.close());

    test('label and meal scans share one daily count', () async {
      final inner = FakeTransport();
      final capped = CappedTransport(inner, quota);
      for (var i = 0; i < scansPerDay; i++) {
        await capped.send(ScanRoute.values[i % 2], '');
      }
      expect(await quota.usedToday(), scansPerDay);
      for (final route in ScanRoute.values) {
        await expectLater(
          capped.send(route, ''),
          failsWith(GeminiFailure.limitReached),
        );
      }
      // Stopped before anything was sent.
      expect(inner.sent, hasLength(scansPerDay));
    });

    test('scans Gemini never answered are given back', () async {
      Future<void> failing(GeminiFailure kind) => expectLater(
        CappedTransport(
          FakeTransport(error: GeminiException(kind)),
          quota,
        ).send(ScanRoute.meal, ''),
        failsWith(kind),
      );
      await failing(GeminiFailure.offline);
      await failing(GeminiFailure.timeout);
      await failing(GeminiFailure.busy);
      await failing(GeminiFailure.notSetUp);
      expect(await quota.usedToday(), 0);
      // Gemini looked at it, so it counts.
      await failing(GeminiFailure.badRequest);
      expect(await quota.usedToday(), 1);
    });

    test('one that fails after midnight leaves the new day alone', () async {
      now = DateTime(2026, 12, 12, 23, 59);
      final capped = CappedTransport(
        FakeTransport(
          onSend: () async {
            now = DateTime(2026, 12, 13, 0, 1);
            await quota.book(); // The new day's first scan.
          },
          error: const GeminiException(GeminiFailure.offline),
        ),
        quota,
      );
      await expectLater(
        capped.send(ScanRoute.meal, ''),
        failsWith(GeminiFailure.offline),
      );
      expect(await quota.usedToday(), 1);
    });
  });

  group('RoutedTransport', () {
    test('uses the key when there is one, else the Worker', () async {
      String? key;
      final own = FakeTransport(), shared = FakeTransport();
      final keys = <String>[];
      final routed = RoutedTransport(
        readKey: () async => key,
        own: (k) {
          keys.add(k);
          return own;
        },
        shared: shared,
      );
      await routed.send(ScanRoute.meal, 'a');
      expect((own.sent.length, shared.sent.length), (0, 1));
      key = 'AQ.mine';
      await routed.send(ScanRoute.label, 'b');
      expect((own.sent.length, shared.sent.length), (1, 1));
      expect(keys, ['AQ.mine']);
    });

    test('a rejected key is not swapped for the Worker', () async {
      final shared = FakeTransport();
      final routed = RoutedTransport(
        readKey: () async => 'AQ.mine',
        own: (_) => FakeTransport(
          error: const GeminiException(GeminiFailure.keyRejected),
        ),
        shared: shared,
      );
      await expectLater(
        routed.send(ScanRoute.meal, ''),
        failsWith(GeminiFailure.keyRejected),
      );
      expect(shared.sent, isEmpty);
    });

    test('neither key nor Worker is not set up', () async {
      final routed = RoutedTransport(
        readKey: () async => null,
        own: (_) => FakeTransport(),
        shared: null,
      );
      await expectLater(
        routed.send(ScanRoute.meal, ''),
        failsWith(GeminiFailure.notSetUp),
      );
    });
  });
}
