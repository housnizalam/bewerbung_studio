import 'package:bewerbung_studio/features/skills/models/skill.dart';

// ==================================================
// SECTION: Skills State
// ==================================================

class SkillsState {
  final List<Skill> savedSkills;
  final List<Skill> draftSkills;
  final bool isSaving;

  SkillsState({
    required List<Skill> savedSkills,
    required List<Skill> draftSkills,
    this.isSaving = false,
  }) : savedSkills = List.unmodifiable(savedSkills),
       draftSkills = List.unmodifiable(draftSkills);

  // ==================================================
  // SECTION: Initial State
  // ==================================================

  factory SkillsState.initial(List<Skill> skills) {
    return SkillsState(savedSkills: skills, draftSkills: skills);
  }

  // ==================================================
  // SECTION: Computed Properties
  // ==================================================

  bool get hasUnsavedChanges {
    if (savedSkills.length != draftSkills.length) {
      return true;
    }

    for (var i = 0; i < savedSkills.length; i++) {
      final saved = savedSkills[i];
      final draft = draftSkills[i];

      if (saved.id != draft.id ||
          saved.name != draft.name ||
          saved.isActive != draft.isActive) {
        return true;
      }
    }

    return false;
  }

  int get totalCount => draftSkills.length;

  int get activeCount => draftSkills.where((skill) => skill.isActive).length;

  int get inactiveCount => totalCount - activeCount;

  List<Skill> get activeSavedSkills =>
      List.unmodifiable(savedSkills.where((skill) => skill.isActive));

  // ==================================================
  // SECTION: Immutable Updates
  // ==================================================

  SkillsState copyWith({
    List<Skill>? savedSkills,
    List<Skill>? draftSkills,
    bool? isSaving,
  }) {
    return SkillsState(
      savedSkills: savedSkills ?? this.savedSkills,
      draftSkills: draftSkills ?? this.draftSkills,
      isSaving: isSaving ?? this.isSaving,
    );
  }
}
