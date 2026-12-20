import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:bewerbung_studio/core/storage/profile_storage_service.dart';
import 'package:bewerbung_studio/l10n/app_localizations.dart';

import 'package:bewerbung_studio/shared/models/year_month.dart';
import 'package:bewerbung_studio/shared/widgets/app_text_field.dart';
import 'package:bewerbung_studio/shared/widgets/app_year_month_picker.dart';

import 'package:bewerbung_studio/features/work_experience/models/work_experience.dart';
import 'package:bewerbung_studio/features/work_experience/pages/work_experience_page.dart';
import 'package:bewerbung_studio/features/work_experience/providers/work_experience_provider.dart';
import 'package:bewerbung_studio/features/work_experience/repositories/work_experience_repository.dart';

// ==================================================
// SECTION: Fake Work Experience Repository
// ==================================================

class FakeWorkExperienceRepository implements WorkExperienceRepository {
  List<WorkExperience> experiences;

  bool failOnLoad = false;
  bool failOnSave = false;

  FakeWorkExperienceRepository({List<WorkExperience> experiences = const []})
    : experiences = List.of(experiences);

  @override
  ProfileStorageService get profileStorage {
    throw UnsupportedError('Storage is not used in widget tests.');
  }

  @override
  Future<List<WorkExperience>> load() async {
    if (failOnLoad) {
      throw StateError('Test load failure');
    }

    return List.of(experiences);
  }

  @override
  Future<void> save(List<WorkExperience> experiences) async {
    if (failOnSave) {
      throw StateError('Test save failure');
    }

    this.experiences = List.of(experiences);
  }
}

// ==================================================
// SECTION: Work Experience Page Tests
// ==================================================

void main() {
  final developer = WorkExperience(
    id: 'experience-001',
    jobTitle: 'Softwareentwickler',
    company: 'Muster GmbH',
    location: 'Kassel',
    startDate: YearMonth(year: 2023, month: 1),
    endDate: YearMonth(year: 2025, month: 3),
  );

  // ==================================================
  // SECTION: Test Helpers
  // ==================================================

  Widget createTestWidget(FakeWorkExperienceRepository repository) {
    return ProviderScope(
      overrides: [
        workExperienceRepositoryProvider.overrideWithValue(repository),
      ],

      child: MaterialApp(
        locale: const Locale('de'),

        localizationsDelegates: AppLocalizations.localizationsDelegates,

        supportedLocales: AppLocalizations.supportedLocales,

        home: const Scaffold(body: WorkExperiencePage()),
      ),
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

  // ==================================================
  // SECTION: Initial Page
  // ==================================================

  testWidgets('Displays the empty work experience page', (tester) async {
    final repository = FakeWorkExperienceRepository();

    await tester.pumpWidget(createTestWidget(repository));

    await tester.pumpAndSettle();

    expect(find.text('Berufserfahrung'), findsOneWidget);

    expect(
      find.text('Noch keine Berufserfahrungen vorhanden.'),
      findsOneWidget,
    );
  });

  // ==================================================
  // SECTION: Add and Save Experience
  // ==================================================
  testWidgets('Adds and saves a current work experience', (tester) async {
    prepareDesktop(tester);

    final repository = FakeWorkExperienceRepository();

    await tester.pumpWidget(createTestWidget(repository));

    await tester.pumpAndSettle();

    await tester.tap(find.text('Hinzufügen'));
    await tester.pumpAndSettle();

    // SECTION: Enter Experience Information

    await tester.enterText(findField('Berufsbezeichnung'), 'Dozent');

    await tester.enterText(findField('Unternehmen'), 'Bildungszentrum');

    final startPicker = find.byType(AppYearMonthPicker).first;

    // SECTION: Select Start Month

    final monthField = find.descendant(
      of: startPicker,

      matching: find.byKey(const ValueKey('year-month-picker-month-true')),
    );

    await tester.ensureVisible(monthField);

    await tester.tap(monthField);
    await tester.pumpAndSettle();

    await tester.tap(find.text('03').last);
    await tester.pumpAndSettle();

    // SECTION: Select Start Year

    final yearField = find.descendant(
      of: startPicker,

      matching: find.byKey(const ValueKey('year-month-picker-year-true')),
    );

    final selectedYear = DateTime.now().year;

    await tester.ensureVisible(yearField);

    await tester.tap(yearField);
    await tester.pumpAndSettle();

    await tester.tap(find.text(selectedYear.toString()).last);

    await tester.pumpAndSettle();

    // SECTION: Current Employment

    final checkbox = find.byType(CheckboxListTile);

    await tester.ensureVisible(checkbox);

    await tester.tap(checkbox);
    await tester.pumpAndSettle();

    // SECTION: Apply Dialog

    await tester.tap(find.text('Übernehmen'));
    await tester.pumpAndSettle();

    expect(find.text('Dozent'), findsOneWidget);
    expect(repository.experiences, isEmpty);

    // SECTION: Save Experience

    await tester.tap(find.text('Speichern'));
    await tester.pumpAndSettle();

    expect(repository.experiences.length, 1);

    final saved = repository.experiences.first;

    expect(saved.jobTitle, 'Dozent');
    expect(saved.company, 'Bildungszentrum');
    expect(saved.isCurrent, isTrue);
    expect(saved.endDate, isNull);

    expect(saved.startDate, YearMonth(year: selectedYear, month: 3));
  });
  // ==================================================
  // SECTION: Edit Experience
  // ==================================================

  testWidgets('Edits an experience without saving immediately', (tester) async {
    prepareDesktop(tester);

    final repository = FakeWorkExperienceRepository(experiences: [developer]);

    await tester.pumpWidget(createTestWidget(repository));

    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Bearbeiten'));
    await tester.pumpAndSettle();

    await tester.enterText(findField('Berufsbezeichnung'), 'Senior Developer');

    await tester.tap(find.text('Übernehmen'));
    await tester.pumpAndSettle();

    expect(find.text('Senior Developer'), findsOneWidget);

    expect(repository.experiences.first.jobTitle, 'Softwareentwickler');
  });

  // ==================================================
  // SECTION: Delete Experience
  // ==================================================

  testWidgets('Deletes an experience after confirmation', (tester) async {
    final repository = FakeWorkExperienceRepository(experiences: [developer]);

    await tester.pumpWidget(createTestWidget(repository));

    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Löschen'));
    await tester.pumpAndSettle();

    expect(find.text('Berufserfahrung löschen?'), findsOneWidget);

    await tester.tap(find.text('Löschen'));
    await tester.pumpAndSettle();

    expect(
      find.text('Noch keine Berufserfahrungen vorhanden.'),
      findsOneWidget,
    );

    expect(repository.experiences.length, 1);
  });

  // ==================================================
  // SECTION: Discard Changes
  // ==================================================

  testWidgets('Restores saved experiences after discarding', (tester) async {
    final repository = FakeWorkExperienceRepository(experiences: [developer]);

    await tester.pumpWidget(createTestWidget(repository));

    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Deaktivieren'));
    await tester.pumpAndSettle();

    expect(find.byTooltip('Aktivieren'), findsOneWidget);

    final context = tester.element(find.byType(WorkExperiencePage));

    final l10n = AppLocalizations.of(context)!;

    await tester.tap(find.text(l10n.discardChanges));
    await tester.pumpAndSettle();

    await tester.tap(find.text(l10n.discardChanges).last);

    await tester.pumpAndSettle();

    expect(find.byTooltip('Deaktivieren'), findsOneWidget);
  });

  // ==================================================
  // SECTION: Load Error and Retry
  // ==================================================

  testWidgets('Displays a load error and supports retry', (tester) async {
    final repository = FakeWorkExperienceRepository()..failOnLoad = true;

    await tester.pumpWidget(createTestWidget(repository));

    await tester.pumpAndSettle();

    expect(
      find.text('Die Berufserfahrungen konnten nicht geladen werden.'),
      findsOneWidget,
    );

    final context = tester.element(find.byType(WorkExperiencePage));

    final l10n = AppLocalizations.of(context)!;

    repository.failOnLoad = false;

    await tester.tap(find.text(l10n.retry));
    await tester.pumpAndSettle();

    expect(
      find.text('Noch keine Berufserfahrungen vorhanden.'),
      findsOneWidget,
    );
  });

  // ==================================================
  // SECTION: Save Error
  // ==================================================

  testWidgets('Preserves draft when saving fails', (tester) async {
    final repository = FakeWorkExperienceRepository(experiences: [developer])
      ..failOnSave = true;

    await tester.pumpWidget(createTestWidget(repository));

    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Deaktivieren'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Speichern'));
    await tester.pumpAndSettle();

    expect(
      find.text('Die Berufserfahrungen konnten nicht gespeichert werden.'),
      findsOneWidget,
    );

    expect(find.byTooltip('Aktivieren'), findsOneWidget);

    expect(repository.experiences.first.isActive, isTrue);
  });
}
