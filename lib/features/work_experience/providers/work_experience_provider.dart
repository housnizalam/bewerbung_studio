import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers/storage_providers.dart';
import '../../../shared/models/year_month.dart';

import '../models/work_experience.dart';
import '../models/work_experience_state.dart';
import '../repositories/work_experience_repository.dart';

// ==================================================
// SECTION: Work Experience Repository Provider
// ==================================================

final workExperienceRepositoryProvider = Provider<WorkExperienceRepository>((
  ref,
) {
  return WorkExperienceRepository(
    profileStorage: ref.watch(profileStorageProvider),
  );
});

// ==================================================
// SECTION: Work Experience State Provider
// ==================================================

final workExperienceProvider =
    AsyncNotifierProvider<WorkExperienceNotifier, WorkExperienceState>(
      WorkExperienceNotifier.new,
    );

// ==================================================
// SECTION: Work Experience Notifier
// ==================================================

class WorkExperienceNotifier extends AsyncNotifier<WorkExperienceState> {
  final _random = Random.secure();

  // ==================================================
  // SECTION: Load Work Experience
  // ==================================================

  @override
  Future<WorkExperienceState> build() async {
    final repository = ref.watch(workExperienceRepositoryProvider);

    final experiences = await repository.load();

    return WorkExperienceState.initial(experiences);
  }

  // ==================================================
  // SECTION: Add Experience
  // ==================================================

  void addExperience({
    required String jobTitle,
    required String company,
    required YearMonth startDate,

    YearMonth? endDate,

    String location = '',
    String description = '',
  }) {
    final current = _requireEditableState();

    final experience = WorkExperience(
      id: _generateId(current),

      jobTitle: jobTitle.trim(),
      company: company.trim(),
      location: location.trim(),

      startDate: startDate,
      endDate: endDate,

      description: description.trim(),
    );

    state = AsyncData(
      current.copyWith(
        draftExperiences: [...current.draftExperiences, experience],
      ),
    );
  }

  // ==================================================
  // SECTION: Update Experience
  // ==================================================

  void updateExperience({
    required String id,

    required String jobTitle,
    required String company,
    required String location,

    required YearMonth startDate,
    required YearMonth? endDate,

    required String description,
  }) {
    final current = _requireEditableState();

    final index = _findExperienceIndex(current, id);

    final experiences = [...current.draftExperiences];

    experiences[index] = experiences[index].copyWith(
      jobTitle: jobTitle.trim(),
      company: company.trim(),
      location: location.trim(),

      startDate: startDate,
      endDate: endDate,

      clearEndDate: endDate == null,

      description: description.trim(),
    );

    state = AsyncData(current.copyWith(draftExperiences: experiences));
  }

  // ==================================================
  // SECTION: Delete Experience
  // ==================================================

  void deleteExperience(String id) {
    final current = _requireEditableState();

    final index = _findExperienceIndex(current, id);

    final experiences = [...current.draftExperiences];

    experiences.removeAt(index);

    state = AsyncData(current.copyWith(draftExperiences: experiences));
  }

  // ==================================================
  // SECTION: Toggle Active State
  // ==================================================

  void toggleExperience(String id) {
    final current = _requireEditableState();

    final index = _findExperienceIndex(current, id);

    final experiences = [...current.draftExperiences];

    final experience = experiences[index];

    experiences[index] = experience.copyWith(isActive: !experience.isActive);

    state = AsyncData(current.copyWith(draftExperiences: experiences));
  }

  // ==================================================
  // SECTION: Reorder Work Experiences
  // ==================================================

  void reorderExperiences(int oldIndex, int newIndex) {
    final current = _requireEditableState();

    final experiences = [...current.draftExperiences];

    if (oldIndex < 0 ||
        oldIndex >= experiences.length ||
        newIndex < 0 ||
        newIndex > experiences.length) {
      throw RangeError('Invalid work experience position.');
    }

    // Adjust index for Flutter ReorderableListView.

    if (newIndex > oldIndex) {
      newIndex--;
    }

    final experience = experiences.removeAt(oldIndex);

    experiences.insert(newIndex, experience);

    state = AsyncData(current.copyWith(draftExperiences: experiences));
  }

  // ==================================================
  // SECTION: Save Work Experience
  // ==================================================

  Future<void> save() async {
    final current = _requireEditableState();

    if (!current.hasUnsavedChanges) return;

    state = AsyncData(current.copyWith(isSaving: true));

    try {
      final repository = ref.read(workExperienceRepositoryProvider);

      await repository.save(current.draftExperiences);

      state = AsyncData(WorkExperienceState.initial(current.draftExperiences));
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

    state = AsyncData(WorkExperienceState.initial(current.savedExperiences));
  }

  // ==================================================
  // SECTION: Editable State Guard
  // ==================================================

  WorkExperienceState _requireEditableState() {
    final current = state.asData?.value;

    if (current == null || current.isSaving) {
      throw StateError('Work experience is not ready for editing.');
    }

    return current;
  }

  // ==================================================
  // SECTION: Find Work Experience
  // ==================================================

  int _findExperienceIndex(WorkExperienceState current, String id) {
    final index = current.draftExperiences.indexWhere(
      (experience) => experience.id == id,
    );

    if (index == -1) {
      throw StateError('Work experience not found: $id');
    }

    return index;
  }

  // ==================================================
  // SECTION: Unique ID Generation
  // ==================================================

  String _generateId(WorkExperienceState current) {
    String id;

    do {
      id = List.generate(
        16,
        (_) => _random.nextInt(256).toRadixString(16).padLeft(2, '0'),
      ).join();
    } while (current.draftExperiences.any(
          (experience) => experience.id == id,
        ) ||
        current.savedExperiences.any((experience) => experience.id == id));

    return id;
  }
}
