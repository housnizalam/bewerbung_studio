import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:bewerbung_studio/l10n/app_localizations.dart';

import 'package:bewerbung_studio/shared/models/year_month.dart';
import 'package:bewerbung_studio/shared/widgets/app_text_field.dart';
import 'package:bewerbung_studio/shared/widgets/app_year_month_picker.dart';

import 'package:bewerbung_studio/features/work_experience/models/work_experience.dart';
import 'package:bewerbung_studio/features/work_experience/widgets/work_experience_dialog.dart';

// ==================================================
// SECTION: Work Experience Dialog Tests
// ==================================================

void main() {
  final experience = WorkExperience(
    id: 'experience-001',
    jobTitle: 'Softwareentwickler',
    company: 'Muster GmbH',
    location: 'Kassel',
    startDate: YearMonth(year: 2023, month: 1),
    endDate: YearMonth(year: 2025, month: 3),
    description: 'Entwicklung von Webanwendungen.',
  );

  // ==================================================
  // SECTION: Test Helpers
  // ==================================================

  Widget createTestWidget(Widget child, {Locale locale = const Locale('de')}) {
    return MaterialApp(
      locale: locale,

      localizationsDelegates: AppLocalizations.localizationsDelegates,

      supportedLocales: AppLocalizations.supportedLocales,

      home: Scaffold(body: child),
    );
  }

  void prepareDesktop(WidgetTester tester) {
    tester.view.devicePixelRatio = 1.0;
    tester.view.physicalSize = const Size(1200, 1000);

    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);
  }

  Finder findField(String label) {
    return find.descendant(
      of: find.byWidgetPredicate(
        (widget) => widget is AppTextField && widget.label == label,
      ),

      matching: find.byType(TextFormField),
    );
  }

  Finder findYearField(int pickerIndex, {bool enabled = true}) {
    return find.descendant(
      of: find.byType(AppYearMonthPicker).at(pickerIndex),

      matching: find.byKey(ValueKey('year-month-picker-year-$enabled')),
    );
  }

  // ==================================================
  // SECTION: Add Dialog
  // ==================================================

  testWidgets('Displays an empty add experience dialog', (tester) async {
    prepareDesktop(tester);

    await tester.pumpWidget(createTestWidget(const WorkExperienceDialog()));

    await tester.pumpAndSettle();

    expect(find.text('Berufserfahrung hinzufügen'), findsOneWidget);

    final jobTitle = tester.widget<TextFormField>(
      findField('Berufsbezeichnung'),
    );

    final company = tester.widget<TextFormField>(findField('Unternehmen'));

    expect(jobTitle.controller?.text, isEmpty);
    expect(company.controller?.text, isEmpty);

    expect(find.byType(AppYearMonthPicker), findsNWidgets(2));
  });

  // ==================================================
  // SECTION: Edit Dialog
  // ==================================================

  testWidgets('Displays existing work experience data', (tester) async {
    prepareDesktop(tester);

    await tester.pumpWidget(
      createTestWidget(WorkExperienceDialog(experience: experience)),
    );

    await tester.pumpAndSettle();

    expect(find.text('Berufserfahrung bearbeiten'), findsOneWidget);

    expect(
      tester
          .widget<TextFormField>(findField('Berufsbezeichnung'))
          .controller
          ?.text,
      'Softwareentwickler',
    );

    expect(
      tester.widget<TextFormField>(findField('Unternehmen')).controller?.text,
      'Muster GmbH',
    );

    expect(tester.state<FormFieldState<int>>(findYearField(0)).value, 2023);

    expect(tester.state<FormFieldState<int>>(findYearField(1)).value, 2025);
  });

  // ==================================================
  // SECTION: Required Field Validation
  // ==================================================

  testWidgets('Rejects empty required fields', (tester) async {
    prepareDesktop(tester);

    await tester.pumpWidget(createTestWidget(const WorkExperienceDialog()));

    await tester.pumpAndSettle();

    await tester.tap(find.text('Übernehmen'));
    await tester.pumpAndSettle();

    expect(find.text('Bitte eine Berufsbezeichnung eingeben.'), findsOneWidget);

    expect(find.text('Bitte ein Unternehmen eingeben.'), findsOneWidget);
  });

  // ==================================================
  // SECTION: Invalid Date Range
  // ==================================================

  testWidgets('Rejects end dates before start dates', (tester) async {
    prepareDesktop(tester);

    await tester.pumpWidget(
      createTestWidget(WorkExperienceDialog(experience: experience)),
    );

    await tester.pumpAndSettle();

    final endYear = findYearField(1);

    await tester.ensureVisible(endYear);

    await tester.tap(endYear);
    await tester.pumpAndSettle();

    await tester.tap(find.text('2022').last);

    await tester.pumpAndSettle();

    expect(
      find.text('Das Enddatum darf nicht vor dem Startdatum liegen.'),
      findsOneWidget,
    );

    await tester.tap(find.text('Übernehmen'));
    await tester.pumpAndSettle();

    expect(find.byType(WorkExperienceDialog), findsOneWidget);
  });

  // ==================================================
  // SECTION: Current Employment
  // ==================================================

  testWidgets('Disables and restores the end date fields', (tester) async {
    prepareDesktop(tester);

    await tester.pumpWidget(
      createTestWidget(WorkExperienceDialog(experience: experience)),
    );

    await tester.pumpAndSettle();

    final checkbox = find.byType(CheckboxListTile);

    await tester.ensureVisible(checkbox);

    await tester.tap(checkbox);
    await tester.pumpAndSettle();

    final endPicker = find.byType(AppYearMonthPicker).last;

    final disabledDropdowns = tester.widgetList<DropdownButton<int>>(
      find.descendant(
        of: endPicker,
        matching: find.byType(DropdownButton<int>),
      ),
    );

    expect(disabledDropdowns.length, 2);

    for (final dropdown in disabledDropdowns) {
      expect(dropdown.onChanged, isNull);
    }

    await tester.tap(checkbox);
    await tester.pumpAndSettle();

    expect(tester.state<FormFieldState<int>>(findYearField(1)).value, 2025);
  });

  // ==================================================
  // SECTION: Successful Submission
  // ==================================================

  testWidgets('Returns work experience with no end date', (tester) async {
    prepareDesktop(tester);

    WorkExperienceDialogResult? result;

    await tester.pumpWidget(
      createTestWidget(
        Builder(
          builder: (context) {
            return ElevatedButton(
              onPressed: () async {
                result = await showDialog<WorkExperienceDialogResult>(
                  context: context,

                  builder: (_) => WorkExperienceDialog(experience: experience),
                );
              },

              child: const Text('Open Dialog'),
            );
          },
        ),
      ),
    );

    await tester.tap(find.text('Open Dialog'));
    await tester.pumpAndSettle();

    final checkbox = find.byType(CheckboxListTile);

    await tester.ensureVisible(checkbox);

    await tester.tap(checkbox);
    await tester.pumpAndSettle();

    await tester.tap(find.text('Übernehmen'));
    await tester.pumpAndSettle();

    expect(result?.jobTitle, 'Softwareentwickler');
    expect(result?.company, 'Muster GmbH');
    expect(result?.location, 'Kassel');
    expect(result?.startDate, experience.startDate);
    expect(result?.endDate, isNull);

    expect(find.byType(WorkExperienceDialog), findsNothing);
  });

  // ==================================================
  // SECTION: English Localization
  // ==================================================

  testWidgets('Displays English validation messages', (tester) async {
    prepareDesktop(tester);

    await tester.pumpWidget(
      createTestWidget(
        const WorkExperienceDialog(),

        locale: const Locale('en'),
      ),
    );

    await tester.pumpAndSettle();

    expect(find.text('Add Work Experience'), findsOneWidget);

    final context = tester.element(find.byType(WorkExperienceDialog));

    final l10n = AppLocalizations.of(context)!;

    await tester.tap(find.text(l10n.dialogApply));
    await tester.pumpAndSettle();

    expect(find.text('Please enter a job title.'), findsOneWidget);

    expect(find.text('Please enter a company.'), findsOneWidget);
  });
}
