import 'dart:async';
import 'dart:convert';
import 'dart:io' show SocketException;
import 'dart:typed_data';

import 'package:http/http.dart' as http;

import '../domain/meal_scan.dart';
import 'label_scanner.dart' show imageMimeType;

/// Estimates a meal's nutrition from a photo (Snap Meal, roadmap item 11).
/// The real one goes through the pinggan-scan Worker's /meal route, which
/// tries Gemini Flash, then Flash-Lite; tests use a fake.
abstract interface class MealScanner {
  /// False when this build has no Worker set up: Snap Meal is hidden.
  bool get isAvailable;

  /// [note] is what the user typed, e.g. "half rice, extra egg".
  /// [myDishes] are the names of their dishes, so Gemini can reuse one.
  /// [liteOnly] asks the Worker for Flash-Lite only (the phone's daily
  /// Flash scans are used up, see scan_quota.dart).
  /// Throws [MealScanException].
  Future<MealScan> scan(
    Uint8List jpeg, {
    String? note,
    List<String> myDishes = const [],
    bool liteOnly = false,
  });
}

enum MealScanFailure {
  offline,
  timeout,
  busy,
  notSetUp,
  notFood,
  unreadable,
  limitReached,
}

class MealScanException implements Exception {
  const MealScanException(this.kind, [this.detail]);

  final MealScanFailure kind;

  /// For logs only, never shown.
  final String? detail;

  String get message => switch (kind) {
    MealScanFailure.offline =>
      'No internet. Log it with Ate Out or search instead.',
    MealScanFailure.timeout => 'That took too long. Try again.',
    MealScanFailure.busy =>
      'Scanning is busy or used up for today. Use Ate Out\'s quick '
          'estimate for now.',
    MealScanFailure.notSetUp => 'Scanning isn\'t set up in this build.',
    MealScanFailure.notFood =>
      'That doesn\'t look like a meal. Try a photo of the whole plate.',
    MealScanFailure.unreadable => 'Couldn\'t read the photo. Try again.',
    MealScanFailure.limitReached =>
      'You\'ve used today\'s scans. Try again tomorrow, or use Ate Out\'s '
          'quick estimate for now.',
  };

  @override
  String toString() => 'MealScanException($kind, $detail)';
}

/// Used when the build has no Worker URL or token.
class UnavailableMealScanner implements MealScanner {
  const UnavailableMealScanner();

  @override
  bool get isAvailable => false;

  @override
  Future<MealScan> scan(
    Uint8List jpeg, {
    String? note,
    List<String> myDishes = const [],
    bool liteOnly = false,
  }) async => throw const MealScanException(MealScanFailure.notSetUp);
}

/// Sends the photo to the Worker's /meal route. The Worker adds the Gemini
/// key, picks the model (MEAL_MODELS) and says which one answered in the
/// X-Pinggan-Model header.
class WorkerMealScanner implements MealScanner {
  WorkerMealScanner({
    required this.client,
    required this.url,
    required this.token,
    // A photo can take a while: up to two models in turn at the Worker.
    this.timeout = const Duration(seconds: 60),
  });

  final http.Client client;
  final Uri url;
  final String token;
  final Duration timeout;

  @override
  bool get isAvailable => true;

  @override
  Future<MealScan> scan(
    Uint8List jpeg, {
    String? note,
    List<String> myDishes = const [],
    bool liteOnly = false,
  }) async {
    final body = jsonEncode(
      geminiMealRequest(jpeg, note: note, myDishes: myDishes),
    );
    // No retry here: the Worker already falls back to the second model.
    final res = await _post(body, liteOnly: liteOnly);
    switch (res.statusCode) {
      case 200:
        final scan = parseGeminiMealResponse(
          res.body,
          model: res.headers['x-pinggan-model'],
        );
        if (!scan.isFood) {
          throw const MealScanException(MealScanFailure.notFood);
        }
        if (scan.items.isEmpty || scan.total.kcal <= 0) {
          throw const MealScanException(MealScanFailure.unreadable);
        }
        return scan;
      case 429 || 500 || 502 || 503 || 504:
        throw MealScanException(MealScanFailure.busy, res.body);
      case 401 || 403 || 404:
        throw MealScanException(MealScanFailure.notSetUp, res.body);
      default:
        throw MealScanException(
          MealScanFailure.unreadable,
          'HTTP ${res.statusCode}: ${res.body}',
        );
    }
  }

  Future<http.Response> _post(String body, {required bool liteOnly}) async {
    try {
      return await client
          .post(
            url,
            headers: {
              'Content-Type': 'application/json',
              'X-Pinggan-Token': token,
              if (liteOnly) 'X-Pinggan-Lite': '1',
            },
            body: body,
          )
          .timeout(timeout);
    } on TimeoutException {
      throw const MealScanException(MealScanFailure.timeout);
    } on SocketException catch (e) {
      throw MealScanException(MealScanFailure.offline, '$e');
    } on http.ClientException catch (e) {
      throw MealScanException(MealScanFailure.offline, '$e');
    }
  }
}

const _mealPrompt = '''
You estimate the nutrition of a meal from one photo. The user lives in
Malaysia: expect local dishes (nasi lemak, chicken rice, nasi campur / mixed
rice, char kuey teow, mee goreng, roti canai, laksa, etc.) as well as
home-cooked and Western food.

List each food you can see with your best estimate of its cooked weight in
grams and the calories (kcal), protein, carbohydrate and fat in that weight.
Use the plate, bowl and cutlery to judge sizes. Include cooking oil, gravy,
sambal and coconut milk that typical recipes use. Do not count drinks unless
they are clearly part of the meal.

dishName: a short everyday name for the whole meal, e.g. "Nasi lemak with
fried chicken".
confidence: high, medium or low, for how well the photo shows the portions.
notes: one short sentence on what was hard to judge, or null.
If the photo does not show food, set isFood to false and return no items.
''';

/// The Gemini generateContent body for one meal photo, with a response
/// schema so the answer is JSON in the shape [MealScan.fromJson] reads.
Map<String, Object> geminiMealRequest(
  Uint8List jpeg, {
  String? note,
  List<String> myDishes = const [],
}) {
  final extra = StringBuffer();
  final n = note?.trim() ?? '';
  if (n.isNotEmpty) {
    extra.writeln(
      'The user says about this meal: "$n". Trust this over the photo.',
    );
  }
  if (myDishes.isNotEmpty) {
    extra.writeln(
      'Dishes this user has logged before: '
      '${myDishes.take(60).map((d) => '"$d"').join(', ')}. If the meal is '
      'one of these, use exactly that name as dishName.',
    );
  }
  Map<String, Object> number() => {'type': 'NUMBER'};
  return {
    'contents': [
      {
        'role': 'user',
        'parts': [
          {
            'inline_data': {
              'mime_type': imageMimeType(jpeg),
              'data': base64Encode(jpeg),
            },
          },
          {'text': '$_mealPrompt\n$extra'},
        ],
      },
    ],
    'generationConfig': {
      // Little thinking: much faster on a photo, and a portion guess gains
      // little from long reasoning. Gemini 3.x defaults to medium, which
      // made scans run past the time limit. Temperature is left at
      // Google's default, as their Gemini 3 guide asks.
      'thinkingConfig': {'thinkingLevel': 'low'},
      'responseMimeType': 'application/json',
      'responseSchema': {
        'type': 'OBJECT',
        'properties': {
          'isFood': {'type': 'BOOLEAN'},
          'dishName': {'type': 'STRING'},
          'items': {
            'type': 'ARRAY',
            'items': {
              'type': 'OBJECT',
              'properties': {
                'name': {'type': 'STRING'},
                'grams': number(),
                'kcal': number(),
                'proteinG': number(),
                'carbG': number(),
                'fatG': number(),
              },
              'required': [
                'name',
                'grams',
                'kcal',
                'proteinG',
                'carbG',
                'fatG',
              ],
            },
          },
          'confidence': {
            'type': 'STRING',
            'enum': ['high', 'medium', 'low'],
          },
          'notes': {'type': 'STRING', 'nullable': true},
        },
        'required': ['isFood', 'dishName', 'items', 'confidence'],
      },
    },
  };
}

/// Reads Gemini's generateContent answer. Throws [MealScanException] when
/// it was blocked or isn't the JSON asked for.
MealScan parseGeminiMealResponse(String body, {String? model}) {
  try {
    final json = jsonDecode(body) as Map<String, dynamic>;
    final candidates = json['candidates'] as List?;
    if (candidates == null || candidates.isEmpty) {
      throw MealScanException(
        MealScanFailure.unreadable,
        'no candidates: ${json['promptFeedback']}',
      );
    }
    final parts =
        ((candidates.first as Map<String, dynamic>)['content']
                as Map<String, dynamic>?)?['parts']
            as List? ??
        const [];
    final text = [
      for (final p in parts)
        if ((p as Map<String, dynamic>)['text'] case final String t) t,
    ].join().trim();
    final unfenced = text.startsWith('```')
        ? text.substring(text.indexOf('\n') + 1, text.lastIndexOf('```'))
        : text;
    return MealScan.fromJson(
      jsonDecode(unfenced) as Map<String, dynamic>,
      model: model,
    );
  } on MealScanException {
    rethrow;
  } catch (e) {
    throw MealScanException(MealScanFailure.unreadable, '$e');
  }
}
