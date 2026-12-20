import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:bewerbung_studio/core/storage/json_storage_service.dart';
import 'package:bewerbung_studio/core/storage/profile_storage_service.dart';
import 'package:bewerbung_studio/core/storage/storage_paths.dart';
import 'package:bewerbung_studio/l10n/app_localizations.dart';
import 'package:bewerbung_studio/shared/models/year_month.dart';
import 'package:bewerbung_studio/shared/widgets/app_save_toolbar.dart';
import 'package:bewerbung_studio/shared/widgets/app_delete_dialog.dart';

import 'package:bewerbung_studio/features/education/models/education_entry.dart';
import 'package:bewerbung_studio/features/education/models/education_state.dart';
import 'package:bewerbung_studio/features/education/pages/education_page.dart';
import 'package:bewerbung_studio/features/education/providers/education_provider.dart';
import 'package:bewerbung_studio/features/education/repositories/education_repository.dart';
import 'package:bewerbung_studio/features/education/widgets/education_dialog.dart';

// ==================================================
// SECTION: Education Page Tests
// ==================================================

void main() {
  final education = EducationEntry(
    id: 'education-001',
    title: 'Fachinformatiker',
    institution: 'IHK Kassel-Marburg',
    location: 'Kassel',
    startDate: YearMonth(year: 2023, month: 1),
    endDate: YearMonth(year: 2025, month: 1),
  );

  late ProviderContainer container;
  late _TestEducationRepository repository;

  // ==================================================
  // SECTION: Test Helpers
  // ==================================================

  EducationState currentState() {
    return container.read(educationProvider).asData!.value;
  }

  Future<void> pumpPage(
    WidgetTester tester, {
    List<EducationEntry> entries = const [],
    bool failOnSave = false,
  }) async {
    tester.view.physicalSize = const Size(1200, 1000);
    tester.view.devicePixelRatio = 1;

    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    repository = _TestEducationRepository(
      entries: entries,
      failOnSave: failOnSave,
    );

    container = ProviderContainer(
      overrides: [educationRepositoryProvider.overrideWithValue(repository)],
    );

    addTearDown(container.dispose);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,

        child: MaterialApp(
          locale: const Locale('de'),

          localizationsDelegates: AppLocalizations.localizationsDelegates,

          supportedLocales: AppLocalizations.supportedLocales,

          home: const Scaffold(body: EducationPage()),
        ),
      ),
    );

    await tester.pumpAndSettle();
  }

  // ==================================================
  // SECTION: Empty Page
  // ==================================================

  testWidgets('Displays the empty education page', (tester) async {
    await pumpPage(tester);

    expect(find.text('Ausbildung & Weiterbildung'), findsOneWidget);

    expect(
      find.text('Noch keine Ausbildungseinträge vorhanden.'),
      findsOneWidget,
    );

    expect(find.text('Hinzufügen'), findsOneWidget);
    expect(currentState().hasUnsavedChanges, isFalse);
  });

  // ==================================================
  // SECTION: Add Dialog
  // ==================================================

  testWidgets('Opens and cancels the add education dialog', (tester) async {
    await pumpPage(tester);

    await tester.tap(find.text('Hinzufügen'));

    await tester.pumpAndSettle();

    expect(find.byType(EducationDialog), findsOneWidget);

    await tester.tap(find.text('Abbrechen'));

    await tester.pumpAndSettle();

    expect(find.byType(EducationDialog), findsNothing);
    expect(currentState().draftEntries, isEmpty);
  });

  // ==================================================
  // SECTION: Edit Education
  // ==================================================

  testWidgets('Edits an education entry in the draft', (tester) async {
    await pumpPage(tester, entries: [education]);

    await tester.tap(find.byTooltip('Bearbeiten'));

    await tester.pumpAndSettle();

    await tester.enterText(
      find.byType(TextFormField).first,
      'Softwareentwicklung',
    );

    await tester.tap(find.text('Übernehmen'));

    await tester.pumpAndSettle();

    expect(find.text('Softwareentwicklung'), findsOneWidget);

    expect(currentState().draftEntries.single.title, 'Softwareentwicklung');

    expect(currentState().savedEntries.single.title, 'Fachinformatiker');

    expect(currentState().hasUnsavedChanges, isTrue);
  });

  // ==================================================
  // SECTION: Delete Confirmation
  // ==================================================

  testWidgets('Requires confirmation before deleting education', (
    tester,
  ) async {
    await pumpPage(tester, entries: [education]);

    await tester.tap(find.byTooltip('Löschen'));

    await tester.pumpAndSettle();

    expect(find.text('Ausbildung löschen?'), findsOneWidget);

    await tester.tap(find.text('Abbrechen'));

    await tester.pumpAndSettle();

    expect(currentState().draftEntries.length, 1);

    await tester.tap(find.byTooltip('Löschen'));

    await tester.pumpAndSettle();

    await tester.tap(
      find.descendant(
        of: find.byType(AppDeleteDialog),
        matching: find.text('Löschen'),
      ),
    );

    await tester.pumpAndSettle();

    expect(currentState().draftEntries, isEmpty);
    expect(currentState().savedEntries.length, 1);
    expect(currentState().hasUnsavedChanges, isTrue);
  });

  // ==================================================
  // SECTION: Save Education
  // ==================================================

  testWidgets('Saves draft changes successfully', (tester) async {
    await pumpPage(tester, entries: [education]);

    await tester.tap(find.byTooltip('Deaktivieren'));

    await tester.pumpAndSettle();

    expect(currentState().hasUnsavedChanges, isTrue);
    expect(currentState().draftEntries.single.isActive, isFalse);
    expect(currentState().savedEntries.single.isActive, isTrue);

    await tester.tap(find.text('Speichern'));

    await tester.pumpAndSettle();

    expect(currentState().hasUnsavedChanges, isFalse);
    expect(currentState().savedEntries.single.isActive, isFalse);
    expect(repository.savedEntries.single.isActive, isFalse);

    expect(
      find.text('Ausbildungsdaten erfolgreich gespeichert.'),
      findsOneWidget,
    );
  });

  // ==================================================
  // SECTION: Discard Changes
  // ==================================================

  testWidgets('Discards unsaved education changes', (tester) async {
    await pumpPage(tester, entries: [education]);

    await tester.tap(find.byTooltip('Deaktivieren'));

    await tester.pumpAndSettle();

    expect(currentState().hasUnsavedChanges, isTrue);

    final toolbar = tester.widget<AppSaveToolbar>(find.byType(AppSaveToolbar));

    final VoidCallback? discardAction = toolbar.onDiscard;

    expect(discardAction, isNotNull);

    discardAction!();

    await tester.pumpAndSettle();

    expect(find.text('Änderungen verwerfen?'), findsOneWidget);

    await tester.tap(
      find.descendant(
        of: find.byType(AppDeleteDialog),
        matching: find.text('Verwerfen'),
      ),
    );

    await tester.pumpAndSettle();

    expect(currentState().draftEntries.single.isActive, isTrue);
    expect(currentState().hasUnsavedChanges, isFalse);
  });

  // ==================================================
  // SECTION: Save Failure
  // ==================================================

  testWidgets('Preserves draft when saving fails', (tester) async {
    await pumpPage(tester, entries: [education], failOnSave: true);

    await tester.tap(find.byTooltip('Deaktivieren'));

    await tester.pumpAndSettle();

    await tester.tap(find.text('Speichern'));

    await tester.pumpAndSettle();

    expect(
      find.text('Die Ausbildungsdaten konnten nicht gespeichert werden.'),
      findsOneWidget,
    );

    expect(currentState().draftEntries.single.isActive, isFalse);
    expect(currentState().savedEntries.single.isActive, isTrue);
    expect(currentState().hasUnsavedChanges, isTrue);
    expect(currentState().isSaving, isFalse);
  });
}

// ==================================================
// SECTION: Test Education Repository
// ==================================================

class _TestEducationRepository extends EducationRepository {
  List<EducationEntry> savedEntries;

  final bool failOnSave;

  _TestEducationRepository({
    required List<EducationEntry> entries,
    this.failOnSave = false,
  }) : savedEntries = List.of(entries),
       super(
         profileStorage: ProfileStorageService(
           storagePaths: StoragePaths(Directory.systemTemp),
           jsonStorage: const JsonStorageService(),
         ),
       );

  @override
  Future<List<EducationEntry>> load() async {
    return List.of(savedEntries);
  }

  @override
  Future<void> save(List<EducationEntry> education) async {
    if (failOnSave) {
      throw StateError('Test save failure');
    }

    savedEntries = List.of(education);
  }
}
