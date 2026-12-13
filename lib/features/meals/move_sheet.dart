import 'package:clock/clock.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/database.dart';
import '../../data/queries.dart';
import '../common/widgets.dart';

/// Where to move a food: a meal and a day (today or earlier).
typedef MoveTarget = ({String day, MealSlot slot});

/// Asks where to move a food logged on [day] in [slot]. Null if cancelled
/// or left where it was.
Future<MoveTarget?> showMoveSheet(
  BuildContext context, {
  required String day,
  required MealSlot slot,
}) => showModalBottomSheet<MoveTarget>(
  context: context,
  isScrollControlled: true,
  useSafeArea: true,
  builder: (_) => _MoveSheet(day: day, slot: slot),
);

class _MoveSheet extends StatefulWidget {
  const _MoveSheet({required this.day, required this.slot});
  final String day;
  final MealSlot slot;

  @override
  State<_MoveSheet> createState() => _MoveSheetState();
}

class _MoveSheetState extends State<_MoveSheet> {
  late String _day = widget.day;
  late MealSlot _slot = widget.slot;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final unchanged = _day == widget.day && _slot == widget.slot;
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 12,
          children: [
            const CardTitle(Icons.drive_file_move_outline, 'Move To'),
            Text('Meal', style: text.labelMedium),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final s in MealSlot.values)
                  ChoiceChip(
                    label: Text(slotName(s)),
                    selected: s == _slot,
                    showCheckmark: false,
                    onSelected: (_) => setState(() => _slot = s),
                  ),
              ],
            ),
            Text('Day', style: text.labelMedium),
            OutlinedButton.icon(
              icon: const Icon(Icons.calendar_today_outlined, size: 18),
              label: Text(
                DateFormat('EEEE, d MMMM').format(DateTime.parse(_day)),
              ),
              onPressed: () async {
                final now = clock.now();
                final picked = await showDatePicker(
                  context: context,
                  initialDate: DateTime.parse(_day),
                  firstDate: DateTime(2020),
                  lastDate: now,
                );
                if (picked != null) setState(() => _day = isoDay(picked));
              },
            ),
            FilledButton(
              onPressed: unchanged
                  ? null
                  : () => Navigator.of(context).pop((day: _day, slot: _slot)),
              child: const Text('Move'),
            ),
          ],
        ),
      ),
    );
  }
}
