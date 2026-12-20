import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers/storage_providers.dart';
import '../models/language.dart';
import '../models/language_level.dart';
import '../models/languages_state.dart';
import '../repositories/languages_repository.dart';

// ==================================================
// SECTION: Languages Repository Provider
// ==================================================

final languagesRepositoryProvider = Provider<LanguagesRepository>((ref) {
  return LanguagesRepository(profileStorage: ref.watch(profileStorageProvider));
});

// ==================================================
// SECTION: Languages State Provider
// ==================================================

final languagesProvider =
    AsyncNotifierProvider<LanguagesNotifier, LanguagesState>(
      LanguagesNotifier.new,
    );

// ==================================================
// SECTION: Languages Notifier
// ==================================================

class LanguagesNotifier extends AsyncNotifier<LanguagesState> {
  final _random = Random.secure();

  // ==================================================
  // SECTION: Load Languages
  // ==================================================

  @override
  Future<LanguagesState> build() async {
    final repository = ref.watch(languagesRepositoryProvider);

    final languages = await repository.load();

    return LanguagesState.initial(languages);
  }

  // ==================================================
  // SECTION: Add Language
  // ==================================================

  void addLanguage({required String name, required LanguageLevel level}) {
    final current = _requireEditableState();
    final normalizedName = _validateName(name);

    final language = Language(
      id: _generateId(current),
      name: normalizedName,
      level: level,
    );

    state = AsyncData(
      current.copyWith(draftLanguages: [...current.draftLanguages, language]),
    );
  }

  // ==================================================
  // SECTION: Update Language
  // ==================================================

  void updateLanguage({
    required String id,
    required String name,
    required LanguageLevel level,
  }) {
    final current = _requireEditableState();
    final normalizedName = _validateName(name);

    final index = _findLanguageIndex(current, id);
    final languages = [...current.draftLanguages];

    languages[index] = languages[index].copyWith(
      name: normalizedName,
      level: level,
    );

    state = AsyncData(current.copyWith(draftLanguages: languages));
  }

  // ==================================================
  // SECTION: Delete Language
  // ==================================================

  void deleteLanguage(String id) {
    final current = _requireEditableState();
    final index = _findLanguageIndex(current, id);

    final languages = [...current.draftLanguages];

    languages.removeAt(index);

    state = AsyncData(current.copyWith(draftLanguages: languages));
  }

  // ==================================================
  // SECTION: Toggle Active State
  // ==================================================

  void toggleLanguage(String id) {
    final current = _requireEditableState();
    final index = _findLanguageIndex(current, id);

    final languages = [...current.draftLanguages];
    final language = languages[index];

    languages[index] = language.copyWith(isActive: !language.isActive);

    state = AsyncData(current.copyWith(draftLanguages: languages));
  }

  // ==================================================
  // SECTION: Reorder Languages
  // ==================================================

  void reorderLanguages(int oldIndex, int newIndex) {
    final current = _requireEditableState();
    final languages = [...current.draftLanguages];

    if (oldIndex < 0 ||
        oldIndex >= languages.length ||
        newIndex < 0 ||
        newIndex > languages.length) {
      throw RangeError('Invalid language position.');
    }

    // Adjust index for Flutter ReorderableListView.
    if (newIndex > oldIndex) {
      newIndex--;
    }

    final language = languages.removeAt(oldIndex);
    languages.insert(newIndex, language);

    state = AsyncData(current.copyWith(draftLanguages: languages));
  }

  // ==================================================
  // SECTION: Save Languages
  // ==================================================

  Future<void> save() async {
    final current = _requireEditableState();

    if (!current.hasUnsavedChanges) return;

    state = AsyncData(current.copyWith(isSaving: true));

    try {
      final repository = ref.read(languagesRepositoryProvider);

      await repository.save(current.draftLanguages);

      state = AsyncData(LanguagesState.initial(current.draftLanguages));
    } catch (_) {
      // Preserve the draft when saving fails.
      state = AsyncData(current.copyWith(isSaving: false));

      rethrow;
    }
  }

  // ==================================================
  // SECTION: Discard Unsaved Changes
  // ==================================================

  void discardChanges() {
    final current = _requireEditableState();

    state = AsyncData(LanguagesState.initial(current.savedLanguages));
  }

  // ==================================================
  // SECTION: Editable State Guard
  // ==================================================

  LanguagesState _requireEditableState() {
    final current = state.asData?.value;

    if (current == null || current.isSaving) {
      throw StateError('Languages are not ready for editing.');
    }

    return current;
  }

  // ==================================================
  // SECTION: Find Language
  // ==================================================

  int _findLanguageIndex(LanguagesState current, String id) {
    final index = current.draftLanguages.indexWhere(
      (language) => language.id == id,
    );

    if (index == -1) {
      throw StateError('Language not found: $id');
    }

    return index;
  }

  // ==================================================
  // SECTION: Name Validation
  // ==================================================

  String _validateName(String name) {
    final normalizedName = name.trim();

    if (normalizedName.isEmpty) {
      throw ArgumentError('Language name must not be empty.');
    }

    return normalizedName;
  }

  // ==================================================
  // SECTION: Unique ID Generation
  // ==================================================

  String _generateId(LanguagesState current) {
    String id;

    do {
      id = List.generate(
        16,
        (_) => _random.nextInt(256).toRadixString(16).padLeft(2, '0'),
      ).join();
    } while (current.draftLanguages.any((language) => language.id == id) ||
        current.savedLanguages.any((language) => language.id == id));

    return id;
  }
}
