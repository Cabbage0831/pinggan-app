/// Google AI Studio keys: "AQ." and the rest for keys made since 28 May
/// 2026, "AIza" and 35 characters before that.
final _keyShape = RegExp(r'^(AQ\.[\w\-.]{20,}|AIza[\w\-]{35})$');

/// The Gemini key in [copied] text, or null when it isn't one. Only used to
/// offer what's on the clipboard; a key typed in is judged by Google.
String? geminiKeyIn(String? copied) {
  final text = copied?.trim() ?? '';
  return _keyShape.hasMatch(text) ? text : null;
}

/// Enough of a key to recognise it, without showing it.
String geminiKeyEnding(String key) =>
    key.length <= 8 ? '…' : '…${key.substring(key.length - 4)}';
