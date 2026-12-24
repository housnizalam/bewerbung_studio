import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:bewerbung_studio/core/providers/storage_providers.dart';
import 'package:bewerbung_studio/core/storage/storage_paths.dart';

import 'package:bewerbung_studio/features/projects/models/project_entry.dart';
import 'package:bewerbung_studio/features/projects/models/project_image_format.dart';
import 'package:bewerbung_studio/features/projects/models/projects_state.dart';
import 'package:bewerbung_studio/features/projects/providers/projects_provider.dart';
import 'package:bewerbung_studio/features/projects/repositories/projects_repository.dart';

import 'dart:typed_data';

// ==================================================
// SECTION: Projects Provider Tests
// ==================================================

void main() {
  late Directory tempDirectory;
  late StoragePaths storagePaths;
  late ProviderContainer container;
  late ProjectsNotifier notifier;

  // ==================================================
  // SECTION: Test Helpers
  // ==================================================

  ProjectsState currentState() {
    return container.read(projectsProvider).asData!.value;
  }

  void addProject() {
    notifier.addProject(
      title: 'Take With You',
      description: 'Transport platform',
      technologies: 'React, Node.js, CouchDB',
      projectUrl: 'https://example.com',

      imagePath: 'media/projects/original.jpg',
      imageFormat: ProjectImageFormat.landscape,
    );
  }

  void addSecondProject() {
    notifier.addProject(
      title: 'Gym Up',
      technologies: 'Flutter, Dart',
      imageFormat: ProjectImageFormat.portrait,
    );
  }

  void updateImage(
    ProjectEntry project, {
    required String imagePath,
    required ProjectImageFormat imageFormat,
  }) {
    notifier.updateProject(
      id: project.id,
      title: project.title,
      description: project.description,
      technologies: project.technologies,
      projectUrl: project.projectUrl,
      imagePath: imagePath,
      imageFormat: imageFormat,
    );
  }

  Future<String> stageTestImage(int value) {
    return notifier.stageImage(
      bytes: Uint8List.fromList([value, value, value]),
    );
  }

  Future<bool> imageExists(String imagePath) {
    final imageService = container.read(projectImageServiceProvider);

    return imageService.resolveImage(imagePath).exists();
  }

  // ==================================================
  // SECTION: Test Environment
  // ==================================================

  setUp(() async {
    tempDirectory = await Directory.systemTemp.createTemp(
      'projects_provider_test_',
    );

    storagePaths = StoragePaths(tempDirectory);

    await storagePaths.createDirectories();

    container = ProviderContainer(
      overrides: [storagePathsProvider.overrideWithValue(storagePaths)],
    );

    await container.read(projectsProvider.future);

    notifier = container.read(projectsProvider.notifier);
  });

  tearDown(() async {
    container.dispose();

    await tempDirectory.delete(recursive: true);
  });

  // ==================================================
  // SECTION: Initial State
  // ==================================================

  test('Loads an empty initial state', () {
    expect(currentState().savedProjects, isEmpty);
    expect(currentState().draftProjects, isEmpty);
    expect(currentState().hasUnsavedChanges, isFalse);
  });

  // ==================================================
  // SECTION: Add Project
  // ==================================================

  test('Adds an active project with trimmed values', () {
    notifier.addProject(
      title: '  Team Manager  ',
      technologies: '  PHP, MySQL  ',
    );

    final project = currentState().draftProjects.single;

    expect(project.title, 'Team Manager');
    expect(project.technologies, 'PHP, MySQL');
    expect(project.isActive, isTrue);
    expect(project.hasImage, isFalse);

    expect(currentState().savedProjects, isEmpty);
    expect(currentState().hasUnsavedChanges, isTrue);
  });

  // ==================================================
  // SECTION: Unique IDs
  // ==================================================

  test('Generates unique project IDs', () {
    addProject();
    addProject();

    final projects = currentState().draftProjects;

    expect(projects[0].id, isNotEmpty);
    expect(projects[1].id, isNotEmpty);
    expect(projects[0].id, isNot(projects[1].id));
  });

  // ==================================================
  // SECTION: Update Project
  // ==================================================

  test('Updates a project while preserving its ID and active state', () {
    addProject();

    final id = currentState().draftProjects.single.id;

    notifier.toggleProject(id);

    notifier.updateProject(
      id: id,
      title: 'Updated Project',
      description: 'New Description',
      technologies: 'Flutter, Dart',
      projectUrl: 'https://example.org',
      imagePath: 'media/projects/updated.jpg',
      imageFormat: ProjectImageFormat.square,
    );

    final project = currentState().draftProjects.single;

    expect(project.id, id);
    expect(project.title, 'Updated Project');
    expect(project.description, 'New Description');
    expect(project.technologies, 'Flutter, Dart');
    expect(project.projectUrl, 'https://example.org');
    expect(project.imagePath, 'media/projects/updated.jpg');
    expect(project.imageFormat, ProjectImageFormat.square);
    expect(project.isActive, isFalse);
  });

  // ==================================================
  // SECTION: Replace Project Image
  // ==================================================

  test('Preserves the saved image reference before saving', () async {
    addProject();

    await notifier.save();

    final original = currentState().savedProjects.single;

    updateImage(
      original,
      imagePath: 'media/projects/new-image.jpg',
      imageFormat: ProjectImageFormat.portrait,
    );

    final state = currentState();

    expect(state.savedProjects.single.imagePath, 'media/projects/original.jpg');

    expect(
      state.draftProjects.single.imagePath,
      'media/projects/new-image.jpg',
    );

    expect(
      state.savedProjects.single.imageFormat,
      ProjectImageFormat.landscape,
    );

    expect(state.draftProjects.single.imageFormat, ProjectImageFormat.portrait);

    expect(state.hasUnsavedChanges, isTrue);
  });

  // ==================================================
  // SECTION: Remove Image Reference
  // ==================================================

  test('Removes an image reference from the draft only', () async {
    addProject();

    await notifier.save();

    final original = currentState().savedProjects.single;

    updateImage(original, imagePath: '', imageFormat: original.imageFormat);

    expect(currentState().draftProjects.single.hasImage, isFalse);
    expect(currentState().savedProjects.single.hasImage, isTrue);
    expect(currentState().hasUnsavedChanges, isTrue);
  });

  // ==================================================
  // SECTION: Delete Project
  // ==================================================

  test('Deletes a project from the draft', () {
    addProject();
    addSecondProject();

    final id = currentState().draftProjects.first.id;

    notifier.deleteProject(id);

    expect(currentState().draftProjects.length, 1);

    expect(currentState().draftProjects.single.title, 'Gym Up');
  });

  // ==================================================
  // SECTION: Active State
  // ==================================================

  test('Activates and deactivates a project', () {
    addProject();

    final id = currentState().draftProjects.single.id;

    notifier.toggleProject(id);

    expect(currentState().draftProjects.single.isActive, isFalse);

    notifier.toggleProject(id);

    expect(currentState().draftProjects.single.isActive, isTrue);
  });

  // ==================================================
  // SECTION: Reorder Projects
  // ==================================================

  test('Reorders projects', () {
    addProject();
    addSecondProject();

    notifier.reorder(0, 2);

    expect(
      currentState().draftProjects.map((project) => project.title).toList(),
      ['Gym Up', 'Take With You'],
    );
  });

  // ==================================================
  // SECTION: Save Projects
  // ==================================================

  test('Saves draft projects to persistent storage', () async {
    addProject();
    addSecondProject();

    final id = currentState().draftProjects.last.id;

    notifier.toggleProject(id);

    await notifier.save();

    final state = currentState();

    expect(state.savedProjects.length, 2);
    expect(state.hasUnsavedChanges, isFalse);
    expect(state.isSaving, isFalse);
    expect(state.activeSavedProjects.length, 1);

    final repository = container.read(projectsRepositoryProvider);

    final restored = await repository.load();

    expect(
      restored.map((project) => project.toJson()).toList(),
      state.savedProjects.map((project) => project.toJson()).toList(),
    );
  });

  // ==================================================
  // SECTION: Discard Image Changes
  // ==================================================

  test('Restores the saved image metadata when discarding changes', () async {
    addProject();

    await notifier.save();

    final original = currentState().savedProjects.single;

    updateImage(
      original,
      imagePath: 'media/projects/replacement.jpg',
      imageFormat: ProjectImageFormat.square,
    );

    addSecondProject();

    expect(currentState().hasUnsavedChanges, isTrue);

    await notifier.discardChanges();

    final state = currentState();

    expect(state.draftProjects.length, 1);

    expect(state.draftProjects.single.imagePath, original.imagePath);

    expect(state.draftProjects.single.imageFormat, original.imageFormat);

    expect(state.hasUnsavedChanges, isFalse);
  });

  // ==================================================
  // SECTION: Persistent State Reload
  // ==================================================

  test('Restores saved projects in a new provider container', () async {
    addProject();

    await notifier.save();

    final newContainer = ProviderContainer(
      overrides: [storagePathsProvider.overrideWithValue(storagePaths)],
    );

    try {
      final restored = await newContainer.read(projectsProvider.future);

      expect(restored.savedProjects.length, 1);
      expect(restored.hasUnsavedChanges, isFalse);

      expect(restored.savedProjects.single.title, 'Take With You');

      expect(
        restored.savedProjects.single.imagePath,
        'media/projects/original.jpg',
      );
    } finally {
      newContainer.dispose();
    }
  });

  // ==================================================
  // SECTION: Validation
  // ==================================================

  test('Rejects an empty project title', () {
    expect(() => notifier.addProject(title: '   '), throwsArgumentError);

    expect(currentState().draftProjects, isEmpty);
  });

  // ==================================================
  // SECTION: Save Failure
  // ==================================================

  test('Preserves draft projects when saving fails', () async {
    final failingRepository = _FailingProjectsRepository(
      profileStorage: container.read(profileStorageProvider),
    );

    final failingContainer = ProviderContainer(
      overrides: [
        projectsRepositoryProvider.overrideWithValue(failingRepository),
      ],
    );

    try {
      await failingContainer.read(projectsProvider.future);

      final failingNotifier = failingContainer.read(projectsProvider.notifier);

      failingNotifier.addProject(
        title: 'Test Project',
        imagePath: 'media/projects/test.jpg',
        imageFormat: ProjectImageFormat.square,
      );

      await expectLater(failingNotifier.save(), throwsStateError);

      final restored = failingContainer.read(projectsProvider).asData!.value;

      expect(restored.draftProjects.length, 1);
      expect(restored.savedProjects, isEmpty);
      expect(restored.hasUnsavedChanges, isTrue);
      expect(restored.isSaving, isFalse);

      expect(
        restored.draftProjects.single.imagePath,
        'media/projects/test.jpg',
      );

      expect(
        restored.draftProjects.single.imageFormat,
        ProjectImageFormat.square,
      );
    } finally {
      failingContainer.dispose();
    }
  });

  // ==================================================
  // SECTION: Editing Protection
  // ==================================================

  test('Prevents editing projects while saving', () async {
    addProject();

    final saveFuture = notifier.save();

    try {
      expect(currentState().isSaving, isTrue);

      expect(() => addSecondProject(), throwsStateError);
    } finally {
      await saveFuture;
    }

    expect(currentState().isSaving, isFalse);
    expect(currentState().savedProjects.length, 1);
  });

  // ==================================================
  // SECTION: Image Lifecycle Tests
  // ==================================================

  test('Keeps a staged image after successful saving', () async {
    final imagePath = await stageTestImage(1);

    notifier.addProject(title: 'Test Project', imagePath: imagePath);

    expect(await imageExists(imagePath), isTrue);
    expect(currentState().hasUnsavedChanges, isTrue);

    await notifier.save();

    expect(await imageExists(imagePath), isTrue);
    expect(currentState().hasUnsavedChanges, isFalse);
    expect(currentState().savedProjects.single.imagePath, imagePath);
  });

  test('Deletes the original image only after saving a replacement', () async {
    final originalPath = await stageTestImage(1);

    notifier.addProject(title: 'Test Project', imagePath: originalPath);

    await notifier.save();

    final project = currentState().savedProjects.single;

    final replacementPath = await stageTestImage(2);

    updateImage(
      project,
      imagePath: replacementPath,
      imageFormat: ProjectImageFormat.square,
    );

    expect(await imageExists(originalPath), isTrue);
    expect(await imageExists(replacementPath), isTrue);

    await notifier.save();

    expect(await imageExists(originalPath), isFalse);
    expect(await imageExists(replacementPath), isTrue);
  });

  test('Restores the original image when discarding changes', () async {
    final originalPath = await stageTestImage(1);

    notifier.addProject(title: 'Test Project', imagePath: originalPath);

    await notifier.save();

    final project = currentState().savedProjects.single;

    final replacementPath = await stageTestImage(2);

    updateImage(
      project,
      imagePath: replacementPath,
      imageFormat: ProjectImageFormat.portrait,
    );

    await notifier.discardChanges();

    expect(await imageExists(originalPath), isTrue);
    expect(await imageExists(replacementPath), isFalse);

    expect(currentState().draftProjects.single.imagePath, originalPath);

    expect(currentState().hasUnsavedChanges, isFalse);
  });

  test('Deletes the project image after project deletion is saved', () async {
    final imagePath = await stageTestImage(1);

    notifier.addProject(title: 'Test Project', imagePath: imagePath);

    await notifier.save();

    final id = currentState().savedProjects.single.id;

    notifier.deleteProject(id);

    expect(await imageExists(imagePath), isTrue);

    await notifier.save();

    expect(await imageExists(imagePath), isFalse);
    expect(currentState().savedProjects, isEmpty);
  });

  test('Preserves images belonging to inactive projects', () async {
    final imagePath = await stageTestImage(1);

    notifier.addProject(title: 'Test Project', imagePath: imagePath);

    await notifier.save();

    final id = currentState().savedProjects.single.id;

    notifier.toggleProject(id);

    await notifier.save();

    expect(await imageExists(imagePath), isTrue);
    expect(currentState().activeSavedProjects, isEmpty);
  });

  test('Deletes images of projects added and removed before saving', () async {
    final imagePath = await stageTestImage(1);

    notifier.addProject(title: 'Temporary Project', imagePath: imagePath);

    final id = currentState().draftProjects.single.id;

    notifier.deleteProject(id);

    expect(currentState().draftProjects, isEmpty);
    expect(currentState().savedProjects, isEmpty);

    // The staged image still requires cleanup.
    expect(currentState().hasUnsavedChanges, isTrue);

    await notifier.save();

    expect(await imageExists(imagePath), isFalse);
    expect(currentState().hasUnsavedChanges, isFalse);
  });

  test('Preserves original and replacement images when saving fails', () async {
    final originalPath = await stageTestImage(1);

    notifier.addProject(title: 'Test Project', imagePath: originalPath);

    await notifier.save();

    final failingRepository = _FailingProjectsRepository(
      profileStorage: container.read(profileStorageProvider),
    );

    final failingContainer = ProviderContainer(
      overrides: [
        storagePathsProvider.overrideWithValue(storagePaths),

        projectsRepositoryProvider.overrideWithValue(failingRepository),
      ],
    );

    try {
      await failingContainer.read(projectsProvider.future);

      final failingNotifier = failingContainer.read(projectsProvider.notifier);

      final project = failingContainer
          .read(projectsProvider)
          .asData!
          .value
          .savedProjects
          .single;

      final replacementPath = await failingNotifier.stageImage(
        bytes: Uint8List.fromList([2, 2, 2]),
      );

      failingNotifier.updateProject(
        id: project.id,
        title: project.title,
        description: project.description,
        technologies: project.technologies,
        projectUrl: project.projectUrl,
        imagePath: replacementPath,
        imageFormat: ProjectImageFormat.square,
      );

      await expectLater(failingNotifier.save(), throwsStateError);

      expect(await imageExists(originalPath), isTrue);
      expect(await imageExists(replacementPath), isTrue);

      final restored = failingContainer.read(projectsProvider).asData!.value;

      expect(restored.hasUnsavedChanges, isTrue);
      expect(restored.isSaving, isFalse);

      expect(restored.savedProjects.single.imagePath, originalPath);

      expect(restored.draftProjects.single.imagePath, replacementPath);

      await failingNotifier.discardChanges();

      expect(await imageExists(originalPath), isTrue);
      expect(await imageExists(replacementPath), isFalse);
    } finally {
      failingContainer.dispose();
    }
  });
}

// ==================================================
// SECTION: Failing Repository
// ==================================================

class _FailingProjectsRepository extends ProjectsRepository {
  const _FailingProjectsRepository({required super.profileStorage});

  @override
  Future<void> save(List<ProjectEntry> projects) async {
    throw StateError('Test save failure');
  }
}
