import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/gemini_key.dart';
import '../../data/gemini_transport.dart';
import '../../data/scan_quota.dart';
import '../../domain/gemini_key.dart';
import '../../theme/app_theme.dart';
import '../common/widgets.dart';

/// The user's own free Gemini key: get one from Google AI Studio, pick it
/// up from the clipboard on the way back, or paste it in. Only a key that
/// works is kept.
class GeminiKeyScreen extends ConsumerStatefulWidget {
  const GeminiKeyScreen({super.key});

  @override
  ConsumerState<GeminiKeyScreen> createState() => _GeminiKeyScreenState();
}

class _GeminiKeyScreenState extends ConsumerState<GeminiKeyScreen> {
  final _pasted = TextEditingController();
  late final AppLifecycleListener _lifecycle;

  /// Set once Google's page was opened from here, until a key is saved. The
  /// clipboard is only looked at then, never just because this screen is open.
  bool _backFromGoogle = false;

  /// The last key offered, so the same one isn't offered twice.
  String? _offered;
  bool _checking = false;
  String? _problem;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(onResume: _offerCopiedKey);
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    _pasted.dispose();
    super.dispose();
  }

  Future<void> _getKey() async {
    // Set first: coming back can beat the launch's own answer.
    _backFromGoogle = true;
    final opened = await ref.read(openInBrowserTabProvider)(geminiKeyPage);
    if (opened || !mounted) return;
    _backFromGoogle = false;
    setState(
      () => _problem =
          'Couldn\'t open a browser. Go to ${geminiKeyPage.host} on any '
          'device, then paste the key here.',
    );
  }

  Future<void> _offerCopiedKey() async {
    if (!_backFromGoogle || _checking) return;
    final copied = await Clipboard.getData(Clipboard.kTextPlain);
    final key = geminiKeyIn(copied?.text);
    // A pasted key can have gone to the test while the clipboard was read.
    if (!mounted || _checking || key == null || key == _offered) return;
    _offered = key;
    final use = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Use This Key?'),
        content: Text(
          'You copied a Gemini key ending in ${geminiKeyEnding(key)}. '
          'Pinggan will test it with Google, then keep it on this phone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Not Now'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Use Key'),
          ),
        ],
      ),
    );
    if (use == true && mounted) await _save(key);
  }

  Future<void> _save(String key) async {
    if (key.isEmpty) {
      setState(() => _problem = 'Paste your key first.');
      return;
    }
    setState(() {
      _checking = true;
      _problem = null;
    });
    String? problem;
    try {
      await ref.read(geminiKeyProvider.notifier).save(key);
    } on GeminiException catch (e) {
      problem = switch (e.kind) {
        GeminiFailure.offline =>
          'No internet, so the key couldn\'t be tested. Try again when '
              'you\'re online.',
        GeminiFailure.timeout || GeminiFailure.busy =>
          'Google is busy, or this key\'s free scans are used up for now. '
              'Try again later.',
        _ =>
          'Google didn\'t accept this key. Copy the whole key from AI Studio '
              'and try again.',
      };
    } on PlatformException catch (_) {
      problem = 'The key works, but this phone couldn\'t store it. Try again.';
    }
    if (!mounted) return;
    setState(() {
      _checking = false;
      _problem = problem;
    });
    if (problem == null) {
      _backFromGoogle = false;
      _pasted.clear();
      FocusScope.of(context).unfocus();
      _say('Key added. Scans now use Gemini Flash first.');
    }
  }

  Future<void> _remove() async {
    final ok = await confirmDanger(
      context,
      title: 'Remove Your Key?',
      body:
          'Scans go back to the shared $scansPerDay a day. The key itself '
          'still exists in Google AI Studio, where you can delete it.',
      action: 'Remove',
    );
    if (!ok || !mounted) return;
    try {
      await ref.read(geminiKeyProvider.notifier).remove();
    } on PlatformException catch (_) {
      _say('Couldn\'t remove the key. Try again.');
      return;
    }
    _say('Key removed.');
  }

  void _say(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final key = ref.watch(geminiKeyProvider).value;
    return Scaffold(
      appBar: AppBar(title: const Text('Gemini Key')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: [
          if (key != null)
            SectionCard(
              gap: 12,
              children: [
                const CardTitle(Icons.key_outlined, 'Your Key Is On'),
                Text(
                  'It ends in ${geminiKeyEnding(key)}. Scans use Gemini Flash '
                  'first, and the lighter Flash-Lite when Flash is busy or '
                  'used up for the day.',
                  style: text.bodyMedium,
                ),
                OutlinedButton(
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size.fromHeight(48),
                    foregroundColor: context.colors.danger,
                  ),
                  onPressed: _remove,
                  child: const Text('Remove Key'),
                ),
              ],
            )
          else ...[
            SectionCard(
              gap: 12,
              children: [
                const CardTitle(Icons.key_outlined, 'Use Your Own Free Key'),
                Text(
                  'Pinggan\'s scans are shared, so each phone gets '
                  '$scansPerDay a day. With your own key, scans use the '
                  'better Flash model first and Pinggan sets no daily limit. '
                  'Google\'s free limits still apply.',
                  style: text.bodyMedium,
                ),
                for (final (i, step) in const [
                  'Tap Get Free Key and sign in with Google.',
                  'Create an API key there and copy it.',
                  'Come back here. Pinggan offers to use it.',
                ].indexed)
                  Text('${i + 1}. $step', style: text.bodyMedium),
                FilledButton.icon(
                  onPressed: _checking ? null : _getKey,
                  icon: const Icon(Icons.open_in_new),
                  label: const Text('Get Free Key'),
                ),
              ],
            ),
            const SizedBox(height: 12),
            SectionCard(
              gap: 12,
              children: [
                const CardTitle(
                  Icons.content_paste_outlined,
                  'Already Have a Key?',
                ),
                TextField(
                  controller: _pasted,
                  enabled: !_checking,
                  // Keeps the keyboard from learning the key.
                  autocorrect: false,
                  enableSuggestions: false,
                  decoration: const InputDecoration(labelText: 'Gemini Key'),
                  onSubmitted: (v) => _save(v.trim()),
                ),
                OutlinedButton(
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size.fromHeight(48),
                  ),
                  onPressed: _checking
                      ? null
                      : () => _save(_pasted.text.trim()),
                  child: const Text('Test and Save'),
                ),
              ],
            ),
          ],
          if (_checking) ...[
            const SizedBox(height: 12),
            Text('Testing the key with Google…', style: text.bodySmall),
            const SizedBox(height: 8),
            const LinearProgressIndicator(),
          ],
          if (_problem case final p?) ...[
            const SizedBox(height: 12),
            Semantics(
              liveRegion: true,
              child: Text(
                p,
                style: text.bodyMedium?.copyWith(color: context.colors.danger),
              ),
            ),
          ],
          const SizedBox(height: 16),
          Text(
            'The key is stored encrypted on this phone and is never in your '
            'backups. With it, photos go straight from your phone to Google '
            'under Google\'s terms: you must be 18 or older, and on the free '
            'tier Google may use what\'s sent to improve its products. Leave '
            'billing off in AI Studio and the key can\'t cost you anything.',
            style: text.bodySmall,
          ),
        ],
      ),
    );
  }
}

/// Shown where today's shared scans have run out.
class OwnKeyOffer extends StatelessWidget {
  const OwnKeyOffer({super.key});

  @override
  Widget build(BuildContext context) => OutlinedButton.icon(
    style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(48)),
    onPressed: () => Navigator.of(context)
        .push(MaterialPageRoute<void>(builder: (_) => const GeminiKeyScreen())),
    icon: const Icon(Icons.key_outlined, size: 18),
    label: const Text('Use Your Own Free Key'),
  );
}
