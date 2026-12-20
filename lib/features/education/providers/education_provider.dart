import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers/storage_providers.dart';
import '../../../shared/models/year_month.dart';

import '../models/education_entry.dart';
import '../models/education_state.dart';
import '../repositories/education_repository.dart';

// ==================================================
// SECTION: Education Repository Provider
// ==================================================

final educationRepositoryProvider = Provider<EducationRepository>((ref) {
  return EducationRepository(profileStorage: ref.watch(profileStorageProvider));
});

// ==================================================
// SECTION: Education State Provider
// ==================================================

final educationProvider =
    AsyncNotifierProvider<EducationNotifier, EducationState>(
      EducationNotifier.new,
    );

// ==================================================
// SECTION: Education Notifier
// ==================================================

class EducationNotifier extends AsyncNotifier<EducationState> {
  final _random = Random.secure();

  // ==================================================
  // SECTION: Load Education
  // ==================================================

  @override
  Future<EducationState> build() async {
    final repository = ref.watch(educationRepositoryProvider);

    final entries = await repository.load();

    return EducationState.initial(entries);
  }

  // ==================================================
  // SECTION: Add Education Entry
  // ==================================================

  void addEntry({
    required String title,
    required String institution,
    required YearMonth startDate,
    YearMonth? endDate,
    String location = '',
    String description = '',
  }) {
    final current = _requireEditableState();

    final entry = EducationEntry(
      id: _generateId(),
      title: title.trim(),
      institution: institution.trim(),
      location: location.trim(),
      startDate: startDate,
      endDate: endDate,
      description: description.trim(),
    );

    state = AsyncData(
      current.copyWith(draftEntries: [...current.draftEntries, entry]),
    );
  }

  // ==================================================
  // SECTION: Update Education Entry
  // ==================================================

  void updateEntry({
    required String id,
    required String title,
    required String institution,
    required String location,
    required YearMonth startDate,
    required YearMonth? endDate,
    required String description,
  }) {
    final current = _requireEditableState();

    final entries = current.draftEntries.map((entry) {
      if (entry.id != id) {
        return entry;
      }

      return entry.copyWith(
        title: title.trim(),
        institution: institution.trim(),
        location: location.trim(),
        startDate: startDate,
        endDate: endDate,
        clearEndDate: endDate == null,
        description: description.trim(),
      );
    }).toList();

    state = AsyncData(current.copyWith(draftEntries: entries));
  }

  // ==================================================
  // SECTION: Delete Education Entry
  // ==================================================

  void deleteEntry(String id) {
    final current = _requireEditableState();

    final entries = current.draftEntries
        .where((entry) => entry.id != id)
        .toList();

    state = AsyncData(current.copyWith(draftEntries: entries));
  }

  // ==================================================
  // SECTION: Toggle Active State
  // ==================================================

  void toggleEntry(String id) {
    final current = _requireEditableState();

    final entries = current.draftEntries.map((entry) {
      if (entry.id != id) {
        return entry;
      }

      return entry.copyWith(isActive: !entry.isActive);
    }).toList();

    state = AsyncData(current.copyWith(draftEntries: entries));
  }

  // ==================================================
  // SECTION: Reorder Education Entries
  // ==================================================

  void reorder(int oldIndex, int newIndex) {
    final current = _requireEditableState();

    final entries = [...current.draftEntries];

    if (newIndex > oldIndex) {
      newIndex--;
    }

    final entry = entries.removeAt(oldIndex);

    entries.insert(newIndex, entry);

    state = AsyncData(current.copyWith(draftEntries: entries));
  }

  // ==================================================
  // SECTION: Save Education
  // ==================================================

  Future<void> save() async {
    final current = _requireEditableState();

    if (!current.hasUnsavedChanges) {
      return;
    }

    state = AsyncData(current.copyWith(isSaving: true));

    try {
      final repository = ref.read(educationRepositoryProvider);

      await repository.save(current.draftEntries);

      state = AsyncData(EducationState.initial(current.draftEntries));
    } catch (_) {
      state = AsyncData(current.copyWith(isSaving: false));

      rethrow;
    }
  }

  // ==================================================
  // SECTION: Discard Unsaved Changes
  // ==================================================

  void discardChanges() {
    final current = _requireEditableState();

    state = AsyncData(EducationState.initial(current.savedEntries));
  }

  // ==================================================
  // SECTION: State Protection
  // ==================================================

  EducationState _requireEditableState() {
    final current = state.asData?.value;

    if (current == null || current.isSaving) {
      throw StateError('Education data is not ready for editing.');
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
