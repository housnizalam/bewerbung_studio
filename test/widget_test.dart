import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:bewerbung_studio/app/app.dart';
import 'package:bewerbung_studio/features/personal_data/pages/my_data_page.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:bewerbung_studio/features/personal_data/models/personal_data.dart';
import 'package:bewerbung_studio/features/personal_data/providers/personal_data_provider.dart';

import 'package:bewerbung_studio/shared/widgets/app_text_field.dart';
import 'package:bewerbung_studio/features/skills/models/skills_state.dart';
import 'package:bewerbung_studio/features/skills/providers/skills_provider.dart';
import 'package:bewerbung_studio/features/languages/models/language.dart';
import 'package:bewerbung_studio/features/languages/models/language_level.dart';
import 'package:bewerbung_studio/features/languages/models/languages_state.dart';
import 'package:bewerbung_studio/features/languages/providers/languages_provider.dart';
import 'package:bewerbung_studio/features/languages/pages/languages_page.dart';
import 'package:bewerbung_studio/shared/models/year_month.dart';

import 'package:bewerbung_studio/features/work_experience/models/work_experience.dart';
import 'package:bewerbung_studio/features/work_experience/models/work_experience_state.dart';
import 'package:bewerbung_studio/features/work_experience/providers/work_experience_provider.dart';
import 'package:bewerbung_studio/features/work_experience/pages/work_experience_page.dart';

import 'package:bewerbung_studio/features/education/models/education_entry.dart';
import 'package:bewerbung_studio/features/education/models/education_state.dart';
import 'package:bewerbung_studio/features/education/providers/education_provider.dart';
import 'package:bewerbung_studio/features/education/pages/education_page.dart';

import 'package:bewerbung_studio/features/personal_data/navigation/personal_data_section.dart';
import 'package:bewerbung_studio/l10n/app_localizations.dart';
import 'package:bewerbung_studio/features/projects/models/projects_state.dart';
import 'package:bewerbung_studio/features/projects/providers/projects_provider.dart';
import 'package:bewerbung_studio/features/projects/pages/projects_page.dart';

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

// ==================================================
// SECTION: Test Skills Notifier
// ==================================================

class TestSkillsNotifier extends SkillsNotifier {
  @override
  Future<SkillsState> build() async {
    return SkillsState.initial([]);
  }
}

// ==================================================
// SECTION: Test Languages Notifier
// ==================================================

class TestLanguagesNotifier extends LanguagesNotifier {
  @override
  Future<LanguagesState> build() async {
    return LanguagesState.initial([
      const Language(
        id: 'language-001',
        name: 'Arabisch',
        level: LanguageLevel.native,
      ),
    ]);
  }
}

// ==================================================
// SECTION: Test Work Experience Notifier
// ==================================================

class TestWorkExperienceNotifier extends WorkExperienceNotifier {
  @override
  Future<WorkExperienceState> build() async {
    return WorkExperienceState.initial([
      WorkExperience(
        id: 'experience-001',

        jobTitle: 'Dozent',
        company: 'Bildungszentrum',

        startDate: YearMonth(year: 2025, month: 3),
      ),
    ]);
  }
}

// ==================================================
// SECTION: Test Education Notifier
// ==================================================

class TestEducationNotifier extends EducationNotifier {
  @override
  Future<EducationState> build() async {
    return EducationState.initial([
      EducationEntry(
        id: 'education-001',
        title: 'Webentwicklung',
        institution: 'Muster Akademie',
        startDate: YearMonth(year: 2025, month: 3),
      ),
    ]);
  }
}

// ==================================================
// SECTION: Test Projects Notifier
// ==================================================

class TestProjectsNotifier extends ProjectsNotifier {
  @override
  Future<ProjectsState> build() async {
    return ProjectsState.initial([]);
  }
}

Widget createTestApp() {
  return ProviderScope(
    overrides: [
      personalDataProvider.overrideWith(TestPersonalDataNotifier.new),

      skillsProvider.overrideWith(TestSkillsNotifier.new),

      languagesProvider.overrideWith(TestLanguagesNotifier.new),

      workExperienceProvider.overrideWith(TestWorkExperienceNotifier.new),

      educationProvider.overrideWith(TestEducationNotifier.new),

      projectsProvider.overrideWith(TestProjectsNotifier.new),
    ],

    child: const BewerbungStudioApp(),
  );
}

// ==================================================
// SECTION: Personal Data Test Helpers
// ==================================================

Future<void> openPersonalData(WidgetTester tester) async {
  tester.view.devicePixelRatio = 1.0;
  tester.view.physicalSize = const Size(1600, 1000);

  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);

  await tester.pumpWidget(createTestApp());
  await tester.pumpAndSettle();

  await tester.tap(find.widgetWithText(ListTile, 'Meine Daten'));

  await tester.pumpAndSettle();
}

// ==================================================
// SECTION: Internal Navigation Helper
// ==================================================

Future<void> selectPersonalDataSection(
  WidgetTester tester,
  PersonalDataSection section,
) async {
  final context = tester.element(find.byType(MyDataPage));

  final l10n = AppLocalizations.of(context)!;

  await tester.tap(find.text(section.label(l10n)));

  await tester.pumpAndSettle();
}

Finder findPersonalField(String label) {
  return find.descendant(
    of: find.byWidgetPredicate(
      (widget) => widget is AppTextField && widget.label == label,
    ),
    matching: find.byType(TextFormField),
  );
}

Future<void> enterPersonalField(
  WidgetTester tester,
  String label,
  String value,
) async {
  final field = findPersonalField(label);

  await tester.ensureVisible(field);
  await tester.enterText(field, value);
  await tester.pumpAndSettle();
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

  // ==================================================
  // SECTION: Personal Data Save Test
  // ==================================================

  testWidgets('Saves and discards personal data through the form', (tester) async {
    await openPersonalData(tester);
    final save = find.widgetWithText(ElevatedButton, 'Speichern');
    final discard = find.widgetWithText(OutlinedButton, 'Verwerfen');
    expect(tester.widget<ElevatedButton>(save).onPressed, isNull);
    expect(tester.widget<OutlinedButton>(discard).onPressed, isNull);

    await enterPersonalField(tester, 'Vorname', 'Max');

    await enterPersonalField(tester, 'Nachname', 'Müller');

    await enterPersonalField(tester, 'E-Mail', 'max@example.com');

    await tester.tap(find.text('Speichern'));
    await tester.pumpAndSettle();

    expect(
      find.text('Persönliche Daten erfolgreich gespeichert.'),
      findsOneWidget,
    );

    final container = ProviderScope.containerOf(
      tester.element(find.byType(MyDataPage)),
    );

    final savedData = container.read(personalDataProvider).asData?.value;

    expect(savedData?.firstName, 'Max');
    expect(savedData?.lastName, 'Müller');
    expect(savedData?.email, 'max@example.com');
    expect(tester.widget<ElevatedButton>(save).onPressed, isNull);
    await enterPersonalField(tester, 'Vorname', 'Unsaved');
    expect(tester.widget<OutlinedButton>(discard).onPressed, isNotNull);
    await tester.tap(discard);
    await tester.pumpAndSettle();
    expect(find.text('Max'), findsOneWidget);
    expect(tester.widget<ElevatedButton>(save).onPressed, isNull);
    expect(tester.widget<OutlinedButton>(discard).onPressed, isNull);
  });

  // ==================================================
  // SECTION: Invalid Personal Data Test
  // ==================================================

  testWidgets('Prevents saving invalid personal data', (tester) async {
    await openPersonalData(tester);

    await enterPersonalField(tester, 'E-Mail', 'invalid-email');

    await tester.tap(find.text('Speichern'));
    await tester.pumpAndSettle();

    expect(
      find.text('Bitte eine gültige E-Mail-Adresse eingeben.'),
      findsOneWidget,
    );

    expect(
      find.text('Persönliche Daten erfolgreich gespeichert.'),
      findsNothing,
    );

    final container = ProviderScope.containerOf(
      tester.element(find.byType(MyDataPage)),
    );

    final savedData = container.read(personalDataProvider).asData?.value;

    expect(savedData?.email, isEmpty);
  });

  // ==================================================
  // SECTION: Validation Localization Regression Test
  // ==================================================

  testWidgets('Updates validation errors when language changes', (
    tester,
  ) async {
    await openPersonalData(tester);

    await enterPersonalField(tester, 'E-Mail', 'invalid-email');

    expect(
      find.text('Bitte eine gültige E-Mail-Adresse eingeben.'),
      findsOneWidget,
    );

    // SECTION: Switch to English

    await tester.tap(find.text('EN'));
    await tester.pumpAndSettle();

    expect(find.text('Please enter a valid email address.'), findsOneWidget);

    expect(
      find.text('Bitte eine gültige E-Mail-Adresse eingeben.'),
      findsNothing,
    );

    // SECTION: Switch back to German

    await tester.tap(find.text('DE'));
    await tester.pumpAndSettle();

    expect(
      find.text('Bitte eine gültige E-Mail-Adresse eingeben.'),
      findsOneWidget,
    );

    expect(find.text('Please enter a valid email address.'), findsNothing);
  });

  // ==================================================
  // SECTION: Unsaved Form State Test
  // ==================================================

  testWidgets('Preserves unsaved form data when language changes', (
    tester,
  ) async {
    await openPersonalData(tester);

    await enterPersonalField(tester, 'Vorname', 'Max');

    await enterPersonalField(tester, 'Nachname', 'Mustermann');

    await tester.tap(find.text('EN'));
    await tester.pumpAndSettle();

    final firstNameField = tester.widget<TextFormField>(
      findPersonalField('First Name'),
    );

    final lastNameField = tester.widget<TextFormField>(
      findPersonalField('Last Name'),
    );

    expect(firstNameField.controller?.text, 'Max');
    expect(lastNameField.controller?.text, 'Mustermann');

    // Verify that the data has not been saved.

    final container = ProviderScope.containerOf(
      tester.element(find.byType(MyDataPage)),
    );

    final savedData = container.read(personalDataProvider).asData?.value;

    expect(savedData?.firstName, isEmpty);
    expect(savedData?.lastName, isEmpty);
  });

  // ==================================================
  // SECTION: Languages Navigation Test
  // ==================================================

  testWidgets('Opens the languages section', (tester) async {
    await openPersonalData(tester);

    await tester.tap(find.text('Sprachen'));
    await tester.pumpAndSettle();

    expect(find.byType(LanguagesPage), findsOneWidget);

    expect(find.text('Sprachkenntnisse'), findsOneWidget);

    expect(find.text('Arabisch'), findsOneWidget);

    expect(find.text('Muttersprache'), findsOneWidget);

    // Return to personal data.

    await tester.tap(find.text('Persönlich'));
    await tester.pumpAndSettle();

    expect(find.byType(LanguagesPage), findsNothing);

    expect(find.text('Persönliche Daten'), findsOneWidget);
  });

  // ==================================================
  // SECTION: Languages Localization Test
  // ==================================================

  testWidgets('Language switch preserves the languages section', (
    tester,
  ) async {
    await openPersonalData(tester);

    await tester.tap(find.text('Sprachen'));
    await tester.pumpAndSettle();

    expect(find.text('Muttersprache'), findsOneWidget);

    // Switch to English.

    await tester.tap(find.text('EN'));
    await tester.pumpAndSettle();

    expect(find.byType(LanguagesPage), findsOneWidget);

    expect(find.text('Language Skills'), findsOneWidget);

    expect(find.text('Native speaker'), findsOneWidget);

    expect(find.text('Muttersprache'), findsNothing);

    expect(find.text('Arabisch'), findsOneWidget);

    // Switch back to German.

    await tester.tap(find.text('DE'));
    await tester.pumpAndSettle();

    expect(find.byType(LanguagesPage), findsOneWidget);

    expect(find.text('Sprachkenntnisse'), findsOneWidget);

    expect(find.text('Muttersprache'), findsOneWidget);

    expect(find.text('Native speaker'), findsNothing);
  });

  // ==================================================
  // SECTION: Languages Draft Persistence Test
  // ==================================================

  testWidgets('Preserves unsaved languages when changing sections', (
    tester,
  ) async {
    await openPersonalData(tester);

    await tester.tap(find.text('Sprachen'));
    await tester.pumpAndSettle();

    // Deactivate a language without saving.

    await tester.tap(find.byTooltip('Deaktivieren'));
    await tester.pumpAndSettle();

    expect(find.byTooltip('Aktivieren'), findsOneWidget);

    // Navigate to another section.

    await tester.tap(find.text('Persönlich'));
    await tester.pumpAndSettle();

    // Return to languages.

    await tester.tap(find.text('Sprachen'));
    await tester.pumpAndSettle();

    expect(find.byTooltip('Aktivieren'), findsOneWidget);

    final container = ProviderScope.containerOf(
      tester.element(find.byType(LanguagesPage)),
    );

    final state = container.read(languagesProvider).asData!.value;

    expect(state.hasUnsavedChanges, isTrue);

    expect(state.savedLanguages.first.isActive, isTrue);

    expect(state.draftLanguages.first.isActive, isFalse);
  });

  // ==================================================
  // SECTION: Work Experience Navigation Test
  // ==================================================

  testWidgets('Opens the work experience section', (tester) async {
    await openPersonalData(tester);

    await tester.tap(find.text('Berufserfahrung'));
    await tester.pumpAndSettle();

    expect(find.byType(WorkExperiencePage), findsOneWidget);

    expect(find.text('Dozent'), findsOneWidget);

    expect(find.text('Bildungszentrum\n03/2025 – Heute'), findsOneWidget);

    // Return to personal data.

    await tester.tap(find.text('Persönlich'));
    await tester.pumpAndSettle();

    expect(find.byType(WorkExperiencePage), findsNothing);

    expect(find.text('Persönliche Daten'), findsOneWidget);
  });

  // ==================================================
  // SECTION: Work Experience Localization Test
  // ==================================================

  testWidgets('Language switch preserves the work experience section', (
    tester,
  ) async {
    await openPersonalData(tester);

    await tester.tap(find.text('Berufserfahrung'));
    await tester.pumpAndSettle();

    expect(find.text('Bildungszentrum\n03/2025 – Heute'), findsOneWidget);

    // Switch to English.

    await tester.tap(find.text('EN'));
    await tester.pumpAndSettle();

    expect(find.byType(WorkExperiencePage), findsOneWidget);

    expect(find.text('Bildungszentrum\n03/2025 – Present'), findsOneWidget);

    expect(find.text('Bildungszentrum\n03/2025 – Heute'), findsNothing);

    // Switch back to German.

    await tester.tap(find.text('DE'));
    await tester.pumpAndSettle();

    expect(find.byType(WorkExperiencePage), findsOneWidget);

    expect(find.text('Bildungszentrum\n03/2025 – Heute'), findsOneWidget);
  });

  // ==================================================
  // SECTION: Work Experience Draft Persistence Test
  // ==================================================

  testWidgets('Preserves unsaved experiences when changing sections', (
    tester,
  ) async {
    await openPersonalData(tester);

    await tester.tap(find.text('Berufserfahrung'));
    await tester.pumpAndSettle();

    // Deactivate an experience without saving.

    await tester.tap(find.byTooltip('Deaktivieren'));
    await tester.pumpAndSettle();

    expect(find.byTooltip('Aktivieren'), findsOneWidget);

    // Navigate to another section.

    await tester.tap(find.text('Persönlich'));
    await tester.pumpAndSettle();

    // Return to work experience.

    await tester.tap(find.text('Berufserfahrung'));
    await tester.pumpAndSettle();

    expect(find.byTooltip('Aktivieren'), findsOneWidget);

    final container = ProviderScope.containerOf(
      tester.element(find.byType(WorkExperiencePage)),
    );

    final state = container.read(workExperienceProvider).asData!.value;

    expect(state.hasUnsavedChanges, isTrue);

    expect(state.savedExperiences.first.isActive, isTrue);

    expect(state.draftExperiences.first.isActive, isFalse);
  });

  // ==================================================
  // SECTION: Education Navigation Test
  // ==================================================

  testWidgets('Opens the education section', (tester) async {
    await openPersonalData(tester);

    await selectPersonalDataSection(tester, PersonalDataSection.education);

    expect(find.byType(EducationPage), findsOneWidget);

    expect(find.text('Ausbildung & Weiterbildung'), findsOneWidget);

    expect(find.text('Webentwicklung'), findsOneWidget);

    expect(find.text('Muster Akademie\n03/2025 – Heute'), findsOneWidget);

    // Return to personal data.

    await selectPersonalDataSection(tester, PersonalDataSection.personal);

    expect(find.byType(EducationPage), findsNothing);
    expect(find.byType(MyDataPage), findsOneWidget);
  });

  // ==================================================
  // SECTION: Education Localization Test
  // ==================================================

  testWidgets('Language switch preserves the education section', (
    tester,
  ) async {
    await openPersonalData(tester);

    await selectPersonalDataSection(tester, PersonalDataSection.education);

    expect(find.text('Muster Akademie\n03/2025 – Heute'), findsOneWidget);

    // Switch to English.

    await tester.tap(find.text('EN'));
    await tester.pumpAndSettle();

    expect(find.byType(EducationPage), findsOneWidget);

    expect(find.text('Education & Training'), findsOneWidget);

    expect(find.text('Muster Akademie\n03/2025 – Present'), findsOneWidget);

    expect(find.text('Muster Akademie\n03/2025 – Heute'), findsNothing);

    // Switch back to German.

    await tester.tap(find.text('DE'));
    await tester.pumpAndSettle();

    expect(find.byType(EducationPage), findsOneWidget);

    expect(find.text('Ausbildung & Weiterbildung'), findsOneWidget);

    expect(find.text('Muster Akademie\n03/2025 – Heute'), findsOneWidget);
  });

  // ==================================================
  // SECTION: Education Draft Persistence Test
  // ==================================================

  testWidgets('Preserves unsaved education when changing sections', (
    tester,
  ) async {
    await openPersonalData(tester);

    await selectPersonalDataSection(tester, PersonalDataSection.education);

    // Deactivate an entry without saving.

    await tester.tap(find.byTooltip('Deaktivieren'));
    await tester.pumpAndSettle();

    expect(find.byTooltip('Aktivieren'), findsOneWidget);

    // Navigate to another section.

    await selectPersonalDataSection(tester, PersonalDataSection.personal);

    // Return to education.

    await selectPersonalDataSection(tester, PersonalDataSection.education);

    expect(find.byTooltip('Aktivieren'), findsOneWidget);

    final container = ProviderScope.containerOf(
      tester.element(find.byType(EducationPage)),
    );

    final state = container.read(educationProvider).asData!.value;

    expect(state.hasUnsavedChanges, isTrue);
    expect(state.savedEntries.first.isActive, isTrue);
    expect(state.draftEntries.first.isActive, isFalse);
  });

  // ==================================================
  // SECTION: Projects Navigation Test
  // ==================================================

  testWidgets('Opens the projects section', (tester) async {
    await openPersonalData(tester);

    await selectPersonalDataSection(tester, PersonalDataSection.projects);

    expect(find.byType(ProjectsPage), findsOneWidget);

    expect(find.text('Noch keine Projekte vorhanden.'), findsOneWidget);

    // Return to personal data.

    await selectPersonalDataSection(tester, PersonalDataSection.personal);

    expect(find.byType(ProjectsPage), findsNothing);

    expect(find.byType(MyDataPage), findsOneWidget);
  });
}
