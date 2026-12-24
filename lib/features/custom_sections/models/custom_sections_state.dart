import 'package:bewerbung_studio/features/custom_sections/models/custom_section.dart';

// SECTION: Custom Sections State

class CustomSectionsState {
  final List<CustomSection> savedCustomSections;
  final List<CustomSection> draftCustomSections;
  final bool isSaving;

  CustomSectionsState({
    required List<CustomSection> savedCustomSections,
    required List<CustomSection> draftCustomSections,
    this.isSaving = false,
  }) : savedCustomSections = List.unmodifiable(savedCustomSections),
       draftCustomSections = List.unmodifiable(draftCustomSections);

  // SECTION: Initial State

  factory CustomSectionsState.initial(List<CustomSection> customSections) {
    return CustomSectionsState(
      savedCustomSections: customSections,
      draftCustomSections: customSections,
    );
  }

  // SECTION: Computed Properties

  bool get hasUnsavedChanges {
    if (savedCustomSections.length != draftCustomSections.length) {
      return true;
    }

    for (var i = 0; i < savedCustomSections.length; i++) {
      final saved = savedCustomSections[i];
      final draft = draftCustomSections[i];

      if (saved.id != draft.id ||
          saved.title != draft.title ||
          saved.text != draft.text ||
          saved.isActive != draft.isActive) {
        return true;
      }
    }

    return false;
  }

  int get totalCount => draftCustomSections.length;

  int get activeCount => draftCustomSections
      .where((customSection) => customSection.isActive)
      .length;

  int get inactiveCount => totalCount - activeCount;

  List<CustomSection> get activeSavedCustomSections => List.unmodifiable(
    savedCustomSections.where((customSection) => customSection.isActive),
  );

  // SECTION: Immutable Updates

  CustomSectionsState copyWith({
    List<CustomSection>? savedCustomSections,
    List<CustomSection>? draftCustomSections,
    bool? isSaving,
  }) {
    return CustomSectionsState(
      savedCustomSections: savedCustomSections ?? this.savedCustomSections,
      draftCustomSections: draftCustomSections ?? this.draftCustomSections,
      isSaving: isSaving ?? this.isSaving,
    );
  }
}
