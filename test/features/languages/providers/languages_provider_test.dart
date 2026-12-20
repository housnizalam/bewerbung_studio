import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:bewerbung_studio/core/providers/storage_providers.dart';
import 'package:bewerbung_studio/core/storage/storage_paths.dart';
import 'package:bewerbung_studio/features/languages/models/language_level.dart';
import 'package:bewerbung_studio/features/languages/models/languages_state.dart';
import 'package:bewerbung_studio/features/languages/providers/languages_provider.dart';

// ==================================================
// SECTION: Languages Provider Tests
// ==================================================

void main() {
  late Directory tempDirectory;
  late StoragePaths storagePaths;
  late ProviderContainer container;
  late LanguagesNotifier notifier;

  LanguagesState currentState() {
    return container.read(languagesProvider).asData!.value;
  }

  void addGerman() {
    notifier.addLanguage(name: 'Deutsch', level: LanguageLevel.b2);
  }

  void addEnglish() {
    notifier.addLanguage(name: 'Englisch', level: LanguageLevel.b1);
  }

  // ==================================================
  // SECTION: Test Environment
  // ==================================================

  setUp(() async {
    tempDirectory = await Directory.systemTemp.createTemp(
      'languages_provider_test_',
    );

    storagePaths = StoragePaths(tempDirectory);

    await storagePaths.createDirectories();

    container = ProviderContainer(
      overrides: [storagePathsProvider.overrideWithValue(storagePaths)],
    );

    await container.read(languagesProvider.future);

    notifier = container.read(languagesProvider.notifier);
  });

  tearDown(() async {
    container.dispose();

    await tempDirectory.delete(recursive: true);
  });

  // ==================================================
  // SECTION: Initial State
  // ==================================================

  test('Loads an empty initial state', () {
    final current = currentState();

    expect(current.savedLanguages, isEmpty);
    expect(current.draftLanguages, isEmpty);
    expect(current.hasUnsavedChanges, isFalse);
  });

  // ==================================================
  // SECTION: Add Language
  // ==================================================

  test('Adds active languages with unique IDs', () {
    addGerman();
    addEnglish();

    final current = currentState();

    expect(current.totalCount, 2);
    expect(current.activeCount, 2);
    expect(current.hasUnsavedChanges, isTrue);
    expect(current.savedLanguages, isEmpty);

    expect(current.draftLanguages[0].id, isNot(current.draftLanguages[1].id));
  });

  // ==================================================
  // SECTION: Update Language
  // ==================================================

  test('Updates language while preserving ID and activation', () {
    addGerman();

    final id = currentState().draftLanguages.first.id;

    notifier.toggleLanguage(id);

    notifier.updateLanguage(id: id, name: 'German', level: LanguageLevel.c1);

    final language = currentState().draftLanguages.first;

    expect(language.id, id);
    expect(language.name, 'German');
    expect(language.level, LanguageLevel.c1);
    expect(language.isActive, isFalse);
  });

  // ==================================================
  // SECTION: Delete Language
  // ==================================================

  test('Deletes a selected language from the draft', () {
    addGerman();
    addEnglish();

    final id = currentState().draftLanguages.first.id;

    notifier.deleteLanguage(id);

    expect(currentState().totalCount, 1);
    expect(currentState().draftLanguages.first.name, 'Englisch');
  });

  // ==================================================
  // SECTION: Toggle Language
  // ==================================================

  test('Toggles language activation without deleting it', () {
    addGerman();

    final id = currentState().draftLanguages.first.id;

    notifier.toggleLanguage(id);

    expect(currentState().totalCount, 1);
    expect(currentState().activeCount, 0);
    expect(currentState().inactiveCount, 1);

    notifier.toggleLanguage(id);

    expect(currentState().activeCount, 1);
    expect(currentState().inactiveCount, 0);
  });

  // ==================================================
  // SECTION: Reorder Languages
  // ==================================================

  test('Reorders languages while preserving their IDs', () {
    addGerman();
    addEnglish();

    notifier.addLanguage(name: 'Arabisch', level: LanguageLevel.native);

    final id = currentState().draftLanguages.first.id;

    notifier.reorderLanguages(0, 3);

    final current = currentState();

    expect(current.draftLanguages.map((language) => language.name).toList(), [
      'Englisch',
      'Arabisch',
      'Deutsch',
    ]);

    expect(current.draftLanguages.last.id, id);
  });

  // ==================================================
  // SECTION: Invalid Reorder Position
  // ==================================================

  test('Rejects invalid reorder positions', () {
    addGerman();

    expect(() => notifier.reorderLanguages(-1, 0), throwsRangeError);

    expect(() => notifier.reorderLanguages(0, 2), throwsRangeError);

    expect(currentState().totalCount, 1);
  });

  // ==================================================
  // SECTION: Manual Save
  // ==================================================

  test('Persists languages only after explicit saving', () async {
    addGerman();

    expect(await storagePaths.profileFile.exists(), isFalse);

    await notifier.save();

    expect(await storagePaths.profileFile.exists(), isTrue);

    expect(currentState().hasUnsavedChanges, isFalse);
    expect(currentState().savedLanguages.length, 1);

    final repository = container.read(languagesRepositoryProvider);

    final restored = await repository.load();

    expect(restored.first.name, 'Deutsch');
    expect(restored.first.level, LanguageLevel.b2);
  });

  // ==================================================
  // SECTION: Active Saved Languages
  // ==================================================

  test('Exposes only active saved languages for PDF', () async {
    addGerman();
    addEnglish();

    final englishId = currentState().draftLanguages.last.id;

    notifier.toggleLanguage(englishId);

    await notifier.save();

    expect(currentState().savedLanguages.length, 2);
    expect(currentState().activeSavedLanguages.length, 1);

    notifier.toggleLanguage(englishId);

    final germanId = currentState().draftLanguages.first.id;

    notifier.updateLanguage(
      id: germanId,
      name: 'Deutsch',
      level: LanguageLevel.c1,
    );

    expect(currentState().activeCount, 2);

    // Unsaved changes must not affect PDF data.
    expect(currentState().activeSavedLanguages.length, 1);

    expect(currentState().activeSavedLanguages.first.level, LanguageLevel.b2);
  });

  // ==================================================
  // SECTION: Discard Changes
  // ==================================================

  test('Discards unsaved changes', () async {
    addGerman();

    await notifier.save();

    final id = currentState().draftLanguages.first.id;

    notifier.updateLanguage(id: id, name: 'Deutsch', level: LanguageLevel.c1);

    addEnglish();

    notifier.discardChanges();

    expect(currentState().totalCount, 1);
    expect(currentState().hasUnsavedChanges, isFalse);

    expect(currentState().draftLanguages.first.level, LanguageLevel.b2);
  });

  // ==================================================
  // SECTION: Name Validation
  // ==================================================

  test('Rejects empty names and trims whitespace', () {
    expect(
      () => notifier.addLanguage(name: '   ', level: LanguageLevel.a1),
      throwsArgumentError,
    );

    notifier.addLanguage(name: '  Deutsch  ', level: LanguageLevel.b2);

    expect(currentState().draftLanguages.first.name, 'Deutsch');
  });

  // ==================================================
  // SECTION: Save Failure
  // ==================================================

  test('Preserves unsaved changes when saving fails', () async {
    addGerman();

    final jsonStorage = container.read(jsonStorageProvider);

    // Simulate an unsupported storage schema.
    await jsonStorage.write(storagePaths.profileFile, {'schemaVersion': 999});

    await expectLater(notifier.save(), throwsA(isA<FormatException>()));

    expect(currentState().isSaving, isFalse);
    expect(currentState().hasUnsavedChanges, isTrue);
    expect(currentState().savedLanguages, isEmpty);

    expect(currentState().draftLanguages.first.name, 'Deutsch');
  });
}
