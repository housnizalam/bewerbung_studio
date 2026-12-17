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
}
