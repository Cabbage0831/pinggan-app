import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/location.dart';
import '../../app/providers.dart';
import '../../data/database.dart';
import '../../data/seed/shop_locations.dart';
import '../../data/settings_queries.dart';
import '../../domain/places.dart';
import '../../theme/app_theme.dart';

final _shopsProvider = StreamProvider<List<PcPremise>>(
  (ref) => ref.watch(databaseProvider).watchShops(),
);

/// What the shop sheet picked: a PriceCatcher shop (null for none), and
/// the user's own shop it stands in for, if any.
typedef ShopChoice = ({int? code, String? ownName});

/// A shop the sheet can offer.
typedef _Shop = ({
  int code,
  String name,
  String? type,
  String district,
  String state,
  LatLng? at,
  String? address,
});

/// Picks the favourite shop (FR-COST-3) among PriceCatcher's shops with
/// recent prices: the user's district by name, a search by name, or the
/// nearest with "Sort by distance". "Shop not listed?" names the user's
/// own shop and then picks the shop whose prices it uses. Pops a
/// [ShopChoice], or null if cancelled.
class ShopSheet extends ConsumerStatefulWidget {
  const ShopSheet({
    super.key,
    required this.state,
    required this.district,
    required this.current,
    this.currentOwnName,
  });
  final String state;
  final String district;
  final int? current;
  final String? currentOwnName;

  @override
  ConsumerState<ShopSheet> createState() => _ShopSheetState();
}

class _ShopSheetState extends ConsumerState<ShopSheet> {
  final _search = TextEditingController();
  LatLng? _here;
  bool _finding = false;
  String? _problem;

  /// Set while picking the shop whose prices the user's own shop uses.
  String? _ownName;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  Future<void> _findMe() async {
    setState(() {
      _finding = true;
      _problem = null;
    });
    try {
      final here = await ref.read(findMeProvider)();
      if (mounted) setState(() => _here = here);
    } on LocationProblem catch (e) {
      if (mounted) setState(() => _problem = e.message);
    } finally {
      if (mounted) setState(() => _finding = false);
    }
  }

  Future<void> _nameOwnShop() async {
    final name = await showDialog<String>(
      context: context,
      builder: (_) => _OwnShopDialog(initial: widget.currentOwnName),
    );
    if (name == null || !mounted) return;
    setState(() => _ownName = name);
  }

  /// Shops on the phone from the price download, plus bundled shops in
  /// other states (their prices download once one is picked). A bundled
  /// shop in a downloaded state that the download lacks has stopped
  /// reporting prices, so it's left out.
  List<_Shop> _candidates(
    List<PcPremise> downloaded,
    Map<int, ShopLocation> places,
  ) {
    final codes = {for (final s in downloaded) s.premiseCode};
    final states = {widget.state, for (final s in downloaded) s.state};
    return [
      for (final s in downloaded)
        (
          code: s.premiseCode,
          name: s.premise,
          type: s.premiseType,
          district: s.district,
          state: s.state,
          at: switch (places[s.premiseCode]) {
            final p? => (lat: p.lat, lng: p.lng),
            null => null,
          },
          address: places[s.premiseCode]?.address,
        ),
      for (final MapEntry(key: code, value: p) in places.entries)
        if (!codes.contains(code) && !states.contains(p.state))
          (
            code: code,
            name: p.name,
            type: p.type,
            district: p.district,
            state: p.state,
            at: (lat: p.lat, lng: p.lng),
            address: p.address,
          ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final downloaded = ref.watch(_shopsProvider).value;
    final places = ref.watch(shopLocationsProvider).value ?? const {};
    final here = _here;
    final typed = _search.text.trim();
    final query = typed.toLowerCase();
    final own = _ownName;

    String where(_Shop s, [double? km]) => [
      if (km != null) distanceLabel(km),
      s.state == widget.state ? s.district : '${s.district}, ${s.state}',
      ?s.type,
    ].join(' · ');

    Widget tile(String title, String? subtitle, ShopChoice choice) {
      final picked =
          own == null &&
          choice.code == widget.current &&
          choice.ownName == widget.currentOwnName;
      return ListTile(
        title: Text(title),
        subtitle: subtitle == null
            ? null
            : Text(subtitle, maxLines: 2, overflow: TextOverflow.ellipsis),
        trailing: picked
            ? const Icon(Icons.check, color: AppColors.primary)
            : null,
        onTap: () => Navigator.of(context).pop(choice),
      );
    }

    Widget pick(_Shop s, {double? km, bool address = false}) => tile(
      s.name,
      address ? s.address ?? s.type : where(s, km),
      (code: s.code, ownName: own),
    );

    final rows = <Widget>[];
    if (downloaded == null) {
      rows.add(
        const Padding(
          padding: EdgeInsets.all(24),
          child: Center(child: CircularProgressIndicator()),
        ),
      );
    } else {
      final all = _candidates(downloaded, places);
      final matches = query.isEmpty
          ? all
          : all.where((s) => s.name.toLowerCase().contains(query)).toList();
      if (here != null) {
        for (final (s, km) in nearest(matches, here, (s) => s.at)) {
          rows.add(pick(s, km: km));
        }
      } else if (query.isNotEmpty) {
        rows.addAll([for (final s in matches.take(50)) pick(s)]);
      } else {
        rows.addAll([
          for (final s in all)
            if (s.state == widget.state && s.district == widget.district)
              pick(s, address: true),
        ]);
      }
      if (rows.isEmpty) {
        rows.add(
          Padding(
            padding: const EdgeInsets.all(16),
            child: Text(
              query.isNotEmpty
                  ? 'No shop with recent prices matches "$typed".'
                  : here != null
                  ? 'No shop locations near you yet. Search by name instead.'
                  : 'No PriceCatcher shops with recent prices in '
                        '${widget.district}. Search by name, or sort by '
                        'distance.',
              style: text.bodyMedium,
            ),
          ),
        );
      }
    }

    return SafeArea(
      child: Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(4, 24, 16, 4),
              child: Row(
                children: [
                  IconButton(
                    tooltip: 'Back',
                    icon: const Icon(Icons.arrow_back),
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Text(
                      own == null ? 'Favourite shop' : 'Prices for $own',
                      style: text.titleLarge,
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
              child: Text(
                own == null
                    ? 'Add the shop you buy from most, so food costs match '
                          'what you actually pay there. If it has no recent '
                          'prices, we use the usual price in '
                          '${widget.district}.'
                    : 'PriceCatcher doesn\'t visit $own. Pick the shop whose '
                          'prices it should use: another branch of the same '
                          'chain is usually closest.',
                style: text.bodySmall,
              ),
            ),
            if (own == null && widget.currentOwnName != null)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                child: Text(
                  'Now: ${widget.currentOwnName}',
                  style: text.labelMedium,
                ),
              ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: TextField(
                controller: _search,
                decoration: const InputDecoration(
                  hintText: 'Search, e.g. Jaya Grocer',
                  prefixIcon: Icon(Icons.search),
                ),
                onChanged: (_) => setState(() {}),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(8, 4, 16, 0),
              // One line with the buttons at either end; wraps to two
              // when they don't fit (small phones, large text).
              child: Wrap(
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  if (here == null)
                    TextButton.icon(
                      onPressed: _finding ? null : _findMe,
                      icon: _finding
                          ? const SizedBox.square(
                              dimension: 18,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Icon(Icons.near_me_outlined),
                      label: Text(
                        _finding ? 'Finding you…' : 'Sort by distance',
                      ),
                    )
                  else
                    TextButton(
                      onPressed: () => setState(() => _here = null),
                      child: const Text('Sort by name'),
                    ),
                  if (own == null)
                    OutlinedButton(
                      style: OutlinedButton.styleFrom(
                        visualDensity: VisualDensity.compact,
                        minimumSize: const Size(0, 32),
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        side: const BorderSide(color: AppColors.primaryLight),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(AppRadii.input),
                        ),
                      ),
                      onPressed: _nameOwnShop,
                      child: const Text('Shop not listed?'),
                    ),
                ],
              ),
            ),
            if (_problem != null)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                child: Text(
                  _problem!,
                  style: text.bodySmall?.copyWith(color: AppColors.danger),
                ),
              ),
            if (here != null)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 4),
                child: Text(
                  'Nearest first, as the crow flies. Your location is used '
                  'only for this list and isn\'t saved.',
                  style: text.labelSmall,
                ),
              ),
            const SizedBox(height: 12),
            Flexible(
              child: ListView(
                shrinkWrap: true,
                children: [
                  if (own == null)
                    tile('None', 'Use the district median', (
                      code: null,
                      ownName: null,
                    )),
                  ...rows,
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Names the user's own shop. Pops the name, or null if cancelled.
class _OwnShopDialog extends StatefulWidget {
  const _OwnShopDialog({this.initial});
  final String? initial;

  @override
  State<_OwnShopDialog> createState() => _OwnShopDialogState();
}

class _OwnShopDialogState extends State<_OwnShopDialog> {
  // Disposed in dispose(), after the closing animation (see price_dialogs).
  late final _name = TextEditingController(text: widget.initial ?? '');

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final name = _name.text.trim();
    return AlertDialog(
      title: const Text('Your shop'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 12,
        children: [
          const Text(
            'Name the shop you use. Next, pick a PriceCatcher shop for its '
            'prices.',
          ),
          TextField(
            controller: _name,
            autofocus: true,
            maxLength: 60,
            textCapitalization: TextCapitalization.words,
            decoration: const InputDecoration(
              labelText: 'Shop name',
              hintText: 'e.g. Jaya Grocer BMC Mall',
            ),
            onChanged: (_) => setState(() {}),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: name.isEmpty
              ? null
              : () => Navigator.of(context).pop(name),
          child: const Text('Next'),
        ),
      ],
    );
  }
}
