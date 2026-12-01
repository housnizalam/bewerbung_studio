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
}
