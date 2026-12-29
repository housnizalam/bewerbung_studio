import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:bewerbung_studio/core/providers/storage_providers.dart';
import 'package:bewerbung_studio/core/storage/storage_paths.dart';
import 'package:bewerbung_studio/features/skills/models/skill.dart';
import 'package:bewerbung_studio/features/skills/models/skills_state.dart';
import 'package:bewerbung_studio/features/skills/providers/skills_provider.dart';

// ==================================================
// SECTION: Skills Provider Tests
// ==================================================

void main() {
  late Directory tempDirectory;
  late StoragePaths storagePaths;
  late ProviderContainer container;
  late SkillsNotifier notifier;

  SkillsState currentState() {
    return container.read(skillsProvider).asData!.value;
  }

  List<String> skillNames() {
    return currentState().draftSkills.map((skill) => skill.name).toList();
  }

  List<String> categoryNames() {
    return currentState().draftCategories
        .map((category) => category.name)
        .toList();
  }

  // ==================================================
  // SECTION: Test Environment
  // ==================================================

  setUp(() async {
    tempDirectory = await Directory.systemTemp.createTemp(
      'skills_provider_test_',
    );

    storagePaths = StoragePaths(tempDirectory);

    await storagePaths.createDirectories();

    container = ProviderContainer(
      overrides: [storagePathsProvider.overrideWithValue(storagePaths)],
    );

    await container.read(skillsProvider.future);

    notifier = container.read(skillsProvider.notifier);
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

    expect(current.savedSkills, isEmpty);
    expect(current.draftSkills, isEmpty);
    expect(current.hasUnsavedChanges, isFalse);
  });

  // ==================================================
  // SECTION: Add Skill
  // ==================================================

  test('Adds active skills with unique IDs', () {
    notifier.addSkill('Flutter');
    notifier.addSkill('JavaScript');

    final current = currentState();

    expect(current.totalCount, 2);
    expect(current.activeCount, 2);
    expect(current.hasUnsavedChanges, isTrue);

    expect(current.draftSkills[0].id, isNot(current.draftSkills[1].id));

    expect(current.savedSkills, isEmpty);
  });

  // ==================================================
  // SECTION: Update Skill
  // ==================================================

  test('Updates a skill without changing its ID', () {
    notifier.addSkill('Flutter');

    final id = currentState().draftSkills.first.id;

    notifier.updateSkill(id: id, name: 'Flutter & Dart');

    final skill = currentState().draftSkills.first;

    expect(skill.id, id);
    expect(skill.name, 'Flutter & Dart');
    expect(skill.isActive, isTrue);
  });

  // ==================================================
  // SECTION: Delete Skill
  // ==================================================

  test('Deletes a selected skill from the draft', () {
    notifier.addSkill('Flutter');
    notifier.addSkill('SQL');

    final id = currentState().draftSkills.first.id;

    notifier.deleteSkill(id);

    expect(currentState().totalCount, 1);
    expect(currentState().draftSkills.first.name, 'SQL');
  });

  // ==================================================
  // SECTION: Toggle Skill
  // ==================================================

  test('Toggles skill activation without deleting it', () {
    notifier.addSkill('Flutter');

    final id = currentState().draftSkills.first.id;

    notifier.toggleSkill(id);

    expect(currentState().totalCount, 1);
    expect(currentState().activeCount, 0);
    expect(currentState().inactiveCount, 1);

    notifier.toggleSkill(id);

    expect(currentState().activeCount, 1);
    expect(currentState().inactiveCount, 0);
  });

  // ==================================================
  // SECTION: Reorder Skills
  // ==================================================

  test('Reorders skills while preserving their IDs', () {
    notifier.addSkill('Flutter');
    notifier.addSkill('JavaScript');
    notifier.addSkill('SQL');

    final id = currentState().draftSkills.first.id;

    notifier.reorderSkills(0, 3);

    final current = currentState();

    expect(current.draftSkills.map((skill) => skill.name).toList(), [
      'JavaScript',
      'SQL',
      'Flutter',
    ]);

    expect(current.draftSkills.last.id, id);
  });

  // ==================================================
  // SECTION: Manual Save
  // ==================================================

  test('Persists skills only after explicit saving', () async {
    notifier.addSkill('Flutter');

    expect(await storagePaths.profileFile.exists(), isFalse);

    await notifier.save();

    expect(await storagePaths.profileFile.exists(), isTrue);

    expect(currentState().hasUnsavedChanges, isFalse);
    expect(currentState().savedSkills.length, 1);

    final repository = container.read(skillsRepositoryProvider);

    final restored = await repository.load();

    expect(restored.first.name, 'Flutter');
  });

  // ==================================================
  // SECTION: Active Saved Skills
  // ==================================================

  test('Exposes only active saved skills for PDF', () async {
    notifier.addSkill('Flutter');
    notifier.addSkill('WordPress');

    final wordpressId = currentState().draftSkills.last.id;

    notifier.toggleSkill(wordpressId);

    await notifier.save();

    expect(currentState().savedSkills.length, 2);

    expect(
      currentState().activeSavedSkills.map((skill) => skill.name).toList(),
      ['Flutter'],
    );

    // Unsaved changes must not affect PDF data.

    notifier.toggleSkill(wordpressId);

    expect(currentState().activeCount, 2);
    expect(currentState().activeSavedSkills.length, 1);
  });

  // ==================================================
  // SECTION: Discard Changes
  // ==================================================

  test('Discards unsaved changes', () async {
    notifier.addSkill('Flutter');

    await notifier.save();

    notifier.addSkill('JavaScript');

    expect(currentState().hasUnsavedChanges, isTrue);

    notifier.discardChanges();

    expect(currentState().totalCount, 1);
    expect(currentState().hasUnsavedChanges, isFalse);
    expect(currentState().draftSkills.first.name, 'Flutter');
  });

  // ==================================================
  // SECTION: Name Validation
  // ==================================================

  test('Rejects empty names and trims whitespace', () {
    expect(() => notifier.addSkill('   '), throwsArgumentError);

    notifier.addSkill('  Flutter  ');

    expect(currentState().draftSkills.first.name, 'Flutter');
  });

  // ==================================================
  // SECTION: Immutable State
  // ==================================================

  test('Prevents external modification of skill lists', () {
    expect(
      () => currentState().draftSkills.add(
        const Skill(id: 'external', name: 'External Skill'),
      ),
      throwsUnsupportedError,
    );
  });

  // ==================================================
  // SECTION: Save Failure
  // ==================================================

  test('Preserves unsaved changes when saving fails', () async {
    notifier.addSkill('Flutter');

    // Simulate an unsupported storage schema.

    final jsonStorage = container.read(jsonStorageProvider);

    await jsonStorage.write(storagePaths.profileFile, {'schemaVersion': 999});

    await expectLater(notifier.save(), throwsA(isA<FormatException>()));

    expect(currentState().isSaving, isFalse);
    expect(currentState().hasUnsavedChanges, isTrue);
    expect(currentState().savedSkills, isEmpty);

    expect(currentState().draftSkills.first.name, 'Flutter');
  });

  // ==================================================
  // SECTION: Add Category
  // ==================================================

  test('Adds categories with unique IDs and trimmed names', () {
    final languages = notifier.addCategory('  Sprachen  ');
    final tools = notifier.addCategory('Tools');

    final current = currentState();

    expect(categoryNames(), ['Sprachen', 'Tools']);
    expect(languages.name, 'Sprachen');
    expect(languages.id, isNot(tools.id));
    expect(current.savedCategories, isEmpty);
    expect(current.hasUnsavedChanges, isTrue);
  });

  test('Rejects empty and duplicate category names', () {
    notifier.addCategory('Sprachen');

    expect(() => notifier.addCategory('   '), throwsArgumentError);
    expect(() => notifier.addCategory('sprachen'), throwsArgumentError);
    expect(categoryNames(), ['Sprachen']);
  });

  // ==================================================
  // SECTION: Update Category
  // ==================================================

  test('Renames a category without changing its ID', () {
    final languages = notifier.addCategory('Sprachen');

    notifier.updateCategory(id: languages.id, name: ' Sprachen & Tools ');

    final current = currentState();

    expect(current.draftCategories.single.id, languages.id);
    expect(current.draftCategories.single.name, 'Sprachen & Tools');
  });

  test('Allows the own name but rejects other duplicates', () {
    final languages = notifier.addCategory('Sprachen');
    notifier.addCategory('Daten');

    notifier.updateCategory(id: languages.id, name: 'Sprachen');

    expect(categoryNames(), ['Sprachen', 'Daten']);

    expect(
      () => notifier.updateCategory(id: languages.id, name: 'daten'),
      throwsArgumentError,
    );

    expect(
      () => notifier.updateCategory(id: 'missing', name: 'Neu'),
      throwsStateError,
    );
  });

  // ==================================================
  // SECTION: Reorder Categories
  // ==================================================

  test('Moves categories with ReorderableListView indices', () {
    final languages = notifier.addCategory('Sprachen');
    final data = notifier.addCategory('Daten');
    final tools = notifier.addCategory('Tools');

    notifier.reorderCategories(0, 2);

    expect(categoryNames(), ['Daten', 'Sprachen', 'Tools']);

    notifier.reorderCategories(2, 0);

    final current = currentState();

    expect(categoryNames(), ['Tools', 'Daten', 'Sprachen']);
    expect(current.hasUnsavedChanges, isTrue);

    expect(
      current.draftCategories.map((category) => category.id),
      containsAll([languages.id, data.id, tools.id]),
    );
  });

  test('Rejects invalid category positions', () {
    notifier.addCategory('Sprachen');

    expect(() => notifier.reorderCategories(1, 0), throwsRangeError);
    expect(() => notifier.reorderCategories(0, 2), throwsRangeError);
  });

  // ==================================================
  // SECTION: Assign Skill Category
  // ==================================================

  test('Assigns and clears a skill category', () {
    final languages = notifier.addCategory('Sprachen');

    notifier.addSkill('Dart');

    final skillId = currentState().draftSkills.first.id;

    notifier.assignCategory(skillId: skillId, categoryId: languages.id);

    expect(currentState().draftSkills.first.categoryId, languages.id);

    notifier.assignCategory(skillId: skillId, categoryId: '   ');

    expect(currentState().draftSkills.first.categoryId, isNull);
  });

  test('Rejects unknown category assignments', () {
    notifier.addSkill('Dart');

    final skillId = currentState().draftSkills.first.id;

    expect(
      () => notifier.assignCategory(skillId: skillId, categoryId: 'missing'),
      throwsArgumentError,
    );

    expect(
      () => notifier.addSkill('SQL', categoryId: 'missing'),
      throwsArgumentError,
    );

    expect(currentState().draftSkills.map((skill) => skill.name).toList(), [
      'Dart',
    ]);
  });

  // ==================================================
  // SECTION: Grouped Skill Reorder
  // ==================================================

  test('Reorders skills inside a category without touching other groups', () {
    final languages = notifier.addCategory('Sprachen');
    final data = notifier.addCategory('Daten');

    notifier.addSkill('Dart', categoryId: languages.id);
    notifier.addSkill('Git');
    notifier.addSkill('SQL', categoryId: languages.id);
    notifier.addSkill('Excel', categoryId: data.id);

    notifier.reorderSkills(0, 2, categoryId: languages.id);

    expect(skillNames(), ['Git', 'SQL', 'Dart', 'Excel']);
  });

  test('Reorders uncategorized skills while categories exist', () {
    final languages = notifier.addCategory('Sprachen');

    notifier.addSkill('Dart', categoryId: languages.id);
    notifier.addSkill('Git');
    notifier.addSkill('SQL');

    notifier.reorderSkills(1, 0);

    expect(skillNames(), ['Dart', 'SQL', 'Git']);
  });

  test('Rejects positions outside the selected group', () {
    final languages = notifier.addCategory('Sprachen');

    notifier.addSkill('Dart', categoryId: languages.id);
    notifier.addSkill('Git', categoryId: languages.id);

    expect(
      () => notifier.reorderSkills(0, 3, categoryId: languages.id),
      throwsRangeError,
    );
  });

  // ==================================================
  // SECTION: Delete Category
  // ==================================================

  test('Deleting a category keeps its skills as uncategorized', () {
    final languages = notifier.addCategory('Sprachen');
    notifier.addCategory('Daten');

    notifier.addSkill('Dart', categoryId: languages.id);
    notifier.addSkill('Git');

    notifier.deleteCategory(languages.id);

    final current = currentState();

    expect(categoryNames(), ['Daten']);

    expect(skillNames(), ['Dart', 'Git']);

    expect(current.draftSkills.first.categoryId, isNull);
  });

  test('Rejects deleting an unknown category', () {
    expect(() => notifier.deleteCategory('missing'), throwsStateError);
  });

  // ==================================================
  // SECTION: Save Categories
  // ==================================================

  test('Persists categories and assignments only after saving', () async {
    final languages = notifier.addCategory('Sprachen');

    notifier.addSkill('Dart', categoryId: languages.id);

    expect(await storagePaths.profileFile.exists(), isFalse);

    await notifier.save();

    final current = currentState();

    expect(current.hasUnsavedChanges, isFalse);
    expect(current.savedCategories.single.name, 'Sprachen');

    final repository = container.read(skillsRepositoryProvider);

    final restoredCategories = await repository.loadCategories();
    final restoredSkills = await repository.load();

    expect(restoredCategories.single.id, languages.id);
    expect(restoredSkills.single.categoryId, languages.id);
  });

  test('Discards unsaved category changes', () async {
    final languages = notifier.addCategory('Sprachen');

    notifier.addSkill('Dart', categoryId: languages.id);

    await notifier.save();

    notifier.addCategory('Daten');
    notifier.updateCategory(id: languages.id, name: 'Sprachen & Tools');

    expect(currentState().hasUnsavedChanges, isTrue);

    notifier.discardChanges();

    final current = currentState();

    expect(categoryNames(), ['Sprachen']);
    expect(current.hasUnsavedChanges, isFalse);
    expect(current.draftSkills.single.categoryId, languages.id);
  });
}
