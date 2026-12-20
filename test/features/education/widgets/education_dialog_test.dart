import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:bewerbung_studio/l10n/app_localizations.dart';
import 'package:bewerbung_studio/shared/models/year_month.dart';
import 'package:bewerbung_studio/shared/widgets/app_year_month_picker.dart';

import 'package:bewerbung_studio/features/education/models/education_entry.dart';
import 'package:bewerbung_studio/features/education/widgets/education_dialog.dart';

// ==================================================
// SECTION: Education Dialog Tests
// ==================================================

void main() {
  final education = EducationEntry(
    id: 'education-001',
    title: 'Fachinformatiker',
    institution: 'IHK Kassel-Marburg',
    location: 'Kassel',
    startDate: YearMonth(year: 2023, month: 1),
    endDate: YearMonth(year: 2025, month: 1),
    description: 'Ausbildung',
  );

  // ==================================================
  // SECTION: Test Helpers
  // ==================================================

  Future<void> openDialog(
    WidgetTester tester, {
    EducationEntry? entry,
    ValueChanged<EducationDialogResult?>? onResult,
  }) async {
    tester.view.physicalSize = const Size(1200, 1000);
    tester.view.devicePixelRatio = 1;

    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('de'),

        localizationsDelegates: AppLocalizations.localizationsDelegates,

        supportedLocales: AppLocalizations.supportedLocales,

        home: Scaffold(
          body: Builder(
            builder: (context) {
              return ElevatedButton(
                onPressed: () async {
                  final result = await showDialog<EducationDialogResult>(
                    context: context,
                    builder: (_) => EducationDialog(entry: entry),
                  );

                  onResult?.call(result);
                },

                child: const Text('Open Dialog'),
              );
            },
          ),
        ),
      ),
    );

    await tester.tap(find.text('Open Dialog'));

    await tester.pumpAndSettle();
  }

  TextFormField textField(WidgetTester tester, int index) {
    return tester.widget<TextFormField>(find.byType(TextFormField).at(index));
  }

  // ==================================================
  // SECTION: Add Dialog
  // ==================================================

  testWidgets('Displays an empty education dialog', (tester) async {
    await openDialog(tester);

    expect(find.text('Ausbildung hinzufügen'), findsOneWidget);

    expect(find.byType(TextFormField), findsNWidgets(4));

    for (var index = 0; index < 4; index++) {
      expect(textField(tester, index).controller?.text, isEmpty);
    }
  });

  // ==================================================
  // SECTION: Edit Dialog
  // ==================================================

  testWidgets('Displays existing education data', (tester) async {
    await openDialog(tester, entry: education);

    expect(find.text('Ausbildung bearbeiten'), findsOneWidget);

    expect(textField(tester, 0).controller?.text, 'Fachinformatiker');

    expect(textField(tester, 1).controller?.text, 'IHK Kassel-Marburg');

    expect(textField(tester, 2).controller?.text, 'Kassel');

    expect(textField(tester, 3).controller?.text, 'Ausbildung');
  });

  // ==================================================
  // SECTION: Required Field Validation
  // ==================================================

  testWidgets('Rejects missing required fields', (tester) async {
    await openDialog(tester);

    await tester.tap(find.text('Übernehmen'));

    await tester.pumpAndSettle();

    expect(find.text('Bitte eine Bezeichnung eingeben.'), findsOneWidget);

    expect(
      find.text('Bitte eine Bildungseinrichtung eingeben.'),
      findsOneWidget,
    );

    expect(find.byType(EducationDialog), findsOneWidget);
  });

  // ==================================================
  // SECTION: Ongoing Education
  // ==================================================

  testWidgets('Disables end date when education is ongoing', (tester) async {
    await openDialog(tester);

    final checkbox = find.byType(CheckboxListTile);

    await tester.ensureVisible(checkbox);

    await tester.tap(checkbox);

    await tester.pumpAndSettle();

    final startPicker = tester.widget<AppYearMonthPicker>(
      find.byType(AppYearMonthPicker).first,
    );

    final endPicker = tester.widget<AppYearMonthPicker>(
      find.byType(AppYearMonthPicker).last,
    );

    expect(startPicker.enabled, isTrue);
    expect(endPicker.enabled, isFalse);

    await tester.tap(checkbox);

    await tester.pumpAndSettle();

    final enabledEndPicker = tester.widget<AppYearMonthPicker>(
      find.byType(AppYearMonthPicker).last,
    );

    expect(enabledEndPicker.enabled, isTrue);
  });

  // ==================================================
  // SECTION: Submit Ongoing Education
  // ==================================================

  testWidgets('Returns null end date for ongoing education', (tester) async {
    EducationDialogResult? result;

    await openDialog(
      tester,
      entry: education,
      onResult: (value) {
        result = value;
      },
    );

    final checkbox = find.byType(CheckboxListTile);

    await tester.ensureVisible(checkbox);

    await tester.tap(checkbox);

    await tester.pumpAndSettle();

    await tester.tap(find.text('Übernehmen'));

    await tester.pumpAndSettle();

    expect(result, isNotNull);
    expect(result!.title, 'Fachinformatiker');
    expect(result!.startDate, education.startDate);
    expect(result!.endDate, isNull);

    expect(find.byType(EducationDialog), findsNothing);
  });

  // ==================================================
  // SECTION: Invalid Date Range
  // ==================================================

  testWidgets('Rejects an end date before the start date', (tester) async {
    await openDialog(tester, entry: education);

    final endPicker = tester.widget<AppYearMonthPicker>(
      find.byType(AppYearMonthPicker).last,
    );

    // Simulate an invalid period reported by the shared date picker.
    endPicker.onChanged(YearMonth(year: 2022, month: 1));

    await tester.pumpAndSettle();

    expect(
      find.text('Das Enddatum darf nicht vor dem Startdatum liegen.'),
      findsOneWidget,
    );

    await tester.tap(find.text('Übernehmen'));

    await tester.pumpAndSettle();

    expect(find.byType(EducationDialog), findsOneWidget);
  });

  // ==================================================
  // SECTION: Cancel Dialog
  // ==================================================

  testWidgets('Cancels the dialog without returning data', (tester) async {
    bool completed = false;

    EducationDialogResult? result;

    await openDialog(
      tester,
      entry: education,

      onResult: (value) {
        completed = true;
        result = value;
      },
    );

    await tester.enterText(find.byType(TextFormField).first, 'New Title');

    await tester.tap(find.text('Abbrechen'));

    await tester.pumpAndSettle();

    expect(completed, isTrue);
    expect(result, isNull);
    expect(find.byType(EducationDialog), findsNothing);
  });
}
