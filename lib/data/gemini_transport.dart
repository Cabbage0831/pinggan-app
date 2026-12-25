import 'dart:async';
import 'dart:convert';
import 'dart:io' show SocketException;

import 'package:http/http.dart' as http;

import 'scan_quota.dart';

/// What a scan is of. The Worker has a path for each.
enum ScanRoute {
  label('scan'),
  meal('meal');

  const ScanRoute(this.path);
  final String path;
}

/// Gemini's answer, and which model gave it (null when it wasn't said).
typedef GeminiReply = ({String body, String? model});

/// Gets a generateContent body to Gemini and its answer back. The scanners
/// write the body and read the answer; they don't know which way it went.
abstract interface class GeminiTransport {
  /// Throws [GeminiException].
  Future<GeminiReply> send(ScanRoute route, String body);
}

enum GeminiFailure {
  offline,
  timeout,

  /// Every model was busy or out of free quota.
  busy,

  /// The build has no Worker, or the Worker refused the app.
  notSetUp,

  /// This phone's shared scans are used up for today.
  limitReached,

  /// Google didn't accept the user's own key.
  keyRejected,

  /// Gemini couldn't do anything with the request.
  badRequest,
}

class GeminiException implements Exception {
  const GeminiException(this.kind, [this.detail]);

  final GeminiFailure kind;

  /// For logs only, never shown.
  final String? detail;

  @override
  String toString() => 'GeminiException($kind, $detail)';
}

/// Runs [job], turning network trouble into a [GeminiException].
Future<T> _online<T>(Duration timeout, Future<T> Function() job) async {
  try {
    return await job().timeout(timeout);
  } on TimeoutException {
    throw const GeminiException(GeminiFailure.timeout);
  } on SocketException catch (e) {
    throw GeminiException(GeminiFailure.offline, '$e');
  } on http.ClientException catch (e) {
    throw GeminiException(GeminiFailure.offline, '$e');
  }
}

/// A photo can take a while: up to two models in turn.
const _scanTimeout = Duration(seconds: 60);

/// Through the pinggan-scan Worker, which adds the shared Gemini key, picks
/// the model and says which one answered in the X-Pinggan-Model header.
class WorkerTransport implements GeminiTransport {
  WorkerTransport({
    required this.client,
    required String url,
    required this.token,
    this.timeout = _scanTimeout,
  }) : _base = url.endsWith('/') ? url.substring(0, url.length - 1) : url;

  final http.Client client;
  final String _base;
  final String token;
  final Duration timeout;

  @override
  Future<GeminiReply> send(ScanRoute route, String body) async {
    // No retry here: the Worker already falls back to the second model.
    final res = await _online(
      timeout,
      () => client.post(
        Uri.parse('$_base/${route.path}'),
        headers: {'Content-Type': 'application/json', 'X-Pinggan-Token': token},
        body: body,
      ),
    );
    return switch (res.statusCode) {
      200 => (body: res.body, model: res.headers['x-pinggan-model']),
      429 || >= 500 => throw GeminiException(GeminiFailure.busy, res.body),
      401 ||
      403 ||
      404 => throw GeminiException(GeminiFailure.notSetUp, res.body),
      _ => throw GeminiException(
        GeminiFailure.badRequest,
        'HTTP ${res.statusCode}: ${res.body}',
      ),
    };
  }
}

/// Free models, by their Gemini API names.
const geminiFlash = 'gemini-3.6-flash';
const geminiFlashLite = 'gemini-3.5-flash-lite';

/// How long a model gets when there is another one to try, the photo's upload
/// included. Flash-Lite took up to 4 s when measured (docs/adr/0009).
const _modelLimit = Duration(seconds: 20);

/// Straight to Gemini with the user's own key: Flash-Lite first, then Flash
/// (docs/adr/0009).
class OwnKeyTransport implements GeminiTransport {
  OwnKeyTransport({
    required this.client,
    required this.apiKey,
    this.models = const [geminiFlashLite, geminiFlash],
    this.timeout = _scanTimeout,
    this.modelLimit = _modelLimit,
  });

  final http.Client client;
  final String apiKey;

  /// Tried in order: the next one is used when a model is busy, out of
  /// quota, gone, or hasn't answered within [modelLimit].
  final List<String> models;

  /// For the whole scan. The last model gets all that's left of it.
  final Duration timeout;
  final Duration modelLimit;

  /// What a header can carry. Anything else (e.g. the "…" of a key copied
  /// in its shortened form) makes the HTTP client throw before sending.
  static final _sendable = RegExp(r'^[\x21-\x7E]+$');

  @override
  Future<GeminiReply> send(ScanRoute route, String body) async {
    if (!_sendable.hasMatch(apiKey)) {
      throw const GeminiException(
        GeminiFailure.keyRejected,
        'characters a header cannot carry',
      );
    }
    return _online(timeout, () => _firstAnswer(body));
  }

  Future<GeminiReply> _firstAnswer(String body) async {
    final watch = Stopwatch()..start();
    var last = '';
    for (final (i, model) in models.indexed) {
      final left = timeout - watch.elapsed;
      final isLastChance = i == models.length - 1 || left <= modelLimit;
      final http.Response res;
      try {
        res = await _ask(model, body, isLastChance ? left : modelLimit);
      } on TimeoutException {
        if (isLastChance) rethrow;
        last = '$model took over ${modelLimit.inSeconds} s';
        continue;
      }
      switch (res.statusCode) {
        case 200:
          return (body: res.body, model: model);
        case 404 || 429 || >= 500:
          last = 'HTTP ${res.statusCode}: ${res.body}';
        case 401 || 403:
          throw GeminiException(GeminiFailure.keyRejected, res.body);
        case 400 when res.body.contains('API_KEY_INVALID'):
          throw GeminiException(GeminiFailure.keyRejected, res.body);
        default:
          throw GeminiException(
            GeminiFailure.badRequest,
            'HTTP ${res.statusCode}: ${res.body}',
          );
      }
    }
    throw GeminiException(GeminiFailure.busy, last);
  }

  /// Throws [TimeoutException] after [limit], and stops the request, so a
  /// photo still uploading doesn't slow the next model's down.
  Future<http.Response> _ask(String model, String body, Duration limit) async {
    final done = Completer<void>();
    final request =
        http.AbortableRequest(
            'POST',
            Uri.https(
              'generativelanguage.googleapis.com',
              '/v1beta/models/$model:generateContent',
            ),
            abortTrigger: done.future,
          )
          // In a header, so the key is never part of a URL.
          ..headers.addAll({
            'Content-Type': 'application/json',
            'x-goog-api-key': apiKey,
          })
          ..body = body;
    try {
      return await client
          .send(request)
          .then(http.Response.fromStream)
          .timeout(limit);
    } finally {
      done.complete();
    }
  }
}

/// Keeps [inner] within this phone's daily limit (scan_quota.dart).
class CappedTransport implements GeminiTransport {
  CappedTransport(this.inner, this.quota);

  final GeminiTransport inner;
  final ScanQuota quota;

  @override
  Future<GeminiReply> send(ScanRoute route, String body) async {
    final day = await quota.book();
    if (day == null) throw const GeminiException(GeminiFailure.limitReached);
    try {
      return await inner.send(route, body);
    } on GeminiException catch (e) {
      // Gemini never answered, so the scan isn't counted.
      if (const {
        GeminiFailure.offline,
        GeminiFailure.timeout,
        GeminiFailure.busy,
        GeminiFailure.notSetUp,
      }.contains(e.kind)) {
        await quota.refund(day);
      }
      rethrow;
    }
  }
}

/// Picks the way for each scan: the user's own key when there is one, else
/// the [shared] Worker (null in a build without one). A key Google rejects
/// is reported, not quietly swapped for the shared one.
class RoutedTransport implements GeminiTransport {
  RoutedTransport({
    required this.readKey,
    required this.own,
    required this.shared,
  });

  final Future<String?> Function() readKey;
  final GeminiTransport Function(String apiKey) own;
  final GeminiTransport? shared;

  @override
  Future<GeminiReply> send(ScanRoute route, String body) async {
    final key = await readKey();
    if (key != null) return own(key).send(route, body);
    final worker = shared;
    if (worker == null) throw const GeminiException(GeminiFailure.notSetUp);
    return worker.send(route, body);
  }
}

/// Asks Gemini for one word, to see whether [apiKey] can really be used:
/// looking a model up would pass even when the key can't generate. Uses
/// Flash-Lite, so it doesn't cost one of the few Flash scans.
/// Throws [GeminiException].
Future<void> checkGeminiKey(http.Client client, String apiKey) =>
    OwnKeyTransport(
      client: client,
      apiKey: apiKey,
      models: const [geminiFlashLite],
      timeout: const Duration(seconds: 20),
    ).send(
      ScanRoute.label,
      jsonEncode({
        'contents': [
          {
            'role': 'user',
            'parts': [
              {'text': 'Reply with OK.'},
            ],
          },
        ],
        'generationConfig': {
          'thinkingConfig': {'thinkingLevel': 'low'},
        },
      }),
    );
