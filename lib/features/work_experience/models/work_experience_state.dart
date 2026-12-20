import 'work_experience.dart';

// ==================================================
// SECTION: Work Experience State
// ==================================================

class WorkExperienceState {
  final List<WorkExperience> savedExperiences;
  final List<WorkExperience> draftExperiences;

  final bool isSaving;

  WorkExperienceState({
    required List<WorkExperience> savedExperiences,
    required List<WorkExperience> draftExperiences,
    this.isSaving = false,
  }) : savedExperiences = List.unmodifiable(savedExperiences),
       draftExperiences = List.unmodifiable(draftExperiences);

  // ==================================================
  // SECTION: Initial State
  // ==================================================

  factory WorkExperienceState.initial(List<WorkExperience> experiences) {
    return WorkExperienceState(
      savedExperiences: experiences,
      draftExperiences: experiences,
    );
  }

  // ==================================================
  // SECTION: Computed Properties
  // ==================================================

  bool get hasUnsavedChanges {
    if (savedExperiences.length != draftExperiences.length) {
      return true;
    }

    for (var i = 0; i < savedExperiences.length; i++) {
      final saved = savedExperiences[i];
      final draft = draftExperiences[i];

      if (saved.id != draft.id ||
          saved.jobTitle != draft.jobTitle ||
          saved.company != draft.company ||
          saved.location != draft.location ||
          saved.startDate != draft.startDate ||
          saved.endDate != draft.endDate ||
          saved.description != draft.description ||
          saved.isActive != draft.isActive) {
        return true;
      }
    }

    return false;
  }

  int get totalCount => draftExperiences.length;

  int get activeCount =>
      draftExperiences.where((experience) => experience.isActive).length;

  int get inactiveCount => totalCount - activeCount;

  List<WorkExperience> get activeSavedExperiences => List.unmodifiable(
    savedExperiences.where((experience) => experience.isActive),
  );

  // ==================================================
  // SECTION: Immutable Updates
  // ==================================================

  WorkExperienceState copyWith({
    List<WorkExperience>? savedExperiences,
    List<WorkExperience>? draftExperiences,
    bool? isSaving,
  }) {
    return WorkExperienceState(
      savedExperiences: savedExperiences ?? this.savedExperiences,

      draftExperiences: draftExperiences ?? this.draftExperiences,

      isSaving: isSaving ?? this.isSaving,
    );
  }
}
