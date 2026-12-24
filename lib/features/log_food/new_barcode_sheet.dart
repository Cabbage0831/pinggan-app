import 'package:material_ui/material_ui.dart';

import '../../data/database.dart';
import '../../theme/app_theme.dart';
import 'food_picker.dart';

/// How to give a scanned barcode its food.
enum BarcodeChoice { addFromLabel, savedFood }

/// Asks which food a barcode is, when no food has it yet, or when the one it
/// opens, [current], is wrong. Null if dismissed.
Future<BarcodeChoice?> showNewBarcodeSheet(
  BuildContext context, {
  Food? current,
}) => showModalBottomSheet<BarcodeChoice>(
  context: context,
  isScrollControlled: true,
  showDragHandle: true,
  backgroundColor: context.colors.surface,
  builder: (context) {
    final text = Theme.of(context).textTheme;
    void pick(BarcodeChoice choice) => Navigator.of(context).pop(choice);
    return SafeArea(
      top: false,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 12,
          children: [
            Text(
              current == null ? 'New Barcode' : 'Which Food Is It?',
              style: text.titleMedium?.copyWith(fontSize: 18),
            ),
            Text(
              current == null
                  ? 'None of your foods has this barcode yet. Set it up once, '
                        'and the next scan opens the food.'
                  : 'This barcode opens ${current.name} now. Pick the right '
                        'food and it opens that instead.',
              style: text.bodyMedium,
            ),
            FilledButton(
              onPressed: () => pick(BarcodeChoice.addFromLabel),
              child: const Text('Add From Label'),
            ),
            OutlinedButton(
              onPressed: () => pick(BarcodeChoice.savedFood),
              child: const Text('Choose a Saved Food'),
            ),
          ],
        ),
      ),
    );
  },
);

/// Picks one food for a barcode, starting at My Foods. Pops with the Food.
class ChooseFoodScreen extends StatefulWidget {
  const ChooseFoodScreen({super.key});

  @override
  State<ChooseFoodScreen> createState() => _ChooseFoodScreenState();
}

class _ChooseFoodScreenState extends State<ChooseFoodScreen> {
  final _search = TextEditingController();

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Choose a Food')),
    body: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
          child: FoodSearchField(controller: _search),
        ),
        Expanded(
          child: FoodPicker(
            search: _search,
            onPick: (food) async => Navigator.of(context).pop(food),
            initialShow: FoodShow.myFoods,
            showBestValue: false,
          ),
        ),
      ],
    ),
  );
}
