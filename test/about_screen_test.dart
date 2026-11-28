import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pinggan_app/app/version.dart';
import 'package:pinggan_app/features/settings/about_screen.dart';

void main() {
  test('the dev build says so next to the version', () {
    expect(versionLabel(flavor: null), 'Version $appVersion');
    expect(versionLabel(flavor: 'prod'), 'Version $appVersion');
    expect(versionLabel(flavor: 'dev'), 'Version $appVersion (Dev)');
  });

  testWidgets('About App shows the version, data credits and licences', (
    tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: AboutScreen()));

    expect(find.text('Version $appVersion'), findsOneWidget);
    // The credits the data licences ask for.
    expect(find.text('DOSM PriceCatcher (CC BY 4.0)'), findsOneWidget);
    expect(find.text('© OpenStreetMap contributors (ODbL)'), findsOneWidget);
    expect(find.textContaining('SG FoodID'), findsOneWidget);

    await tester.tap(find.text('Open-Source Licences'));
    await tester.pumpAndSettle();
    expect(find.byType(LicensePage), findsOneWidget);
  });
}
