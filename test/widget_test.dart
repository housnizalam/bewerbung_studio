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
}
