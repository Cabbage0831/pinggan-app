import 'package:flutter_test/flutter_test.dart';
import 'package:pinggan_app/domain/gemini_key.dart';

void main() {
  final newKey = 'AQ.Ab8RN6${'x-_9' * 10}';
  final oldKey = 'AIza${'Sy-_9' * 7}';

  test('finds a key in either format, ignoring space around it', () {
    expect(geminiKeyIn(newKey), newKey);
    expect(geminiKeyIn(oldKey), oldKey);
    expect(geminiKeyIn('  $newKey\n'), newKey);
  });

  test('leaves anything else on the clipboard alone', () {
    for (final other in [
      null,
      '',
      'nasi lemak',
      'https://aistudio.google.com/apikey',
      'AQ.short',
      'AIza',
      'my key is $newKey',
      '$oldKey-and-more',
    ]) {
      expect(geminiKeyIn(other), isNull, reason: '$other');
    }
  });

  test('shows only the end of a key', () {
    expect(geminiKeyEnding('AQ.Ab8RN6abcdWXYZ'), '…WXYZ');
    expect(geminiKeyEnding('short'), '…');
  });
}
