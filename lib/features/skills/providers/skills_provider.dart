import 'dart:math';

import 'package:bewerbung_studio/core/providers/storage_providers.dart';
import 'package:bewerbung_studio/features/skills/models/skill.dart';
import 'package:bewerbung_studio/features/skills/repositories/skills_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/skills_state.dart';

// ==================================================
// SECTION: Skills Repository Provider
// ==================================================

final skillsRepositoryProvider = Provider<SkillsRepository>((ref) {
  return SkillsRepository(profileStorage: ref.watch(profileStorageProvider));
});

// ==================================================
// SECTION: Skills State Provider
// ==================================================

final skillsProvider = AsyncNotifierProvider<SkillsNotifier, SkillsState>(
  SkillsNotifier.new,
);

// ==================================================
// SECTION: Skills Notifier
// ==================================================

class SkillsNotifier extends AsyncNotifier<SkillsState> {
  final _random = Random.secure();

  // ==================================================
  // SECTION: Load Skills
  // ==================================================

  @override
  Future<SkillsState> build() async {
    final repository = ref.watch(skillsRepositoryProvider);

    final skills = await repository.load();

    return SkillsState.initial(skills);
  }

  // ==================================================
  // SECTION: Add Skill
  // ==================================================

  void addSkill(String name) {
    final current = _requireEditableState();
    final normalizedName = _validateName(name);

    final skill = Skill(id: _generateId(current), name: normalizedName);

    state = AsyncData(
      current.copyWith(draftSkills: [...current.draftSkills, skill]),
    );
  }

  // ==================================================
  // SECTION: Update Skill
  // ==================================================

  void updateSkill({required String id, required String name}) {
    final current = _requireEditableState();
    final normalizedName = _validateName(name);

    final index = _findSkillIndex(current, id);
    final skills = [...current.draftSkills];

    skills[index] = skills[index].copyWith(name: normalizedName);

    state = AsyncData(current.copyWith(draftSkills: skills));
  }

  // ==================================================
  // SECTION: Delete Skill
  // ==================================================

  void deleteSkill(String id) {
    final current = _requireEditableState();
    final index = _findSkillIndex(current, id);

    final skills = [...current.draftSkills];

    skills.removeAt(index);

    state = AsyncData(current.copyWith(draftSkills: skills));
  }

  // ==================================================
  // SECTION: Toggle Active State
  // ==================================================

  void toggleSkill(String id) {
    final current = _requireEditableState();
    final index = _findSkillIndex(current, id);

    final skills = [...current.draftSkills];
    final skill = skills[index];

    skills[index] = skill.copyWith(isActive: !skill.isActive);

    state = AsyncData(current.copyWith(draftSkills: skills));
  }

  // ==================================================
  // SECTION: Reorder Skills
  // ==================================================

  void reorderSkills(int oldIndex, int newIndex) {
    final current = _requireEditableState();
    final skills = [...current.draftSkills];

    if (oldIndex < 0 ||
        oldIndex >= skills.length ||
        newIndex < 0 ||
        newIndex > skills.length) {
      throw RangeError('Invalid skill position.');
    }

    // Adjust index for Flutter ReorderableListView.

    if (newIndex > oldIndex) {
      newIndex--;
    }

    final skill = skills.removeAt(oldIndex);

    skills.insert(newIndex, skill);

    state = AsyncData(current.copyWith(draftSkills: skills));
  }

  // ==================================================
  // SECTION: Save Skills
  // ==================================================

  Future<void> save() async {
    final current = _requireEditableState();

    if (!current.hasUnsavedChanges) return;

    state = AsyncData(current.copyWith(isSaving: true));

    try {
      final repository = ref.read(skillsRepositoryProvider);

      await repository.save(current.draftSkills);

      state = AsyncData(SkillsState.initial(current.draftSkills));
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

    state = AsyncData(SkillsState.initial(current.savedSkills));
  }

  // ==================================================
  // SECTION: Editable State Guard
  // ==================================================

  SkillsState _requireEditableState() {
    final current = state.asData?.value;

    if (current == null || current.isSaving) {
      throw StateError('Skills are not ready for editing.');
    }

    return current;
  }

  // ==================================================
  // SECTION: Find Skill
  // ==================================================

  int _findSkillIndex(SkillsState current, String id) {
    final index = current.draftSkills.indexWhere((skill) => skill.id == id);

    if (index == -1) {
      throw StateError('Skill not found: $id');
    }

    return index;
  }

  // ==================================================
  // SECTION: Name Validation
  // ==================================================

  String _validateName(String name) {
    final normalizedName = name.trim();

    if (normalizedName.isEmpty) {
      throw ArgumentError('Skill name must not be empty.');
    }

    return normalizedName;
  }

  // ==================================================
  // SECTION: Unique ID Generation
  // ==================================================

  String _generateId(SkillsState current) {
    String id;

    do {
      id = List.generate(
        16,
        (_) => _random.nextInt(256).toRadixString(16).padLeft(2, '0'),
      ).join();
    } while (current.draftSkills.any((skill) => skill.id == id) ||
        current.savedSkills.any((skill) => skill.id == id));

    return id;
  }
}
