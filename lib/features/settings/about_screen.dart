import 'package:material_ui/material_ui.dart';

import '../../app/version.dart';
import '../common/widgets.dart';

/// The app's version, where its data comes from (the credits the data
/// licences ask for) and the open-source licences.
class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  static const _credits = [
    ('Prices', 'DOSM PriceCatcher (CC BY 4.0)'),
    ('Shop Locations', '© OpenStreetMap contributors (ODbL)'),
    (
      'Nutrition',
      'USDA FoodData Central and SG FoodID (Health Promotion Board, '
          'Singapore)',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(title: const Text('About App')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: [
          Text('Pinggan', style: text.headlineSmall),
          Text('Version $appVersion', style: text.bodySmall),
          const SizedBox(height: 16),
          SectionCard(
            gap: 12,
            children: [
              Text('Data Sources', style: text.titleMedium),
              for (final (what, source) in _credits)
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(what, style: text.labelMedium),
                    Text(source, style: text.bodyMedium),
                  ],
                ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            'Pinggan gives general estimates, not medical advice.',
            style: text.bodySmall,
          ),
          const SizedBox(height: 12),
          Align(
            alignment: Alignment.centerLeft,
            child: OutlinedButton(
              onPressed: () => showLicensePage(
                context: context,
                applicationName: 'Pinggan',
                applicationVersion: appVersion,
              ),
              child: const Text('Open-Source Licences'),
            ),
          ),
        ],
      ),
    );
  }
}
