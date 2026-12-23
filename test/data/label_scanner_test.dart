import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:pinggan_app/data/label_scanner.dart';

import '../support/json_path.dart';

/// A Gemini generateContent answer whose text is [json].
String geminiAnswer(Object json) => jsonEncode({
  'candidates': [
    {
      'content': {
        'parts': [
          {'text': jsonEncode(json)},
        ],
      },
    },
  ],
});

const _label = {
  'isNutritionLabel': true,
  'unit': 'g',
  'per100': {
    'energy': 400,
    'energyUnit': 'kcal',
    'protein': 20,
    'carbohydrate': 50,
    'fat': 13,
  },
  'perServing': null,
};

void main() {
  final photo = Uint8List.fromList([0xFF, 0xD8, 0xFF, 1, 2, 3]);

  WorkerLabelScanner scanner(MockClientHandler handler) => WorkerLabelScanner(
    client: MockClient(handler),
    url: Uri.parse('https://scan.example/scan'),
    token: 'secret',
  );

  Future<LabelScanFailure> failure(MockClientHandler handler) async {
    try {
      await scanner(handler).scan(photo);
    } on LabelScanException catch (e) {
      return e.kind;
    }
    fail('no exception');
  }

  test('sends the photo, prompt and schema with the token', () async {
    late http.Request sent;
    final scan = await scanner((request) async {
      sent = request;
      return http.Response(geminiAnswer(_label), 200);
    }).scan(photo);

    expect(sent.method, 'POST');
    expect(sent.url.toString(), 'https://scan.example/scan');
    expect(sent.headers['X-Pinggan-Token'], 'secret');
    final body = jsonDecode(sent.body) as Map<String, dynamic>;
    final parts = jsonAt(body, ['contents', 0, 'parts']);
    expect(jsonAt(parts, [0, 'inline_data', 'mime_type']), 'image/jpeg');
    expect(jsonAt(parts, [0, 'inline_data', 'data']), base64Encode(photo));
    expect(jsonAt(parts, [1, 'text']), contains('Karbohidrat'));
    final config = body['generationConfig'] as Map<String, dynamic>;
    expect(config['responseMimeType'], 'application/json');
    expect(config['temperature'], 0);
    expect(jsonAt(config, ['thinkingConfig', 'thinkingLevel']), 'low');
    expect(
      (jsonAt(config, ['responseSchema', 'properties'])! as Map).keys,
      containsAll(['isNutritionLabel', 'per100', 'perServing']),
    );

    expect(scan.per100g?.energy, 400);
    expect(scan.per100g?.carbG, 50);
  });

  test('reads an answer wrapped in a code fence', () async {
    final body = jsonEncode({
      'candidates': [
        {
          'content': {
            'parts': [
              {'text': '```json\n${jsonEncode(_label)}\n```'},
            ],
          },
        },
      ],
    });
    final scan = await scanner((_) async => http.Response(body, 200))
        .scan(photo);
    expect(scan.per100g?.proteinG, 20);
  });

  test('maps failures', () async {
    expect(
      await failure(
        (_) async =>
            http.Response(geminiAnswer({'isNutritionLabel': false}), 200),
      ),
      LabelScanFailure.notALabel,
    );
    expect(
      await failure(
        (_) async => http.Response(
          geminiAnswer({'isNutritionLabel': true, 'per100': null}),
          200,
        ),
      ),
      LabelScanFailure.unreadable,
    );
    expect(
      await failure((_) async => http.Response('{"candidates":[]}', 200)),
      LabelScanFailure.unreadable,
    );
    expect(
      await failure((_) async => http.Response('not json', 200)),
      LabelScanFailure.unreadable,
    );
    for (final code in [429, 500, 503]) {
      expect(
        await failure((_) async => http.Response('{}', code)),
        LabelScanFailure.busy,
      );
    }
    for (final code in [401, 403, 404]) {
      expect(
        await failure((_) async => http.Response('{}', code)),
        LabelScanFailure.notSetUp,
      );
    }
    expect(
      await failure((_) async => http.Response('{}', 400)),
      LabelScanFailure.unreadable,
    );
    expect(
      await failure((_) async => throw http.ClientException('no network')),
      LabelScanFailure.offline,
    );
  });

  test('times out', () async {
    final slow = WorkerLabelScanner(
      client: MockClient((_) async {
        await Future<void>.delayed(const Duration(milliseconds: 200));
        return http.Response('{}', 200);
      }),
      url: Uri.parse('https://scan.example/scan'),
      token: 'secret',
      timeout: const Duration(milliseconds: 20),
    );
    await expectLater(
      slow.scan(photo),
      throwsA(
        isA<LabelScanException>().having(
          (e) => e.kind,
          'kind',
          LabelScanFailure.timeout,
        ),
      ),
    );
  });

  test('picks the mime type from the bytes', () {
    expect(imageMimeType(photo), 'image/jpeg');
    expect(
      imageMimeType(Uint8List.fromList([0x89, 0x50, 0x4E, 0x47, 0, 0])),
      'image/png',
    );
  });

  test('the stub says it is not set up', () async {
    const stub = UnavailableLabelScanner();
    expect(stub.isAvailable, isFalse);
    await expectLater(stub.scan(photo), throwsA(isA<LabelScanException>()));
  });
}
