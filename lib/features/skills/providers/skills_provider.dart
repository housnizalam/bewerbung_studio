import 'dart:math';

import 'package:bewerbung_studio/core/providers/storage_providers.dart';
import 'package:bewerbung_studio/features/skills/models/skill.dart';
import 'package:bewerbung_studio/features/skills/models/skill_category.dart';
import 'package:bewerbung_studio/features/skills/models/skill_group.dart';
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
    final categories = await repository.loadCategories();

    return SkillsState.initial(skills, categories: categories);
  }

  // ==================================================
  // SECTION: Add Skill
  // ==================================================

  void addSkill(String name, {String? categoryId}) {
    final current = _requireEditableState();
    final normalizedName = _validateName(name);
    final normalizedCategoryId = _requireKnownCategory(current, categoryId);

    final skill = Skill(
      id: _generateId(current),
      name: normalizedName,
      categoryId: normalizedCategoryId,
    );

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
  // SECTION: Assign Skill Category
  // ==================================================

  void assignCategory({required String skillId, required String? categoryId}) {
    final current = _requireEditableState();
    final normalizedCategoryId = _requireKnownCategory(current, categoryId);

    final index = _findSkillIndex(current, skillId);
    final skills = [...current.draftSkills];

    skills[index] = skills[index].withCategory(normalizedCategoryId);

    state = AsyncData(current.copyWith(draftSkills: skills));
  }

  // ==================================================
  // SECTION: Add Category
  // ==================================================

  SkillCategory addCategory(String name) {
    final current = _requireEditableState();
    final normalizedName = _validateCategoryName(current, name);

    final category = SkillCategory(
      id: _generateId(current),
      name: normalizedName,
    );

    state = AsyncData(
      current.copyWith(draftCategories: [...current.draftCategories, category]),
    );

    return category;
  }

  // ==================================================
  // SECTION: Update Category
  // ==================================================

  void updateCategory({required String id, required String name}) {
    final current = _requireEditableState();
    final normalizedName = _validateCategoryName(current, name, ignoreId: id);

    final index = _findCategoryIndex(current, id);
    final categories = [...current.draftCategories];

    categories[index] = categories[index].copyWith(name: normalizedName);

    state = AsyncData(current.copyWith(draftCategories: categories));
  }

  // ==================================================
  // SECTION: Delete Category
  // ==================================================

  /// Removes a category and keeps its skills as uncategorized entries.
  void deleteCategory(String id) {
    final current = _requireEditableState();
    final index = _findCategoryIndex(current, id);

    final categories = [...current.draftCategories]..removeAt(index);
    final skills = [
      for (final skill in current.draftSkills)
        if (skill.categoryId == id) skill.withCategory(null) else skill,
    ];

    state = AsyncData(
      current.copyWith(draftCategories: categories, draftSkills: skills),
    );
  }

  // ==================================================
  // SECTION: Reorder Categories
  // ==================================================

  void reorderCategories(int oldIndex, int newIndex) {
    final current = _requireEditableState();
    final categories = [...current.draftCategories];

    if (oldIndex < 0 ||
        oldIndex >= categories.length ||
        newIndex < 0 ||
        newIndex > categories.length) {
      throw RangeError('Invalid skill category position.');
    }

    // Adjust index for Flutter ReorderableListView.

    if (newIndex > oldIndex) {
      newIndex--;
    }

    final category = categories.removeAt(oldIndex);

    categories.insert(newIndex, category);

    state = AsyncData(current.copyWith(draftCategories: categories));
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

  /// Reorders a skill inside [categoryId]. Without a category the unchanged
  /// category the skill is currently displayed in is used.
  void reorderSkills(int oldIndex, int newIndex, {String? categoryId}) {
    final current = _requireEditableState();
    final skills = [...current.draftSkills];
    final knownIds = {
      for (final category in current.draftCategories) category.id,
    };
    final group = resolveCategoryKey(categoryId, knownIds);
    final positions = [
      for (var i = 0; i < skills.length; i++)
        if (skillCategoryKey(skills[i], knownIds) == group) i,
    ];

    if (oldIndex < 0 ||
        oldIndex >= positions.length ||
        newIndex < 0 ||
        newIndex > positions.length) {
      throw RangeError('Invalid skill position.');
    }

    // Adjust index for Flutter ReorderableListView.

    if (newIndex > oldIndex) {
      newIndex--;
    }

    if (positions.length < 2 || oldIndex == newIndex) return;

    final moving = positions[oldIndex];
    final skill = skills.removeAt(moving);
    final remaining = [
      for (final position in positions)
        if (position != moving) position > moving ? position - 1 : position,
    ];
    final target = newIndex >= remaining.length
        ? remaining.last + 1
        : remaining[newIndex];

    skills.insert(target, skill);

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

      await repository.saveAll(
        skills: current.draftSkills,
        categories: current.draftCategories,
      );

      state = AsyncData(
        SkillsState.initial(
          current.draftSkills,
          categories: current.draftCategories,
        ),
      );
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

    state = AsyncData(
      SkillsState.initial(
        current.savedSkills,
        categories: current.savedCategories,
      ),
    );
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
  // SECTION: Find Category
  // ==================================================

  int _findCategoryIndex(SkillsState current, String id) {
    final index = current.draftCategories.indexWhere(
      (category) => category.id == id,
    );

    if (index == -1) {
      throw StateError('Skill category not found: $id');
    }

    return index;
  }

  // ==================================================
  // SECTION: Category Reference
  // ==================================================

  String? _requireKnownCategory(SkillsState current, String? categoryId) {
    final normalizedCategoryId = categoryId?.trim();

    if (normalizedCategoryId == null || normalizedCategoryId.isEmpty) {
      return null;
    }

    final exists = current.draftCategories.any(
      (category) => category.id == normalizedCategoryId,
    );

    if (!exists) {
      throw ArgumentError('Unknown skill category: $normalizedCategoryId');
    }

    return normalizedCategoryId;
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
  // SECTION: Category Name Validation
  // ==================================================

  String _validateCategoryName(
    SkillsState current,
    String name, {
    String? ignoreId,
  }) {
    final normalizedName = name.trim();

    if (normalizedName.isEmpty) {
      throw ArgumentError('Skill category name must not be empty.');
    }

    final exists = current.draftCategories.any(
      (category) =>
          category.id != ignoreId &&
          category.name.toLowerCase() == normalizedName.toLowerCase(),
    );

    if (exists) {
      throw ArgumentError('Skill category already exists.');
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
    } while (_isIdInUse(current, id));

    return id;
  }

  // ==================================================
  // SECTION: ID Collision Check
  // ==================================================

  bool _isIdInUse(SkillsState current, String id) {
    return current.draftSkills.any((skill) => skill.id == id) ||
        current.savedSkills.any((skill) => skill.id == id) ||
        current.draftCategories.any((category) => category.id == id) ||
        current.savedCategories.any((category) => category.id == id);
  }
}
