import 'package:bewerbung_studio/features/skills/models/skill.dart';
import 'package:bewerbung_studio/features/skills/models/skill_category.dart';
import 'package:bewerbung_studio/features/skills/models/skill_group.dart';

// ==================================================
// SECTION: Skills State
// ==================================================

class SkillsState {
  final List<Skill> savedSkills;
  final List<Skill> draftSkills;

  final List<SkillCategory> savedCategories;
  final List<SkillCategory> draftCategories;

  final bool isSaving;

  SkillsState({
    required List<Skill> savedSkills,
    required List<Skill> draftSkills,
    List<SkillCategory> savedCategories = const [],
    List<SkillCategory> draftCategories = const [],
    this.isSaving = false,
  }) : savedSkills = List.unmodifiable(savedSkills),
       draftSkills = List.unmodifiable(draftSkills),
       savedCategories = List.unmodifiable(savedCategories),
       draftCategories = List.unmodifiable(draftCategories);

  // ==================================================
  // SECTION: Initial State
  // ==================================================

  factory SkillsState.initial(
    List<Skill> skills, {
    List<SkillCategory> categories = const [],
  }) {
    return SkillsState(
      savedSkills: skills,
      draftSkills: skills,
      savedCategories: categories,
      draftCategories: categories,
    );
  }

  // ==================================================
  // SECTION: Computed Properties
  // ==================================================

  bool get hasUnsavedChanges {
    if (savedSkills.length != draftSkills.length ||
        savedCategories.length != draftCategories.length) {
      return true;
    }

    for (var i = 0; i < savedSkills.length; i++) {
      final saved = savedSkills[i];
      final draft = draftSkills[i];

      if (saved.id != draft.id ||
          saved.name != draft.name ||
          saved.isActive != draft.isActive ||
          saved.categoryId != draft.categoryId) {
        return true;
      }
    }

    for (var i = 0; i < savedCategories.length; i++) {
      final saved = savedCategories[i];
      final draft = draftCategories[i];

      if (saved.id != draft.id || saved.name != draft.name) {
        return true;
      }
    }

    return false;
  }

  int get totalCount => draftSkills.length;

  int get activeCount => draftSkills.where((skill) => skill.isActive).length;

  int get inactiveCount => totalCount - activeCount;

  bool get hasCategories => draftCategories.isNotEmpty;

  /// Draft skills grouped for the management list, including empty categories.
  List<SkillGroup> get draftGroups =>
      groupSkills(draftSkills, draftCategories, keepEmpty: true);

  List<Skill> get activeSavedSkills =>
      List.unmodifiable(savedSkills.where((skill) => skill.isActive));

  // ==================================================
  // SECTION: Immutable Updates
  // ==================================================

  SkillsState copyWith({
    List<Skill>? savedSkills,
    List<Skill>? draftSkills,
    List<SkillCategory>? savedCategories,
    List<SkillCategory>? draftCategories,
    bool? isSaving,
  }) {
    return SkillsState(
      savedSkills: savedSkills ?? this.savedSkills,
      draftSkills: draftSkills ?? this.draftSkills,
      savedCategories: savedCategories ?? this.savedCategories,
      draftCategories: draftCategories ?? this.draftCategories,
      isSaving: isSaving ?? this.isSaving,
    );
  }
}
