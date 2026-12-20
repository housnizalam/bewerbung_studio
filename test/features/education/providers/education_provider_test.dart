import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:bewerbung_studio/core/providers/storage_providers.dart';
import 'package:bewerbung_studio/core/storage/storage_paths.dart';
import 'package:bewerbung_studio/shared/models/year_month.dart';

import 'package:bewerbung_studio/features/education/models/education_entry.dart';
import 'package:bewerbung_studio/features/education/models/education_state.dart';
import 'package:bewerbung_studio/features/education/providers/education_provider.dart';
import 'package:bewerbung_studio/features/education/repositories/education_repository.dart';

// ==================================================
// SECTION: Education Provider Tests
// ==================================================

void main() {
  late Directory tempDirectory;
  late StoragePaths storagePaths;
  late ProviderContainer container;
  late EducationNotifier notifier;

  final start = YearMonth(year: 2023, month: 1);
  final end = YearMonth(year: 2026, month: 1);

  // ==================================================
  // SECTION: Test Helpers
  // ==================================================

  EducationState currentState() {
    return container.read(educationProvider).asData!.value;
  }

  void addTraining() {
    notifier.addEntry(
      title: 'Fachinformatiker',
      institution: 'IHK Kassel-Marburg',
      location: 'Kassel',
      startDate: start,
      endDate: end,
      description: 'Ausbildung',
    );
  }

  void addCourse() {
    notifier.addEntry(
      title: 'Webentwicklung',
      institution: 'Muster Akademie',
      startDate: YearMonth(year: 2026, month: 2),
    );
  }

  // ==================================================
  // SECTION: Test Environment
  // ==================================================

  setUp(() async {
    tempDirectory = await Directory.systemTemp.createTemp(
      'education_provider_test_',
    );

    storagePaths = StoragePaths(tempDirectory);

    await storagePaths.createDirectories();

    container = ProviderContainer(
      overrides: [storagePathsProvider.overrideWithValue(storagePaths)],
    );

    await container.read(educationProvider.future);

    notifier = container.read(educationProvider.notifier);
  });

  tearDown(() async {
    container.dispose();

    await tempDirectory.delete(recursive: true);
  });

  // ==================================================
  // SECTION: Initial State
  // ==================================================

  test('Loads an empty initial state', () {
    expect(currentState().savedEntries, isEmpty);
    expect(currentState().draftEntries, isEmpty);
    expect(currentState().hasUnsavedChanges, isFalse);
  });

  // ==================================================
  // SECTION: Add Education Entry
  // ==================================================

  test('Adds an active education entry to the draft', () {
    notifier.addEntry(
      title: '  Fachinformatiker  ',
      institution: '  IHK  ',
      startDate: start,
      endDate: end,
    );

    final state = currentState();
    final entry = state.draftEntries.single;

    expect(state.draftEntries.length, 1);
    expect(state.savedEntries, isEmpty);
    expect(entry.title, 'Fachinformatiker');
    expect(entry.institution, 'IHK');
    expect(entry.isActive, isTrue);
    expect(state.hasUnsavedChanges, isTrue);
  });

  // ==================================================
  // SECTION: Unique IDs
  // ==================================================

  test('Generates unique IDs for education entries', () {
    addTraining();
    addTraining();

    final entries = currentState().draftEntries;

    expect(entries[0].id, isNotEmpty);
    expect(entries[1].id, isNotEmpty);
    expect(entries[0].id, isNot(entries[1].id));
  });

  // ==================================================
  // SECTION: Update Education Entry
  // ==================================================

  test('Updates an education entry without changing its ID', () {
    addTraining();

    final id = currentState().draftEntries.single.id;

    notifier.updateEntry(
      id: id,
      title: 'Softwareentwicklung',
      institution: 'Muster Akademie',
      location: 'Berlin',
      startDate: start,
      endDate: end,
      description: 'Weiterbildung',
    );

    final entry = currentState().draftEntries.single;

    expect(entry.id, id);
    expect(entry.title, 'Softwareentwicklung');
    expect(entry.institution, 'Muster Akademie');
    expect(entry.location, 'Berlin');
    expect(entry.description, 'Weiterbildung');
  });

  // ==================================================
  // SECTION: Ongoing Education
  // ==================================================

  test('Changes a completed entry to ongoing education', () {
    addTraining();

    final original = currentState().draftEntries.single;

    notifier.updateEntry(
      id: original.id,
      title: original.title,
      institution: original.institution,
      location: original.location,
      startDate: original.startDate,
      endDate: null,
      description: original.description,
    );

    final entry = currentState().draftEntries.single;

    expect(entry.endDate, isNull);
    expect(entry.isCurrent, isTrue);
  });

  // ==================================================
  // SECTION: Delete Education Entry
  // ==================================================

  test('Deletes an education entry from the draft', () {
    addTraining();
    addCourse();

    final id = currentState().draftEntries.first.id;

    notifier.deleteEntry(id);

    expect(currentState().draftEntries.length, 1);
    expect(currentState().draftEntries.single.title, 'Webentwicklung');
  });

  // ==================================================
  // SECTION: Active State
  // ==================================================

  test('Activates and deactivates an education entry', () {
    addTraining();

    final id = currentState().draftEntries.single.id;

    notifier.toggleEntry(id);

    expect(currentState().draftEntries.single.isActive, isFalse);

    notifier.toggleEntry(id);

    expect(currentState().draftEntries.single.isActive, isTrue);
  });

  // ==================================================
  // SECTION: Reorder Education
  // ==================================================

  test('Reorders education entries', () {
    addTraining();
    addCourse();

    notifier.reorder(0, 2);

    final titles = currentState().draftEntries
        .map((entry) => entry.title)
        .toList();

    expect(titles, ['Webentwicklung', 'Fachinformatiker']);
  });

  // ==================================================
  // SECTION: Save Education
  // ==================================================

  test('Saves draft entries to persistent storage', () async {
    addTraining();
    addCourse();

    final id = currentState().draftEntries.last.id;

    notifier.toggleEntry(id);

    await notifier.save();

    final state = currentState();

    expect(state.savedEntries.length, 2);
    expect(state.hasUnsavedChanges, isFalse);
    expect(state.isSaving, isFalse);
    expect(state.activeSavedEntries.length, 1);

    final repository = container.read(educationRepositoryProvider);

    final restored = await repository.load();

    expect(
      restored.map((entry) => entry.toJson()).toList(),
      state.savedEntries.map((entry) => entry.toJson()).toList(),
    );
  });

  // ==================================================
  // SECTION: Discard Changes
  // ==================================================

  test('Restores saved entries when discarding changes', () async {
    addTraining();

    await notifier.save();

    final id = currentState().draftEntries.single.id;

    notifier.toggleEntry(id);

    addCourse();

    expect(currentState().hasUnsavedChanges, isTrue);

    notifier.discardChanges();

    final state = currentState();

    expect(state.draftEntries.length, 1);
    expect(state.draftEntries.single.isActive, isTrue);
    expect(state.hasUnsavedChanges, isFalse);
  });

  // ==================================================
  // SECTION: Persistent State Reload
  // ==================================================

  test('Restores saved education in a new provider container', () async {
    addTraining();

    await notifier.save();

    final newContainer = ProviderContainer(
      overrides: [storagePathsProvider.overrideWithValue(storagePaths)],
    );

    try {
      final restored = await newContainer.read(educationProvider.future);

      expect(restored.savedEntries.length, 1);
      expect(restored.draftEntries.length, 1);
      expect(restored.hasUnsavedChanges, isFalse);

      expect(restored.savedEntries.single.title, 'Fachinformatiker');
    } finally {
      newContainer.dispose();
    }
  });

  // ==================================================
  // SECTION: Validation
  // ==================================================

  test('Rejects entries with an empty title', () {
    expect(
      () =>
          notifier.addEntry(title: '   ', institution: 'IHK', startDate: start),
      throwsArgumentError,
    );

    expect(currentState().draftEntries, isEmpty);
  });

  // ==================================================
  // SECTION: Save Failure
  // ==================================================

  test('Preserves draft when saving fails', () async {
    final failingRepository = _FailingEducationRepository(
      profileStorage: container.read(profileStorageProvider),
    );

    final failingContainer = ProviderContainer(
      overrides: [
        educationRepositoryProvider.overrideWithValue(failingRepository),
      ],
    );

    try {
      await failingContainer.read(educationProvider.future);

      final failingNotifier = failingContainer.read(educationProvider.notifier);

      failingNotifier.addEntry(
        title: 'Fachinformatiker',
        institution: 'IHK',
        startDate: start,
      );

      await expectLater(failingNotifier.save(), throwsStateError);

      final restored = failingContainer.read(educationProvider).asData!.value;

      expect(restored.draftEntries.length, 1);
      expect(restored.savedEntries, isEmpty);
      expect(restored.hasUnsavedChanges, isTrue);
      expect(restored.isSaving, isFalse);
    } finally {
      failingContainer.dispose();
    }
  });

  // ==================================================
  // SECTION: Editing Protection
  // ==================================================

  test('Prevents editing while saving', () async {
    addTraining();

    final saveFuture = notifier.save();

    try {
      expect(currentState().isSaving, isTrue);

      expect(() => addCourse(), throwsStateError);
    } finally {
      await saveFuture;
    }

    expect(currentState().isSaving, isFalse);
    expect(currentState().savedEntries.length, 1);
  });
}

// ==================================================
// SECTION: Failing Repository
// ==================================================

class _FailingEducationRepository extends EducationRepository {
  const _FailingEducationRepository({required super.profileStorage});

  @override
  Future<void> save(List<EducationEntry> education) async {
    throw StateError('Test save failure');
  }
}
