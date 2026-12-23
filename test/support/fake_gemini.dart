import 'package:pinggan_app/data/gemini_transport.dart';

/// Answers every request with [body], or throws [error].
class FakeTransport implements GeminiTransport {
  FakeTransport({this.body = '{}', this.error, this.onSend});

  final String body;
  final GeminiException? error;

  /// Runs while a request is in flight.
  final Future<void> Function()? onSend;
  final sent = <(ScanRoute, String)>[];

  @override
  Future<GeminiReply> send(ScanRoute route, String body) async {
    sent.add((route, body));
    await onSend?.call();
    if (error case final e?) throw e;
    return (body: this.body, model: null);
  }
}
