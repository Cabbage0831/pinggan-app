import '../../domain/food_name.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/providers.dart';
import '../../data/database.dart';
import '../../data/settings_queries.dart';
import '../../domain/pricing.dart';
import '../../theme/app_theme.dart';
import '../common/widgets.dart';

final personalPricesProvider = StreamProvider<List<(PriceOverride, Food)>>(
  (ref) => ref.watch(databaseProvider).watchPersonalPrices(),
);

/// The prices the user set for foods (FR-COST-8), with a way to drop one
/// so PriceCatcher prices it again.
class MyPricesScreen extends ConsumerWidget {
  const MyPricesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = Theme.of(context).textTheme;
    final prices = ref.watch(personalPricesProvider).value ?? const [];
    return Scaffold(
      appBar: AppBar(title: const Text('My Prices')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: [
          Text(
            'Prices you set for a food are used before PriceCatcher\'s. '
            'Remove one to go back to the area price. Meals already logged '
            'keep their cost.',
            style: text.bodySmall,
          ),
          const SizedBox(height: 12),
          if (prices.isEmpty)
            Text(
              'No prices of your own yet. Set one from a food\'s amount '
              'sheet when you log it.',
              style: text.bodyMedium,
            )
          else
            Container(
              decoration: BoxDecoration(
                color: context.colors.surface,
                border: Border.all(color: context.colors.border),
                borderRadius: BorderRadius.circular(AppRadii.card),
              ),
              child: Column(
                children: [
                  for (final (i, (o, f)) in prices.indexed) ...[
                    if (i > 0) const Divider(),
                    ListTile(
                      title: Text(shortFoodName(f.name)),
                      subtitle: Text(
                        '${rm(o.priceRm)} for ${gramsLabel(o.unitGrams) == 'kg' ? '1 kg' : gramsLabel(o.unitGrams)}'
                        ' · ${rm(o.priceRm / o.unitGrams * 100)} per 100 g',
                      ),
                      trailing: IconButton(
                        tooltip:
                            'Remove your price for ${shortFoodName(f.name)}',
                        icon: const Icon(Icons.delete_outline),
                        onPressed: () async {
                          final providers = ProviderScope.containerOf(
                            context,
                            listen: false,
                          );
                          await ref
                              .read(databaseProvider)
                              .removePersonalPrice(o.foodId);
                          providers.invalidate(priceBookProvider);
                        },
                      ),
                    ),
                  ],
                ],
              ),
            ),
        ],
      ),
    );
  }
}
