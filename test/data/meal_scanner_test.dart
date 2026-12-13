import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:pinggan_app/data/meal_scanner.dart';

import '../support/json_path.dart';
import 'label_scanner_test.dart' show geminiAnswer;

const _meal = {
  'isFood': true,
  'dishName': 'Chicken rice',
  'items': [
    {
      'name': 'Rice',
      'grams': 250,
      'kcal': 400,
      'proteinG': 8,
      'carbG': 80,
      'fatG': 6,
    },
    {
      'name': 'Roast chicken',
      'grams': 100,
      'kcal': 200,
      'proteinG': 25,
      'carbG': 0,
      'fatG': 11,
    },
  ],
  'confidence': 'high',
};

void main() {
  final photo = Uint8List.fromList([0xFF, 0xD8, 0xFF, 1, 2, 3]);

  WorkerMealScanner scanner(MockClientHandler handler) => WorkerMealScanner(
    client: MockClient(handler),
    url: Uri.parse('https://scan.example/meal'),
    token: 'secret',
  );

  test('liteOnly asks the Worker for Flash-Lite only', () async {
    late http.Request sent;
    await scanner((req) async {
      sent = req;
      return http.Response(geminiAnswer(_meal), 200);
    }).scan(photo, liteOnly: true);
    expect(sent.headers['X-Pinggan-Lite'], '1');
  });

  test(
    'sends the photo, note and dish names to /meal with the token',
    () async {
      late http.Request sent;
      final scan = await scanner((req) async {
        sent = req;
        return http.Response(
          geminiAnswer(_meal),
          200,
          headers: {'x-pinggan-model': 'gemini-3.6-flash'},
        );
      }).scan(photo, note: 'half rice', myDishes: ['Chicken rice']);

      expect(sent.url.path, '/meal');
      expect(sent.headers['X-Pinggan-Token'], 'secret');
      expect(sent.headers.containsKey('X-Pinggan-Lite'), isFalse);
      final body = jsonDecode(sent.body) as Map<String, dynamic>;
      final parts = jsonAt(body, ['contents', 0, 'parts']);
      expect(jsonAt(parts, [0, 'inline_data', 'data']), base64Encode(photo));
      final prompt = jsonAt(parts, [1, 'text'])! as String;
      expect(prompt, contains('"half rice"'));
      expect(prompt, contains('"Chicken rice"'));
      expect(
        jsonAt(body, ['generationConfig', 'responseMimeType']),
        'application/json',
      );
      expect(
        jsonAt(body, ['generationConfig', 'thinkingConfig', 'thinkingLevel']),
        'low',
      );

      expect(scan.dishName, 'Chicken rice');
      expect(scan.total.kcal, 600);
      expect(scan.model, 'gemini-3.6-flash');
    },
  );

  Future<MealScanFailure> failure(http.Response res) async {
    try {
      await scanner((_) async => res).scan(photo);
    } on MealScanException catch (e) {
      return e.kind;
    }
    fail('no exception');
  }

  test('maps answers to failures', () async {
    expect(
      await failure(
        http.Response(
          geminiAnswer({'isFood': false, 'items': <Object>[]}),
          200,
        ),
      ),
      MealScanFailure.notFood,
    );
    expect(
      await failure(
        http.Response(geminiAnswer({'isFood': true, 'items': <Object>[]}), 200),
      ),
      MealScanFailure.unreadable,
    );
    expect(
      await failure(http.Response('not json', 200)),
      MealScanFailure.unreadable,
    );
    expect(await failure(http.Response('', 429)), MealScanFailure.busy);
    expect(await failure(http.Response('', 503)), MealScanFailure.busy);
    expect(await failure(http.Response('', 403)), MealScanFailure.notSetUp);
    expect(await failure(http.Response('', 404)), MealScanFailure.notSetUp);
  });

  test('offline', () async {
    final s = scanner((_) async => throw http.ClientException('no network'));
    expect(
      () => s.scan(photo),
      throwsA(
        isA<MealScanException>().having(
          (e) => e.kind,
          'kind',
          MealScanFailure.offline,
        ),
      ),
    );
  });

  test('an answer in a ```json fence still reads', () {
    final body = jsonEncode({
      'candidates': [
        {
          'content': {
            'parts': [
              {'text': '```json\n${jsonEncode(_meal)}\n```'},
            ],
          },
        },
      ],
    });
    expect(parseGeminiMealResponse(body).items, hasLength(2));
  });

  test('the unavailable scanner says it is not set up', () {
    const s = UnavailableMealScanner();
    expect(s.isAvailable, isFalse);
    expect(() => s.scan(photo), throwsA(isA<MealScanException>()));
  });
}
