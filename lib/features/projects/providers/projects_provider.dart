import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers/storage_providers.dart';

import '../models/project_entry.dart';
import '../models/project_image_format.dart';
import '../models/projects_state.dart';
import '../repositories/projects_repository.dart';

import 'package:flutter/foundation.dart';

import '../services/project_image_service.dart';

// ==================================================
// SECTION: Projects Repository Provider
// ==================================================

final projectsRepositoryProvider = Provider<ProjectsRepository>((ref) {
  return ProjectsRepository(profileStorage: ref.watch(profileStorageProvider));
});

// ==================================================
// SECTION: Project Image Service Provider
// ==================================================

final projectImageServiceProvider = Provider<ProjectImageService>((ref) {
  return ProjectImageService(storagePaths: ref.watch(storagePathsProvider));
});

// ==================================================
// SECTION: Projects State Provider
// ==================================================

final projectsProvider = AsyncNotifierProvider<ProjectsNotifier, ProjectsState>(
  ProjectsNotifier.new,
);

// ==================================================
// SECTION: Projects Notifier
// ==================================================

class ProjectsNotifier extends AsyncNotifier<ProjectsState> {
  final _random = Random.secure();
  final Set<String> _stagedImagePaths = {};

  // ==================================================
  // SECTION: Load Projects
  // ==================================================

  @override
  Future<ProjectsState> build() async {
    final repository = ref.watch(projectsRepositoryProvider);

    final projects = await repository.load();

    return ProjectsState.initial(projects);
  }

  // ==================================================
  // SECTION: Stage Project Image
  // ==================================================

  Future<String> stageImage({required Uint8List bytes}) async {
    final current = _requireEditableState();

    state = AsyncData(current.copyWith(isSaving: true));

    try {
      final imageService = ref.read(projectImageServiceProvider);

      final imagePath = await imageService.saveImage(
        bytes: bytes,
        fileName: 'project.png',
      );

      _stagedImagePaths.add(imagePath);

      state = AsyncData(
        current.copyWith(isSaving: false, hasPendingImageChanges: true),
      );

      return imagePath;
    } catch (_) {
      state = AsyncData(current);

      rethrow;
    }
  }

  // ==================================================
  // SECTION: Add Project
  // ==================================================

  void addProject({
    required String title,
    String description = '',
    String technologies = '',
    String projectUrl = '',
    String imagePath = '',
    ProjectImageFormat imageFormat = ProjectImageFormat.landscape,
  }) {
    final current = _requireEditableState();

    final project = ProjectEntry(
      id: _generateId(),
      title: title.trim(),
      description: description.trim(),
      technologies: technologies.trim(),
      projectUrl: projectUrl.trim(),
      imagePath: imagePath.trim(),
      imageFormat: imageFormat,
    );

    state = AsyncData(
      current.copyWith(draftProjects: [...current.draftProjects, project]),
    );
  }

  // ==================================================
  // SECTION: Update Project
  // ==================================================

  void updateProject({
    required String id,
    required String title,
    required String description,
    required String technologies,
    required String projectUrl,
    required String imagePath,
    required ProjectImageFormat imageFormat,
  }) {
    final current = _requireEditableState();

    final projects = current.draftProjects.map((project) {
      if (project.id != id) {
        return project;
      }

      return project.copyWith(
        title: title.trim(),
        description: description.trim(),
        technologies: technologies.trim(),
        projectUrl: projectUrl.trim(),
        imagePath: imagePath.trim(),
        imageFormat: imageFormat,
      );
    }).toList();

    state = AsyncData(current.copyWith(draftProjects: projects));
  }

  // ==================================================
  // SECTION: Delete Project
  // ==================================================

  void deleteProject(String id) {
    final current = _requireEditableState();

    final projects = current.draftProjects
        .where((project) => project.id != id)
        .toList();

    state = AsyncData(current.copyWith(draftProjects: projects));
  }

  // ==================================================
  // SECTION: Toggle Active State
  // ==================================================

  void toggleProject(String id) {
    final current = _requireEditableState();

    final projects = current.draftProjects.map((project) {
      if (project.id != id) {
        return project;
      }

      return project.copyWith(isActive: !project.isActive);
    }).toList();

    state = AsyncData(current.copyWith(draftProjects: projects));
  }

  // ==================================================
  // SECTION: Reorder Projects
  // ==================================================

  void reorder(int oldIndex, int newIndex) {
    final current = _requireEditableState();

    final projects = [...current.draftProjects];

    if (newIndex > oldIndex) {
      newIndex--;
    }

    final project = projects.removeAt(oldIndex);

    projects.insert(newIndex, project);

    state = AsyncData(current.copyWith(draftProjects: projects));
  }

  // ==================================================
  // SECTION: Save Projects
  // ==================================================

  Future<void> save() async {
    final current = _requireEditableState();

    if (!current.hasUnsavedChanges) {
      return;
    }

    state = AsyncData(current.copyWith(isSaving: true));

    // SECTION: Collect Image References

    final previousImagePaths = _collectImagePaths(current.savedProjects);

    final currentImagePaths = _collectImagePaths(current.draftProjects);

    final unusedImagePaths = {
      ...previousImagePaths,
      ..._stagedImagePaths,
    }.difference(currentImagePaths);

    // SECTION: Save JSON Data

    try {
      final repository = ref.read(projectsRepositoryProvider);

      await repository.save(current.draftProjects);
    } catch (_) {
      state = AsyncData(current.copyWith(isSaving: false));

      rethrow;
    }

    // SECTION: Clean Up Unused Images

    await _deleteUnusedImages(unusedImagePaths);

    _stagedImagePaths.clear();

    // SECTION: Commit Saved State

    state = AsyncData(ProjectsState.initial(current.draftProjects));
  }

  // ==================================================
  // SECTION: Discard Unsaved Changes
  // ==================================================

  // ==================================================
  // SECTION: Discard Unsaved Changes
  // ==================================================

  Future<void> discardChanges() async {
    final current = _requireEditableState();

    state = AsyncData(current.copyWith(isSaving: true));

    final savedImagePaths = _collectImagePaths(current.savedProjects);

    final unusedImagePaths = _stagedImagePaths.difference(savedImagePaths);

    await _deleteUnusedImages(unusedImagePaths);

    _stagedImagePaths.clear();

    state = AsyncData(ProjectsState.initial(current.savedProjects));
  }

  // ==================================================
  // SECTION: Collect Image References
  // ==================================================

  Set<String> _collectImagePaths(List<ProjectEntry> projects) {
    return projects
        .where((project) => project.hasImage)
        .map((project) => project.imagePath)
        .toSet();
  }

  // ==================================================
  // SECTION: Delete Unused Images
  // ==================================================

  Future<void> _deleteUnusedImages(Set<String> imagePaths) async {
    for (final imagePath in imagePaths) {
      try {
        final imageService = ref.read(projectImageServiceProvider);

        await imageService.deleteImage(imagePath);
      } catch (error) {
        debugPrint('Project image cleanup failed: $error');
      }
    }
  }

  // ==================================================
  // SECTION: State Protection
  // ==================================================

  ProjectsState _requireEditableState() {
    final current = state.asData?.value;

    if (current == null || current.isSaving) {
      throw StateError('Projects data is not ready for editing.');
    }

    return current;
  }

  // ==================================================
  // SECTION: Unique ID Generation
  // ==================================================

  String _generateId() {
    return List.generate(
      16,
      (_) => _random.nextInt(256).toRadixString(16).padLeft(2, '0'),
    ).join();
  }
}
