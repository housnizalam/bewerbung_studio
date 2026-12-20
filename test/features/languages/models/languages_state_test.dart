import 'package:flutter_test/flutter_test.dart';

import 'package:bewerbung_studio/features/languages/models/language.dart';
import 'package:bewerbung_studio/features/languages/models/language_level.dart';
import 'package:bewerbung_studio/features/languages/models/languages_state.dart';

// ==================================================
// SECTION: Languages State Tests
// ==================================================

void main() {
  const german = Language(
    id: 'language-001',
    name: 'Deutsch',
    level: LanguageLevel.b2,
  );

  const english = Language(
    id: 'language-002',
    name: 'Englisch',
    level: LanguageLevel.b1,
    isActive: false,
  );

  // ==================================================
  // SECTION: Initial State
  // ==================================================

  test('Creates initial state without unsaved changes', () {
    final state = LanguagesState.initial([german, english]);

    expect(state.hasUnsavedChanges, isFalse);
    expect(state.isSaving, isFalse);
    expect(state.totalCount, 2);
    expect(state.activeCount, 1);
    expect(state.inactiveCount, 1);
  });

  // ==================================================
  // SECTION: Detect Added and Removed Languages
  // ==================================================

  test('Detects added and removed languages', () {
    final state = LanguagesState.initial([german]);

    final added = state.copyWith(draftLanguages: [german, english]);

    final removed = state.copyWith(draftLanguages: []);

    expect(added.hasUnsavedChanges, isTrue);
    expect(removed.hasUnsavedChanges, isTrue);
  });

  // ==================================================
  // SECTION: Detect Name Changes
  // ==================================================

  test('Detects language name changes', () {
    final state = LanguagesState.initial([german]);

    final updated = state.copyWith(
      draftLanguages: [german.copyWith(name: 'German')],
    );

    expect(updated.hasUnsavedChanges, isTrue);
  });

  // ==================================================
  // SECTION: Detect Level Changes
  // ==================================================

  test('Detects language level changes', () {
    final state = LanguagesState.initial([german]);

    final updated = state.copyWith(
      draftLanguages: [german.copyWith(level: LanguageLevel.c1)],
    );

    expect(updated.hasUnsavedChanges, isTrue);

    expect(updated.savedLanguages.first.level, LanguageLevel.b2);

    expect(updated.draftLanguages.first.level, LanguageLevel.c1);
  });

  // ==================================================
  // SECTION: Detect Active State Changes
  // ==================================================

  test('Detects activation changes', () {
    final state = LanguagesState.initial([german]);

    final updated = state.copyWith(
      draftLanguages: [german.copyWith(isActive: false)],
    );

    expect(updated.hasUnsavedChanges, isTrue);
    expect(updated.activeCount, 0);
    expect(updated.inactiveCount, 1);
  });

  // ==================================================
  // SECTION: Detect Order Changes
  // ==================================================

  test('Detects changes in language order', () {
    final state = LanguagesState.initial([german, english]);

    final updated = state.copyWith(draftLanguages: [english, german]);

    expect(updated.hasUnsavedChanges, isTrue);
  });

  // ==================================================
  // SECTION: Reverted Changes
  // ==================================================

  test('Detects when all changes have been reverted', () {
    final state = LanguagesState.initial([german]);

    final modified = state.copyWith(
      draftLanguages: [german.copyWith(level: LanguageLevel.c1)],
    );

    final reverted = modified.copyWith(draftLanguages: [german.copyWith()]);

    expect(modified.hasUnsavedChanges, isTrue);
    expect(reverted.hasUnsavedChanges, isFalse);
  });

  // ==================================================
  // SECTION: Active Saved Languages
  // ==================================================

  test('Exposes only active saved languages for PDF', () {
    final state = LanguagesState.initial([german, english]);

    final updated = state.copyWith(
      draftLanguages: [
        german.copyWith(isActive: false),
        english.copyWith(isActive: true),
      ],
    );

    expect(updated.activeSavedLanguages.length, 1);
    expect(updated.activeSavedLanguages.first.id, german.id);
    expect(updated.activeSavedLanguages.first.isActive, isTrue);
  });

  // ==================================================
  // SECTION: Immutable Lists
  // ==================================================

  test('Prevents external modification of language lists', () {
    final source = [german];
    final state = LanguagesState.initial(source);

    source.add(english);

    expect(state.savedLanguages.length, 1);
    expect(state.draftLanguages.length, 1);

    expect(() => state.savedLanguages.add(english), throwsUnsupportedError);

    expect(() => state.draftLanguages.add(english), throwsUnsupportedError);
  });

  // ==================================================
  // SECTION: Saving State
  // ==================================================

  test('Updates saving state without changing languages', () {
    final state = LanguagesState.initial([german]);

    final saving = state.copyWith(isSaving: true);

    expect(saving.isSaving, isTrue);
    expect(state.isSaving, isFalse);
    expect(saving.hasUnsavedChanges, isFalse);
    expect(saving.totalCount, 1);
  });
}
