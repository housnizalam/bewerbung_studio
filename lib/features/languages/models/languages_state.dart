import 'language.dart';

// ==================================================
// SECTION: Languages State
// ==================================================

class LanguagesState {
  final List<Language> savedLanguages;
  final List<Language> draftLanguages;
  final bool isSaving;

  LanguagesState({
    required List<Language> savedLanguages,
    required List<Language> draftLanguages,
    this.isSaving = false,
  }) : savedLanguages = List.unmodifiable(savedLanguages),
       draftLanguages = List.unmodifiable(draftLanguages);

  // ==================================================
  // SECTION: Initial State
  // ==================================================

  factory LanguagesState.initial(List<Language> languages) {
    return LanguagesState(savedLanguages: languages, draftLanguages: languages);
  }

  // ==================================================
  // SECTION: Computed Properties
  // ==================================================

  bool get hasUnsavedChanges {
    if (savedLanguages.length != draftLanguages.length) {
      return true;
    }

    for (var i = 0; i < savedLanguages.length; i++) {
      final saved = savedLanguages[i];
      final draft = draftLanguages[i];

      if (saved.id != draft.id ||
          saved.name != draft.name ||
          saved.level != draft.level ||
          saved.isActive != draft.isActive) {
        return true;
      }
    }

    return false;
  }

  int get totalCount => draftLanguages.length;

  int get activeCount =>
      draftLanguages.where((language) => language.isActive).length;

  int get inactiveCount => totalCount - activeCount;

  List<Language> get activeSavedLanguages =>
      List.unmodifiable(savedLanguages.where((language) => language.isActive));

  // ==================================================
  // SECTION: Immutable Updates
  // ==================================================

  LanguagesState copyWith({
    List<Language>? savedLanguages,
    List<Language>? draftLanguages,
    bool? isSaving,
  }) {
    return LanguagesState(
      savedLanguages: savedLanguages ?? this.savedLanguages,
      draftLanguages: draftLanguages ?? this.draftLanguages,
      isSaving: isSaving ?? this.isSaving,
    );
  }
}
