import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:bewerbung_studio/core/storage/profile_storage_service.dart';
import 'package:bewerbung_studio/l10n/app_localizations.dart';

import 'package:bewerbung_studio/features/languages/models/language.dart';
import 'package:bewerbung_studio/features/languages/models/language_level.dart';
import 'package:bewerbung_studio/features/languages/pages/languages_page.dart';
import 'package:bewerbung_studio/features/languages/providers/languages_provider.dart';
import 'package:bewerbung_studio/features/languages/repositories/languages_repository.dart';

// ==================================================
// SECTION: Fake Languages Repository
// ==================================================

class FakeLanguagesRepository implements LanguagesRepository {
  List<Language> languages;

  bool failOnLoad = false;
  bool failOnSave = false;

  FakeLanguagesRepository({List<Language> languages = const []})
    : languages = List.of(languages);

  @override
  ProfileStorageService get profileStorage {
    throw UnsupportedError('Storage is not used in widget tests.');
  }

  @override
  Future<List<Language>> load() async {
    if (failOnLoad) {
      throw StateError('Test load failure');
    }

    return List.of(languages);
  }

  @override
  Future<void> save(List<Language> languages) async {
    if (failOnSave) {
      throw StateError('Test save failure');
    }

    this.languages = List.of(languages);
  }
}

// ==================================================
// SECTION: Languages Page Tests
// ==================================================

void main() {
  const german = Language(
    id: 'language-001',
    name: 'Deutsch',
    level: LanguageLevel.b2,
  );

  Widget createTestWidget(FakeLanguagesRepository repository) {
    return ProviderScope(
      overrides: [languagesRepositoryProvider.overrideWithValue(repository)],

      child: MaterialApp(
        locale: const Locale('de'),

        localizationsDelegates: AppLocalizations.localizationsDelegates,

        supportedLocales: AppLocalizations.supportedLocales,

        home: const Scaffold(body: LanguagesPage()),
      ),
    );
  }

  // ==================================================
  // SECTION: Initial Page
  // ==================================================

  testWidgets('Displays the empty languages page', (tester) async {
    final repository = FakeLanguagesRepository();

    await tester.pumpWidget(createTestWidget(repository));

    await tester.pumpAndSettle();

    expect(find.text('Sprachkenntnisse'), findsOneWidget);

    expect(find.text('Noch keine Sprachen vorhanden.'), findsOneWidget);
  });

  // ==================================================
  // SECTION: Add and Save Language
  // ==================================================

  testWidgets('Adds and saves a language', (tester) async {
    final repository = FakeLanguagesRepository();

    await tester.pumpWidget(createTestWidget(repository));

    await tester.pumpAndSettle();

    await tester.tap(find.text('Hinzufügen'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextFormField), 'Deutsch');

    await tester.tap(find.byType(DropdownButtonFormField<LanguageLevel>));

    await tester.pumpAndSettle();

    await tester.tap(find.text('B2').last);
    await tester.pumpAndSettle();

    await tester.tap(find.text('Übernehmen'));
    await tester.pumpAndSettle();

    expect(find.text('Deutsch'), findsOneWidget);
    expect(repository.languages, isEmpty);

    await tester.tap(find.text('Speichern'));
    await tester.pumpAndSettle();

    expect(repository.languages.length, 1);
    expect(repository.languages.first.name, 'Deutsch');
    expect(repository.languages.first.level, LanguageLevel.b2);

    expect(find.text('Sprachen erfolgreich gespeichert.'), findsOneWidget);
  });

  // ==================================================
  // SECTION: Edit Language
  // ==================================================

  testWidgets('Edits a language without saving immediately', (tester) async {
    final repository = FakeLanguagesRepository(languages: [german]);

    await tester.pumpWidget(createTestWidget(repository));

    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Bearbeiten'));
    await tester.pumpAndSettle();

    await tester.tap(find.byType(DropdownButtonFormField<LanguageLevel>));

    await tester.pumpAndSettle();

    await tester.tap(find.text('C1').last);
    await tester.pumpAndSettle();

    await tester.tap(find.text('Übernehmen'));
    await tester.pumpAndSettle();

    expect(find.text('C1'), findsOneWidget);

    expect(repository.languages.first.level, LanguageLevel.b2);
  });

  // ==================================================
  // SECTION: Delete Language
  // ==================================================

  testWidgets('Deletes a language after confirmation', (tester) async {
    final repository = FakeLanguagesRepository(languages: [german]);

    await tester.pumpWidget(createTestWidget(repository));

    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Löschen'));
    await tester.pumpAndSettle();

    expect(find.text('Sprache löschen?'), findsOneWidget);

    await tester.tap(find.text('Löschen'));
    await tester.pumpAndSettle();

    expect(find.text('Noch keine Sprachen vorhanden.'), findsOneWidget);

    // The deletion has not been saved yet.
    expect(repository.languages.length, 1);
  });

  // ==================================================
  // SECTION: Discard Changes
  // ==================================================

  testWidgets('Restores saved languages after discarding', (tester) async {
    final repository = FakeLanguagesRepository(languages: [german]);

    await tester.pumpWidget(createTestWidget(repository));

    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Deaktivieren'));
    await tester.pumpAndSettle();

    expect(find.byTooltip('Aktivieren'), findsOneWidget);

    final context = tester.element(find.byType(LanguagesPage));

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
    final repository = FakeLanguagesRepository()..failOnLoad = true;

    await tester.pumpWidget(createTestWidget(repository));

    await tester.pumpAndSettle();

    expect(
      find.text('Die Sprachen konnten nicht geladen werden.'),
      findsOneWidget,
    );

    final context = tester.element(find.byType(LanguagesPage));

    final l10n = AppLocalizations.of(context)!;

    repository.failOnLoad = false;

    await tester.tap(find.text(l10n.retry));
    await tester.pumpAndSettle();

    expect(find.text('Noch keine Sprachen vorhanden.'), findsOneWidget);
  });

  // ==================================================
  // SECTION: Save Error
  // ==================================================

  testWidgets('Preserves draft when saving fails', (tester) async {
    final repository = FakeLanguagesRepository(languages: [german])
      ..failOnSave = true;

    await tester.pumpWidget(createTestWidget(repository));

    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Deaktivieren'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Speichern'));
    await tester.pumpAndSettle();

    expect(
      find.text('Die Sprachen konnten nicht gespeichert werden.'),
      findsOneWidget,
    );

    expect(find.byTooltip('Aktivieren'), findsOneWidget);

    expect(repository.languages.first.isActive, isTrue);
  });
}
