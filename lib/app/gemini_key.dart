import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

import '../data/gemini_key_store.dart';
import '../data/gemini_transport.dart';
import 'providers.dart';

/// Where the user's own Gemini key is kept. Tests override it.
final geminiKeyStoreProvider = Provider<GeminiKeyStore>(
  (ref) => const GeminiKeyStore(),
);

/// The user's own Gemini key, or null when they haven't added one.
final geminiKeyProvider = AsyncNotifierProvider<GeminiKeyNotifier, String?>(
  GeminiKeyNotifier.new,
);

class GeminiKeyNotifier extends AsyncNotifier<String?> {
  @override
  Future<String?> build() async {
    try {
      return await ref.watch(geminiKeyStoreProvider).read();
    } on PlatformException catch (_) {
      // The phone can't unlock it (e.g. its Keystore was reset), so there
      // is no key to use: Settings says so and it can be added again.
      return null;
    }
  }

  /// Tests [key] with Google and keeps it only if it works. Throws
  /// [GeminiException], or [PlatformException] when it can't be stored.
  Future<void> save(String key) async {
    final store = ref.read(geminiKeyStoreProvider);
    await checkGeminiKey(ref.read(httpClientProvider), key);
    await store.write(key);
    state = AsyncData(key);
  }

  Future<void> remove() async {
    await ref.read(geminiKeyStoreProvider).delete();
    state = const AsyncData(null);
  }
}

/// Google AI Studio's API keys page.
final geminiKeyPage = Uri.parse('https://aistudio.google.com/apikey');

/// Opens a page in a browser tab inside the app (a Chrome Custom Tab, so
/// the user's Google sign-in works there). False if no browser could.
/// Tests override it.
final openInBrowserTabProvider = Provider<Future<bool> Function(Uri)>(
  (ref) => (url) async {
    try {
      return await launchUrl(url, mode: LaunchMode.inAppBrowserView);
    } on PlatformException catch (_) {
      return false;
    }
  },
);
