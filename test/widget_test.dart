import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:bewerbung_studio/app/app.dart';

// ==================================================
// SECTION: Application Smoke Test
// ==================================================

void main() {
  testWidgets('Application starts successfully', (tester) async {
    await tester.pumpWidget(const BewerbungStudioApp());

    await tester.pumpAndSettle();

    expect(find.text('Bewerbung Studio'), findsOneWidget);
  });

  // ==================================================
  // SECTION: Navigation Test
  // ==================================================

  testWidgets('Sidebar changes the selected destination', (tester) async {
    await tester.pumpWidget(const BewerbungStudioApp());

    await tester.pumpAndSettle();

    await tester.tap(find.widgetWithText(ListTile, 'Meine Daten'));

    await tester.pumpAndSettle();

    expect(find.text('Meine Daten'), findsNWidgets(3));
  });

  // ==================================================
  // SECTION: Language Switch Test
  // ==================================================

  testWidgets('Language switch preserves the selected page', (tester) async {
    await tester.pumpWidget(const BewerbungStudioApp());

    await tester.pumpAndSettle();

    // Select a page in German.
    await tester.tap(find.widgetWithText(ListTile, 'Meine Daten'));

    await tester.pumpAndSettle();

    // Switch to English.
    await tester.tap(find.text('EN'));
    await tester.pumpAndSettle();

    expect(find.text('My Data'), findsNWidgets(3));

    expect(find.text('Meine Daten'), findsNothing);

    // Switch back to German.
    await tester.tap(find.text('DE'));
    await tester.pumpAndSettle();

    expect(find.text('Meine Daten'), findsNWidgets(3));
  });
}
