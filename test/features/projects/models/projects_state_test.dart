import 'package:flutter_test/flutter_test.dart';

import 'package:bewerbung_studio/features/projects/models/project_entry.dart';
import 'package:bewerbung_studio/features/projects/models/project_image_format.dart';
import 'package:bewerbung_studio/features/projects/models/projects_state.dart';

// ==================================================
// SECTION: Projects State Tests
// ==================================================

void main() {
  final takeWithYou = ProjectEntry(
    id: 'project-001',
    title: 'Take With You',
    description: 'Transport platform',
    technologies: 'React, Node.js, CouchDB',
    projectUrl: 'https://example.com',
    imagePath: 'media/projects/project-001.jpg',
    imageFormat: ProjectImageFormat.landscape,
  );

  final gymUp = ProjectEntry(
    id: 'project-002',
    title: 'Gym Up',
    technologies: 'Flutter, Dart',
    imageFormat: ProjectImageFormat.portrait,
  );

  final teamManager = ProjectEntry(
    id: 'project-003',
    title: 'Team Manager',
    technologies: 'PHP, JavaScript, MySQL',
    isActive: false,
  );

  // ==================================================
  // SECTION: Initial State
  // ==================================================

  test('Creates an initial state without unsaved changes', () {
    final state = ProjectsState.initial([takeWithYou, gymUp]);

    expect(state.savedProjects.length, 2);
    expect(state.draftProjects.length, 2);
    expect(state.hasUnsavedChanges, isFalse);
    expect(state.isSaving, isFalse);
  });

  // ==================================================
  // SECTION: Empty State
  // ==================================================

  test('Supports an empty projects state', () {
    final state = ProjectsState.initial([]);

    expect(state.savedProjects, isEmpty);
    expect(state.draftProjects, isEmpty);
    expect(state.activeSavedProjects, isEmpty);

    expect(state.totalCount, 0);
    expect(state.activeCount, 0);
    expect(state.inactiveCount, 0);

    expect(state.hasUnsavedChanges, isFalse);
  });

  // ==================================================
  // SECTION: Defensive List Copy
  // ==================================================

  test('Protects state from external list modifications', () {
    final projects = [takeWithYou];

    final state = ProjectsState.initial(projects);

    projects.add(gymUp);

    expect(state.savedProjects.length, 1);
    expect(state.draftProjects.length, 1);
  });

  // ==================================================
  // SECTION: Immutable Collections
  // ==================================================

  test('Prevents direct modification of project lists', () {
    final state = ProjectsState.initial([takeWithYou]);

    expect(() => state.savedProjects.add(gymUp), throwsUnsupportedError);

    expect(() => state.draftProjects.clear(), throwsUnsupportedError);

    expect(() => state.activeSavedProjects.clear(), throwsUnsupportedError);
  });

  // ==================================================
  // SECTION: Project Statistics
  // ==================================================

  test('Calculates statistics from draft projects', () {
    final state = ProjectsState.initial([takeWithYou, gymUp, teamManager]);

    expect(state.totalCount, 3);
    expect(state.activeCount, 2);
    expect(state.inactiveCount, 1);

    final updated = state.copyWith(
      draftProjects: [
        takeWithYou.copyWith(isActive: false),
        gymUp,
        teamManager,
      ],
    );

    expect(updated.totalCount, 3);
    expect(updated.activeCount, 1);
    expect(updated.inactiveCount, 2);
  });

  // ==================================================
  // SECTION: Active Saved Projects
  // ==================================================

  test('Returns active saved projects in their saved order', () {
    final state = ProjectsState(
      savedProjects: [gymUp, takeWithYou, teamManager],

      draftProjects: [
        gymUp,
        takeWithYou.copyWith(isActive: false),
        teamManager.copyWith(isActive: true),
      ],
    );

    expect(state.activeSavedProjects.map((project) => project.id).toList(), [
      gymUp.id,
      takeWithYou.id,
    ]);
  });

  // ==================================================
  // SECTION: Added Project Detection
  // ==================================================

  test('Detects newly added projects', () {
    final state = ProjectsState.initial([takeWithYou]);

    final updated = state.copyWith(draftProjects: [takeWithYou, gymUp]);

    expect(updated.hasUnsavedChanges, isTrue);
    expect(updated.savedProjects.length, 1);
    expect(updated.draftProjects.length, 2);

    expect(state.hasUnsavedChanges, isFalse);
  });

  // ==================================================
  // SECTION: Deleted Project Detection
  // ==================================================

  test('Detects deleted projects', () {
    final state = ProjectsState.initial([takeWithYou, gymUp]);

    final updated = state.copyWith(draftProjects: [takeWithYou]);

    expect(updated.hasUnsavedChanges, isTrue);
    expect(updated.savedProjects.length, 2);
    expect(updated.draftProjects.length, 1);
  });

  // ==================================================
  // SECTION: Project Field Comparison
  // ==================================================

  test('Detects changes to all project fields', () {
    final state = ProjectsState.initial([takeWithYou]);

    final modifiedProjects = [
      takeWithYou.copyWith(id: 'project-004'),

      takeWithYou.copyWith(title: 'New Title'),

      takeWithYou.copyWith(description: 'New Description'),

      takeWithYou.copyWith(technologies: 'Flutter, Dart'),

      takeWithYou.copyWith(projectUrl: 'https://example.org'),

      takeWithYou.copyWith(imagePath: 'media/projects/new-image.jpg'),

      takeWithYou.copyWith(imagePath: ''),

      takeWithYou.copyWith(imageFormat: ProjectImageFormat.square),

      takeWithYou.copyWith(isActive: false),
    ];

    for (final project in modifiedProjects) {
      final updated = state.copyWith(draftProjects: [project]);

      expect(updated.hasUnsavedChanges, isTrue);
    }
  });

  // ==================================================
  // SECTION: Order Change Detection
  // ==================================================

  test('Detects changes to the project order', () {
    final state = ProjectsState.initial([takeWithYou, gymUp]);

    final updated = state.copyWith(draftProjects: [gymUp, takeWithYou]);

    expect(updated.hasUnsavedChanges, isTrue);
  });

  // ==================================================
  // SECTION: Equivalent Project Comparison
  // ==================================================

  test('Recognizes different instances with identical values', () {
    final state = ProjectsState.initial([takeWithYou]);

    final restored = ProjectEntry.fromJson(takeWithYou.toJson());

    final updated = state.copyWith(draftProjects: [restored]);

    expect(identical(takeWithYou, restored), isFalse);

    expect(updated.hasUnsavedChanges, isFalse);
  });

  // ==================================================
  // SECTION: Save State Update
  // ==================================================

  test('Supports saving project changes immutably', () {
    final state = ProjectsState(
      savedProjects: [takeWithYou],

      draftProjects: [takeWithYou, gymUp],
    );

    final saving = state.copyWith(isSaving: true);

    expect(saving.isSaving, isTrue);
    expect(saving.hasUnsavedChanges, isTrue);
    expect(state.isSaving, isFalse);

    final saved = saving.copyWith(
      savedProjects: saving.draftProjects,
      isSaving: false,
    );

    expect(saved.isSaving, isFalse);
    expect(saved.hasUnsavedChanges, isFalse);

    expect(saved.savedProjects.length, 2);
    expect(saved.draftProjects.length, 2);
  });
}
