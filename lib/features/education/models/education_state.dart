import 'education_entry.dart';

// ==================================================
// SECTION: Education State
// ==================================================

class EducationState {
  final List<EducationEntry> savedEntries;
  final List<EducationEntry> draftEntries;
  final bool isSaving;

  EducationState({
    required List<EducationEntry> savedEntries,
    required List<EducationEntry> draftEntries,
    this.isSaving = false,
  }) : savedEntries = List.unmodifiable(savedEntries),
       draftEntries = List.unmodifiable(draftEntries);

  // ==================================================
  // SECTION: Initial State
  // ==================================================

  factory EducationState.initial(List<EducationEntry> entries) {
    return EducationState(savedEntries: entries, draftEntries: entries);
  }

  // ==================================================
  // SECTION: Statistics
  // ==================================================

  int get totalCount => draftEntries.length;

  int get activeCount => draftEntries.where((entry) => entry.isActive).length;

  int get inactiveCount => totalCount - activeCount;

  // ==================================================
  // SECTION: Active Saved Education
  // ==================================================

  List<EducationEntry> get activeSavedEntries {
    return List.unmodifiable(savedEntries.where((entry) => entry.isActive));
  }

  // ==================================================
  // SECTION: Unsaved Changes
  // ==================================================

  bool get hasUnsavedChanges {
    if (savedEntries.length != draftEntries.length) {
      return true;
    }

    for (var index = 0; index < savedEntries.length; index++) {
      if (!_entriesEqual(savedEntries[index], draftEntries[index])) {
        return true;
      }
    }

    return false;
  }

  // ==================================================
  // SECTION: Entry Comparison
  // ==================================================

  bool _entriesEqual(EducationEntry first, EducationEntry second) {
    return first.id == second.id &&
        first.title == second.title &&
        first.institution == second.institution &&
        first.location == second.location &&
        first.startDate == second.startDate &&
        first.endDate == second.endDate &&
        first.description == second.description &&
        first.isActive == second.isActive;
  }

  // ==================================================
  // SECTION: Immutable State Update
  // ==================================================

  EducationState copyWith({
    List<EducationEntry>? savedEntries,
    List<EducationEntry>? draftEntries,
    bool? isSaving,
  }) {
    return EducationState(
      savedEntries: savedEntries ?? this.savedEntries,
      draftEntries: draftEntries ?? this.draftEntries,
      isSaving: isSaving ?? this.isSaving,
    );
  }
}
