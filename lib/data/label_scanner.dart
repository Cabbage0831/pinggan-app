import 'dart:async';
import 'dart:convert';
import 'dart:io' show SocketException;
import 'dart:typed_data';

import 'package:http/http.dart' as http;

import '../domain/label_scan.dart';

/// Reads a nutrition label from a photo (FR-LOG-12, roadmap item 10). The
/// real one goes through the pinggan-scan Worker to Gemini; tests use a fake.
abstract interface class LabelScanner {
  /// False when this build has no Worker set up: the Scan button is hidden.
  bool get isAvailable;

  /// Throws [LabelScanException].
  Future<LabelScan> scan(Uint8List jpeg);
}

enum LabelScanFailure {
  offline,
  timeout,
  busy,
  notSetUp,
  notALabel,
  unreadable,
  limitReached,
}

class LabelScanException implements Exception {
  const LabelScanException(this.kind, [this.detail]);

  final LabelScanFailure kind;

  /// For logs only, never shown.
  final String? detail;

  String get message => switch (kind) {
    LabelScanFailure.offline =>
      'No internet. Type the label in, or try again when you\'re online.',
    LabelScanFailure.timeout => 'That took too long. Try again.',
    LabelScanFailure.busy =>
      'Scanning is busy or used up for today. Type the label in for now.',
    LabelScanFailure.notSetUp => 'Scanning isn\'t set up in this build.',
    LabelScanFailure.notALabel =>
      'That doesn\'t look like a nutrition label. Try a closer photo of the '
          'panel.',
    LabelScanFailure.unreadable =>
      'Couldn\'t read the label. Try a sharper photo with less glare.',
    LabelScanFailure.limitReached =>
      'You\'ve used today\'s scans. Type the label in, or try again '
          'tomorrow.',
  };

  @override
  String toString() => 'LabelScanException($kind, $detail)';
}

/// Used when the build has no Worker URL or token.
class UnavailableLabelScanner implements LabelScanner {
  const UnavailableLabelScanner();

  @override
  bool get isAvailable => false;

  @override
  Future<LabelScan> scan(Uint8List jpeg) async =>
      throw const LabelScanException(LabelScanFailure.notSetUp);
}

/// Sends the photo to the pinggan-scan Worker, which adds the Gemini key and
/// picks the model (pinggan-scan-worker/, GEMINI_SCAN_PLAN.md 5b).
class WorkerLabelScanner implements LabelScanner {
  WorkerLabelScanner({
    required this.client,
    required this.url,
    required this.token,
    // Up to two models in turn at the Worker.
    this.timeout = const Duration(seconds: 45),
  });

  final http.Client client;
  final Uri url;
  final String token;
  final Duration timeout;

  @override
  bool get isAvailable => true;

  @override
  Future<LabelScan> scan(Uint8List jpeg) async {
    final http.Response res;
    try {
      res = await client
          .post(
            url,
            headers: {
              'Content-Type': 'application/json',
              'X-Pinggan-Token': token,
            },
            body: jsonEncode(geminiScanRequest(jpeg)),
          )
          .timeout(timeout);
    } on TimeoutException {
      throw const LabelScanException(LabelScanFailure.timeout);
    } on SocketException catch (e) {
      throw LabelScanException(LabelScanFailure.offline, '$e');
    } on http.ClientException catch (e) {
      throw LabelScanException(LabelScanFailure.offline, '$e');
    }
    switch (res.statusCode) {
      case 200:
        final scan = parseGeminiResponse(res.body);
        if (!scan.isNutritionLabel) {
          throw const LabelScanException(LabelScanFailure.notALabel);
        }
        if (!scan.hasValues) {
          throw const LabelScanException(LabelScanFailure.unreadable);
        }
        return scan;
      case 429 || 500 || 502 || 503 || 504:
        throw LabelScanException(LabelScanFailure.busy, res.body);
      case 401 || 403 || 404:
        throw LabelScanException(LabelScanFailure.notSetUp, res.body);
      default:
        throw LabelScanException(
          LabelScanFailure.unreadable,
          'HTTP ${res.statusCode}: ${res.body}',
        );
    }
  }
}

const _labelPrompt = '''
You read nutrition information panels on food and drink packs sold in Malaysia.
Labels may be in English, Malay or both: Tenaga = energy, Protein = protein,
Karbohidrat = carbohydrate, Lemak = fat, Gula = sugar, Serat/Serabut/Serat
dietari = fibre, Natrium = sodium, Garam = salt, Saiz hidangan = serving size,
Hidangan per bekas = servings per pack, Kandungan bersih/Berat bersih = net
contents.

Copy only numbers printed on the label. Do not estimate or calculate. If a
value is not printed or you cannot read it, use null and add its name to
"unreadable" if you could see it but not read it.

Fill "per100" from the per 100 g / per 100 ml column and "perServing" from the
per serving column, each only if that column is printed. For energy give the
number and its unit as printed; if both kcal and kJ are printed, give kcal.
Sodium in mg; if only salt is printed, give saltG instead.
servingSize and netContents are numbers in g (or ml for drinks; then set unit
to "ml"). servingDescription is the serving's own words, e.g. "1 slice" or
"2 biscuits", without the weight.
productName and brand only if printed in the photo.
If the photo is not a nutrition label, set isNutritionLabel to false.
''';

Map<String, Object> _number() => {'type': 'NUMBER', 'nullable': true};
Map<String, Object> _string() => {'type': 'STRING', 'nullable': true};

Map<String, Object> _column() => {
  'type': 'OBJECT',
  'nullable': true,
  'properties': {
    'energy': _number(),
    'energyUnit': {
      'type': 'STRING',
      'enum': ['kcal', 'kJ'],
      'nullable': true,
    },
    'protein': _number(),
    'carbohydrate': _number(),
    'fat': _number(),
    'sugar': _number(),
    'fibre': _number(),
    'sodiumMg': _number(),
    'saltG': _number(),
  },
  'required': ['energy', 'energyUnit', 'protein', 'carbohydrate', 'fat'],
};

/// The Gemini generateContent body for one label photo, with a response
/// schema so the answer is always JSON in the shape [LabelScan.fromJson]
/// reads.
Map<String, Object> geminiScanRequest(Uint8List jpeg) => {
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
        {'text': _labelPrompt},
      ],
    },
  ],
  'generationConfig': {
    'temperature': 0,
    // Copying numbers needs little thinking, and Flash defaults to medium,
    // which is slow on a photo.
    'thinkingConfig': {'thinkingLevel': 'low'},
    'responseMimeType': 'application/json',
    'responseSchema': {
      'type': 'OBJECT',
      'properties': {
        'isNutritionLabel': {'type': 'BOOLEAN'},
        'productName': _string(),
        'brand': _string(),
        'servingDescription': _string(),
        'servingSize': _number(),
        'netContents': _number(),
        'unit': {
          'type': 'STRING',
          'enum': ['g', 'ml'],
        },
        'per100': _column(),
        'perServing': _column(),
        'unreadable': {
          'type': 'ARRAY',
          'items': {'type': 'STRING'},
        },
      },
      'required': ['isNutritionLabel', 'unit', 'per100', 'perServing'],
    },
  },
};

/// The picker gives JPEG, but a photo from the gallery can stay PNG or WebP.
String imageMimeType(Uint8List b) {
  if (b.length > 4 && b[0] == 0x89 && b[1] == 0x50) return 'image/png';
  if (b.length > 12 && b[8] == 0x57 && b[9] == 0x45) return 'image/webp';
  return 'image/jpeg';
}

/// Reads Gemini's generateContent answer. Throws [LabelScanException] when
/// it was blocked or isn't the JSON asked for.
LabelScan parseGeminiResponse(String body) {
  try {
    final json = jsonDecode(body) as Map<String, dynamic>;
    final candidates = json['candidates'] as List?;
    if (candidates == null || candidates.isEmpty) {
      throw LabelScanException(
        LabelScanFailure.unreadable,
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
    ].join();
    return LabelScan.fromJson(
      jsonDecode(_stripFence(text)) as Map<String, dynamic>,
    );
  } on LabelScanException {
    rethrow;
  } catch (e) {
    throw LabelScanException(LabelScanFailure.unreadable, '$e');
  }
}

/// Removes a ```json fence, in case the model adds one.
String _stripFence(String text) {
  final t = text.trim();
  if (!t.startsWith('```')) return t;
  final start = t.indexOf('\n');
  final end = t.lastIndexOf('```');
  return end > start ? t.substring(start + 1, end).trim() : t;
}
