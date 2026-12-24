import 'project_entry.dart';

// ==================================================
// SECTION: Projects State
// ==================================================

class ProjectsState {
  final List<ProjectEntry> savedProjects;
  final List<ProjectEntry> draftProjects;

  final bool isSaving;
  final bool hasPendingImageChanges;

  ProjectsState({
    required List<ProjectEntry> savedProjects,
    required List<ProjectEntry> draftProjects,
    this.isSaving = false,
    this.hasPendingImageChanges = false,
  }) : savedProjects = List.unmodifiable(savedProjects),
       draftProjects = List.unmodifiable(draftProjects);

  // ==================================================
  // SECTION: Initial State
  // ==================================================

  factory ProjectsState.initial(List<ProjectEntry> projects) {
    return ProjectsState(savedProjects: projects, draftProjects: projects);
  }

  // ==================================================
  // SECTION: Statistics
  // ==================================================

  int get totalCount => draftProjects.length;

  int get activeCount =>
      draftProjects.where((project) => project.isActive).length;

  int get inactiveCount => totalCount - activeCount;

  // ==================================================
  // SECTION: Active Saved Projects
  // ==================================================

  List<ProjectEntry> get activeSavedProjects {
    return List.unmodifiable(
      savedProjects.where((project) => project.isActive),
    );
  }

  // ==================================================
  // SECTION: Unsaved Changes
  // ==================================================

  bool get hasUnsavedChanges {
    if (hasPendingImageChanges) {
      return true;
    }

    if (savedProjects.length != draftProjects.length) {
      return true;
    }

    for (var index = 0; index < savedProjects.length; index++) {
      if (!_projectsEqual(savedProjects[index], draftProjects[index])) {
        return true;
      }
    }

    return false;
  }

  // ==================================================
  // SECTION: Project Comparison
  // ==================================================

  bool _projectsEqual(ProjectEntry first, ProjectEntry second) {
    return first.id == second.id &&
        first.title == second.title &&
        first.description == second.description &&
        first.technologies == second.technologies &&
        first.projectUrl == second.projectUrl &&
        first.imagePath == second.imagePath &&
        first.imageFormat == second.imageFormat &&
        first.isActive == second.isActive;
  }

  // ==================================================
  // SECTION: Immutable State Update
  // ==================================================

  ProjectsState copyWith({
    List<ProjectEntry>? savedProjects,
    List<ProjectEntry>? draftProjects,
    bool? isSaving,
    bool? hasPendingImageChanges,
  }) {
    return ProjectsState(
      savedProjects: savedProjects ?? this.savedProjects,

      draftProjects: draftProjects ?? this.draftProjects,

      isSaving: isSaving ?? this.isSaving,

      hasPendingImageChanges:
          hasPendingImageChanges ?? this.hasPendingImageChanges,
    );
  }
}
