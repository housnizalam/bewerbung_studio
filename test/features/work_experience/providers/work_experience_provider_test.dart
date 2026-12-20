import 'dart:io';

import 'package:bewerbung_studio/features/work_experience/providers/work_experience_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:bewerbung_studio/core/providers/storage_providers.dart';
import 'package:bewerbung_studio/core/storage/storage_paths.dart';
import 'package:bewerbung_studio/shared/models/year_month.dart';

import 'package:bewerbung_studio/features/work_experience/models/work_experience_state.dart';

// ==================================================
// SECTION: Work Experience Provider Tests
// ==================================================

void main() {
  late Directory tempDirectory;
  late StoragePaths storagePaths;
  late ProviderContainer container;
  late WorkExperienceNotifier notifier;

  final start = YearMonth(year: 2023, month: 1);

  final end = YearMonth(year: 2025, month: 3);

  // ==================================================
  // SECTION: Test Helpers
  // ==================================================

  WorkExperienceState currentState() {
    return container.read(workExperienceProvider).asData!.value;
  }

  void addDeveloper() {
    notifier.addExperience(
      jobTitle: 'Softwareentwickler',
      company: 'Muster GmbH',
      location: 'Kassel',
      startDate: start,
      endDate: end,
      description: 'Entwicklung von Webanwendungen.',
    );
  }

  void addTeacher() {
    notifier.addExperience(
      jobTitle: 'Dozent',
      company: 'Bildungszentrum',
      startDate: end,
    );
  }

  // ==================================================
  // SECTION: Test Environment
  // ==================================================

  setUp(() async {
    tempDirectory = await Directory.systemTemp.createTemp(
      'work_experience_provider_test_',
    );

    storagePaths = StoragePaths(tempDirectory);

    await storagePaths.createDirectories();

    container = ProviderContainer(
      overrides: [storagePathsProvider.overrideWithValue(storagePaths)],
    );

    await container.read(workExperienceProvider.future);

    notifier = container.read(workExperienceProvider.notifier);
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

    expect(current.savedExperiences, isEmpty);
    expect(current.draftExperiences, isEmpty);
    expect(current.hasUnsavedChanges, isFalse);
  });

  // ==================================================
  // SECTION: Add Experience
  // ==================================================

  test('Adds active experiences with unique IDs', () {
    addDeveloper();
    addTeacher();

    final current = currentState();

    expect(current.totalCount, 2);
    expect(current.activeCount, 2);
    expect(current.hasUnsavedChanges, isTrue);
    expect(current.savedExperiences, isEmpty);

    expect(
      current.draftExperiences[0].id,
      isNot(current.draftExperiences[1].id),
    );
  });

  // ==================================================
  // SECTION: Update Experience
  // ==================================================

  test('Updates experience while preserving ID and activation', () {
    addDeveloper();

    final id = currentState().draftExperiences.first.id;

    notifier.toggleExperience(id);

    notifier.updateExperience(
      id: id,
      jobTitle: 'Senior Developer',
      company: 'New Company',
      location: 'Berlin',
      startDate: start,
      endDate: end,
      description: 'Updated description.',
    );

    final updated = currentState().draftExperiences.first;

    expect(updated.id, id);
    expect(updated.jobTitle, 'Senior Developer');
    expect(updated.company, 'New Company');
    expect(updated.location, 'Berlin');
    expect(updated.description, 'Updated description.');
    expect(updated.isActive, isFalse);
  });

  // ==================================================
  // SECTION: Employment Status Updates
  // ==================================================

  test('Switches between current and ended employment', () {
    addDeveloper();

    final id = currentState().draftExperiences.first.id;

    notifier.updateExperience(
      id: id,
      jobTitle: 'Softwareentwickler',
      company: 'Muster GmbH',
      location: 'Kassel',
      startDate: start,
      endDate: null,
      description: '',
    );

    expect(currentState().draftExperiences.first.isCurrent, isTrue);

    notifier.updateExperience(
      id: id,
      jobTitle: 'Softwareentwickler',
      company: 'Muster GmbH',
      location: 'Kassel',
      startDate: start,
      endDate: end,
      description: '',
    );

    final updated = currentState().draftExperiences.first;

    expect(updated.isCurrent, isFalse);
    expect(updated.endDate, end);
  });

  // ==================================================
  // SECTION: Delete Experience
  // ==================================================

  test('Deletes a selected experience from the draft', () {
    addDeveloper();
    addTeacher();

    final id = currentState().draftExperiences.first.id;

    notifier.deleteExperience(id);

    expect(currentState().totalCount, 1);

    expect(currentState().draftExperiences.first.jobTitle, 'Dozent');
  });

  // ==================================================
  // SECTION: Toggle Experience
  // ==================================================

  test('Toggles experience activation without deleting it', () {
    addDeveloper();

    final id = currentState().draftExperiences.first.id;

    notifier.toggleExperience(id);

    expect(currentState().totalCount, 1);
    expect(currentState().activeCount, 0);
    expect(currentState().inactiveCount, 1);

    notifier.toggleExperience(id);

    expect(currentState().activeCount, 1);
  });

  // ==================================================
  // SECTION: Reorder Work Experiences
  // ==================================================

  test('Reorders experiences while preserving their IDs', () {
    addDeveloper();
    addTeacher();

    final id = currentState().draftExperiences.first.id;

    notifier.reorderExperiences(0, 2);

    final current = currentState();

    expect(
      current.draftExperiences
          .map((experience) => experience.jobTitle)
          .toList(),
      ['Dozent', 'Softwareentwickler'],
    );

    expect(current.draftExperiences.last.id, id);
  });

  // ==================================================
  // SECTION: Invalid Reorder Position
  // ==================================================

  test('Rejects invalid reorder positions', () {
    addDeveloper();

    expect(() => notifier.reorderExperiences(-1, 0), throwsRangeError);

    expect(() => notifier.reorderExperiences(0, 2), throwsRangeError);

    expect(currentState().totalCount, 1);
  });

  // ==================================================
  // SECTION: Validation
  // ==================================================

  test('Rejects invalid data and trims text fields', () {
    expect(
      () => notifier.addExperience(
        jobTitle: '   ',
        company: 'Muster GmbH',
        startDate: start,
      ),
      throwsArgumentError,
    );

    expect(
      () => notifier.addExperience(
        jobTitle: 'Developer',
        company: 'Muster GmbH',
        startDate: start,
        endDate: YearMonth(year: 2022, month: 12),
      ),
      throwsArgumentError,
    );

    expect(currentState().draftExperiences, isEmpty);

    notifier.addExperience(
      jobTitle: '  Developer  ',
      company: '  Muster GmbH  ',
      location: '  Kassel  ',
      startDate: start,
    );

    final experience = currentState().draftExperiences.first;

    expect(experience.jobTitle, 'Developer');
    expect(experience.company, 'Muster GmbH');
    expect(experience.location, 'Kassel');
  });

  // ==================================================
  // SECTION: Manual Save
  // ==================================================

  test('Persists experiences only after explicit saving', () async {
    addDeveloper();

    expect(await storagePaths.profileFile.exists(), isFalse);

    await notifier.save();

    expect(await storagePaths.profileFile.exists(), isTrue);

    expect(currentState().hasUnsavedChanges, isFalse);
    expect(currentState().savedExperiences.length, 1);

    final repository = container.read(workExperienceRepositoryProvider);

    final restored = await repository.load();

    expect(restored.first.jobTitle, 'Softwareentwickler');
    expect(restored.first.startDate, start);
    expect(restored.first.endDate, end);
  });

  // ==================================================
  // SECTION: Active Saved Work Experiences
  // ==================================================

  test('Exposes only active saved experiences for PDF', () async {
    addDeveloper();
    addTeacher();

    final teacherId = currentState().draftExperiences.last.id;

    notifier.toggleExperience(teacherId);

    await notifier.save();

    expect(currentState().activeSavedExperiences.length, 1);

    notifier.toggleExperience(teacherId);

    expect(currentState().activeCount, 2);

    expect(currentState().activeSavedExperiences.length, 1);
  });

  // ==================================================
  // SECTION: Discard Changes
  // ==================================================

  test('Discards unsaved work experience changes', () async {
    addDeveloper();

    await notifier.save();

    addTeacher();

    expect(currentState().totalCount, 2);

    notifier.discardChanges();

    expect(currentState().totalCount, 1);
    expect(currentState().hasUnsavedChanges, isFalse);

    expect(
      currentState().draftExperiences.first.jobTitle,
      'Softwareentwickler',
    );
  });

  // ==================================================
  // SECTION: Save Failure
  // ==================================================

  test('Preserves unsaved changes when saving fails', () async {
    addDeveloper();

    final jsonStorage = container.read(jsonStorageProvider);

    // Simulate an unsupported storage schema.

    await jsonStorage.write(storagePaths.profileFile, {'schemaVersion': 999});

    await expectLater(notifier.save(), throwsA(isA<FormatException>()));

    expect(currentState().isSaving, isFalse);
    expect(currentState().hasUnsavedChanges, isTrue);
    expect(currentState().savedExperiences, isEmpty);

    expect(
      currentState().draftExperiences.first.jobTitle,
      'Softwareentwickler',
    );
  });
}
