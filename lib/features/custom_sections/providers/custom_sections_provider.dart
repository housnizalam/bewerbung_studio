import 'dart:math';

import 'package:bewerbung_studio/core/providers/storage_providers.dart';
import 'package:bewerbung_studio/features/custom_sections/models/custom_section.dart';
import 'package:bewerbung_studio/features/custom_sections/repositories/custom_sections_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/custom_sections_state.dart';

// SECTION: Custom Sections Repository Provider

final customSectionsRepositoryProvider = Provider<CustomSectionsRepository>((
  ref,
) {
  return CustomSectionsRepository(
    profileStorage: ref.watch(profileStorageProvider),
  );
});

// SECTION: Custom Sections State Provider

final customSectionsProvider =
    AsyncNotifierProvider<CustomSectionsNotifier, CustomSectionsState>(
      CustomSectionsNotifier.new,
    );

// SECTION: Custom Sections Notifier

class CustomSectionsNotifier extends AsyncNotifier<CustomSectionsState> {
  final _random = Random.secure();

  // SECTION: Load Custom Sections

  @override
  Future<CustomSectionsState> build() async {
    final repository = ref.watch(customSectionsRepositoryProvider);

    final customSections = await repository.load();

    return CustomSectionsState.initial(customSections);
  }

  // SECTION: Add Custom Section

  void addCustomSection({required String title, String text = ""}) {
    final current = _requireEditableState();
    final normalizedTitle = _validateTitle(title);

    final customSection = CustomSection(
      id: _generateId(current),
      text: text,
      title: normalizedTitle,
    );

    state = AsyncData(
      current.copyWith(
        draftCustomSections: [...current.draftCustomSections, customSection],
      ),
    );
  }

  // SECTION: Update Custom Section

  void updateCustomSection({
    required String id,
    required String title,
    required String text,
  }) {
    final current = _requireEditableState();
    final normalizedTitle = _validateTitle(title);

    final index = _findCustomSectionIndex(current, id);
    final customSections = [...current.draftCustomSections];

    customSections[index] = customSections[index].copyWith(
      text: text,
      title: normalizedTitle,
    );

    state = AsyncData(current.copyWith(draftCustomSections: customSections));
  }

  // SECTION: Delete Custom Section

  void deleteCustomSection(String id) {
    final current = _requireEditableState();
    final index = _findCustomSectionIndex(current, id);

    final customSections = [...current.draftCustomSections];

    customSections.removeAt(index);

    state = AsyncData(current.copyWith(draftCustomSections: customSections));
  }

  // SECTION: Toggle Active State

  void toggleCustomSection(String id) {
    final current = _requireEditableState();
    final index = _findCustomSectionIndex(current, id);

    final customSections = [...current.draftCustomSections];
    final customSection = customSections[index];

    customSections[index] = customSection.copyWith(
      isActive: !customSection.isActive,
    );

    state = AsyncData(current.copyWith(draftCustomSections: customSections));
  }

  // SECTION: Reorder Custom Sections

  void reorderCustomSections(int oldIndex, int newIndex) {
    final current = _requireEditableState();
    final customSections = [...current.draftCustomSections];

    if (oldIndex < 0 ||
        oldIndex >= customSections.length ||
        newIndex < 0 ||
        newIndex > customSections.length) {
      throw RangeError('Invalid customSection position.');
    }

    // Adjust index for Flutter ReorderableListView.

    if (newIndex > oldIndex) {
      newIndex--;
    }

    final customSection = customSections.removeAt(oldIndex);

    customSections.insert(newIndex, customSection);

    state = AsyncData(current.copyWith(draftCustomSections: customSections));
  }

  // SECTION: Save Custom Sections

  Future<void> save() async {
    final current = _requireEditableState();

    if (!current.hasUnsavedChanges) return;

    state = AsyncData(current.copyWith(isSaving: true));

    try {
      final repository = ref.read(customSectionsRepositoryProvider);

      await repository.save(current.draftCustomSections);

      state = AsyncData(
        CustomSectionsState.initial(current.draftCustomSections),
      );
    } catch (_) {
      // Preserve the draft when saving fails.

      state = AsyncData(current.copyWith(isSaving: false));

      rethrow;
    }
  }

  // SECTION: Discard Unsaved Changes

  void discardChanges() {
    final current = _requireEditableState();

    state = AsyncData(CustomSectionsState.initial(current.savedCustomSections));
  }

  // SECTION: Editable State Guard

  CustomSectionsState _requireEditableState() {
    final current = state.asData?.value;

    if (current == null || current.isSaving) {
      throw StateError('CustomSections are not ready for editing.');
    }

    return current;
  }

  // SECTION: Find Custom Section

  int _findCustomSectionIndex(CustomSectionsState current, String id) {
    final index = current.draftCustomSections.indexWhere(
      (customSection) => customSection.id == id,
    );

    if (index == -1) {
      throw StateError('CustomSection not found: $id');
    }

    return index;
  }

  // SECTION: Title Validation

  String _validateTitle(String title) {
    final normalizedTitle = title.trim();

    if (normalizedTitle.isEmpty) {
      throw ArgumentError('CustomSection title must not be empty.');
    }

    return normalizedTitle;
  }

  // SECTION: Unique ID Generation

  String _generateId(CustomSectionsState current) {
    String id;

    do {
      id = List.generate(
        16,
        (_) => _random.nextInt(256).toRadixString(16).padLeft(2, '0'),
      ).join();
    } while (current.draftCustomSections.any(
          (customSection) => customSection.id == id,
        ) ||
        current.savedCustomSections.any(
          (customSection) => customSection.id == id,
        ));

    return id;
  }
}
