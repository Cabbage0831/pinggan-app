import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pinggan_app/features/common/empty_state.dart';

void main() {
  testWidgets('one sentence and a 48 dp button that does the fix', (
    tester,
  ) async {
    var tapped = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: EmptyState(
            icon: Icons.fitness_center,
            message: 'No workouts finished this week yet.',
            action: 'Start a Workout',
            onAction: () => tapped++,
          ),
        ),
      ),
    );
    expect(find.text('No workouts finished this week yet.'), findsOneWidget);
    final button = find.widgetWithText(OutlinedButton, 'Start a Workout');
    expect(tester.getSize(button).height, greaterThanOrEqualTo(48));
    await tester.tap(button);
    expect(tapped, 1);
  });

  testWidgets('the icon is decoration, left out for screen readers', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: EmptyState(
            icon: Icons.scale_outlined,
            message: 'Weigh in to see your trend.',
          ),
        ),
      ),
    );
    expect(find.byType(OutlinedButton), findsNothing);
    final icon = find.byIcon(Icons.scale_outlined);
    expect(icon, findsOneWidget);
    expect(
      find.ancestor(of: icon, matching: find.byType(ExcludeSemantics)),
      findsOneWidget,
    );
    expect(
      find.bySemanticsLabel('Weigh in to see your trend.'),
      findsOneWidget,
    );
    handle.dispose();
  });
}
