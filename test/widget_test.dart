import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:bewerbung_studio/app/app.dart';
import 'package:bewerbung_studio/features/personal_data/pages/my_data_page.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:bewerbung_studio/features/personal_data/models/personal_data.dart';
import 'package:bewerbung_studio/features/personal_data/providers/personal_data_provider.dart';

// ==================================================
// SECTION: Test Environment
// ==================================================

class TestPersonalDataNotifier extends PersonalDataNotifier {
  @override
  Future<PersonalData> build() async {
    return const PersonalData();
  }

  @override
  Future<void> save(PersonalData personalData) async {
    state = AsyncData(personalData);
  }
}

Widget createTestApp() {
  return ProviderScope(
    overrides: [
      personalDataProvider.overrideWith(TestPersonalDataNotifier.new),
    ],

    child: const BewerbungStudioApp(),
  );
}

// ==================================================
// SECTION: Application Smoke Test
// ==================================================

void main() {
  testWidgets('Application starts successfully', (tester) async {
    await tester.pumpWidget(createTestApp());

    await tester.pumpAndSettle();

    expect(find.text('Bewerbung Studio'), findsOneWidget);
  });

  // ==================================================
  // SECTION: Navigation Test
  // ==================================================

  testWidgets('Sidebar changes the selected destination', (tester) async {
    await tester.pumpWidget(createTestApp());

    await tester.pumpAndSettle();

    await tester.tap(find.widgetWithText(ListTile, 'Meine Daten'));

    await tester.pumpAndSettle();

    expect(find.byType(MyDataPage), findsOneWidget);

    expect(find.text('Persönliche Daten'), findsOneWidget);
  });

  // ==================================================
  // SECTION: Language Switch Test
  // ==================================================

  testWidgets('Language switch preserves the selected page', (tester) async {
    await tester.pumpWidget(createTestApp());

    await tester.pumpAndSettle();

    // Select a page in German.
    await tester.tap(find.widgetWithText(ListTile, 'Meine Daten'));
    await tester.pumpAndSettle();

    // Switch to English.
    await tester.tap(find.text('EN'));
    await tester.pumpAndSettle();

    expect(find.byType(MyDataPage), findsOneWidget);

    expect(find.text('Personal Information'), findsOneWidget);

    expect(find.text('Meine Daten'), findsNothing);

    // Switch back to German.
    await tester.tap(find.text('DE'));
    await tester.pumpAndSettle();

    expect(find.byType(MyDataPage), findsOneWidget);

    expect(find.text('Persönliche Daten'), findsOneWidget);
  });

  // ==================================================
  // SECTION: Internal Navigation Test
  // ==================================================

  testWidgets('Internal navigation changes the selected section', (
    tester,
  ) async {
    await tester.pumpWidget(createTestApp());

    await tester.pumpAndSettle();

    await tester.tap(find.widgetWithText(ListTile, 'Meine Daten'));
    await tester.pumpAndSettle();

    expect(find.text('Persönliche Daten'), findsOneWidget);

    // Select the skills section.
    await tester.tap(find.text('Kenntnisse'));
    await tester.pumpAndSettle();

    expect(find.text('Persönliche Daten'), findsNothing);
    expect(find.text('Kenntnisse'), findsNWidgets(2));

    // Return to the personal information section.
    await tester.tap(find.text('Persönlich'));
    await tester.pumpAndSettle();

    expect(find.text('Persönliche Daten'), findsOneWidget);
  });

  // ==================================================
  // SECTION: Internal Navigation Language Test
  // ==================================================

  testWidgets('Language switch preserves the internal section', (tester) async {
    await tester.pumpWidget(createTestApp());

    await tester.pumpAndSettle();

    await tester.tap(find.widgetWithText(ListTile, 'Meine Daten'));
    await tester.pumpAndSettle();

    // Select skills.
    await tester.tap(find.text('Kenntnisse'));
    await tester.pumpAndSettle();

    // Switch to English.
    await tester.tap(find.text('EN'));
    await tester.pumpAndSettle();

    expect(find.byType(MyDataPage), findsOneWidget);
    expect(find.text('Skills'), findsNWidgets(2));
    expect(find.text('Personal Information'), findsNothing);

    // Switch back to German.
    await tester.tap(find.text('DE'));
    await tester.pumpAndSettle();

    expect(find.text('Kenntnisse'), findsNWidgets(2));
    expect(find.text('Skills'), findsNothing);
  });
}
