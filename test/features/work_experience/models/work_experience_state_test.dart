import 'package:flutter_test/flutter_test.dart';

import 'package:bewerbung_studio/shared/models/year_month.dart';
import 'package:bewerbung_studio/features/work_experience/models/work_experience.dart';
import 'package:bewerbung_studio/features/work_experience/models/work_experience_state.dart';

// ==================================================
// SECTION: Work Experience State Tests
// ==================================================

void main() {
  final developerExperience = WorkExperience(
    id: 'experience-001',
    jobTitle: 'Softwareentwickler',
    company: 'Muster GmbH',
    location: 'Kassel',
    startDate: YearMonth(year: 2023, month: 1),
    endDate: YearMonth(year: 2025, month: 3),
    description: 'Entwicklung von Webanwendungen.',
  );

  final teachingExperience = WorkExperience(
    id: 'experience-002',
    jobTitle: 'Dozent',
    company: 'Bildungszentrum',
    startDate: YearMonth(year: 2025, month: 4),
    isActive: false,
  );

  // ==================================================
  // SECTION: Initial State
  // ==================================================

  test('Creates initial state without unsaved changes', () {
    final state = WorkExperienceState.initial([
      developerExperience,
      teachingExperience,
    ]);

    expect(state.hasUnsavedChanges, isFalse);
    expect(state.isSaving, isFalse);
    expect(state.totalCount, 2);
    expect(state.activeCount, 1);
    expect(state.inactiveCount, 1);
  });

  // ==================================================
  // SECTION: Detect Added and Removed Experiences
  // ==================================================

  test('Detects added and removed experiences', () {
    final state = WorkExperienceState.initial([developerExperience]);

    final added = state.copyWith(
      draftExperiences: [developerExperience, teachingExperience],
    );

    final removed = state.copyWith(draftExperiences: []);

    expect(added.hasUnsavedChanges, isTrue);
    expect(removed.hasUnsavedChanges, isTrue);
  });

  // ==================================================
  // SECTION: Detect Text Field Changes
  // ==================================================

  test('Detects changes in work experience text fields', () {
    final state = WorkExperienceState.initial([developerExperience]);

    final variants = [
      developerExperience.copyWith(jobTitle: 'Senior Developer'),
      developerExperience.copyWith(company: 'New Company'),
      developerExperience.copyWith(location: 'Berlin'),
      developerExperience.copyWith(description: 'Updated job description.'),
    ];

    for (final experience in variants) {
      final updated = state.copyWith(draftExperiences: [experience]);

      expect(updated.hasUnsavedChanges, isTrue);
    }
  });

  // ==================================================
  // SECTION: Detect Start Date Changes
  // ==================================================

  test('Detects changes in the start date', () {
    final state = WorkExperienceState.initial([developerExperience]);

    final updated = state.copyWith(
      draftExperiences: [
        developerExperience.copyWith(
          startDate: YearMonth(year: 2022, month: 12),
        ),
      ],
    );

    expect(updated.hasUnsavedChanges, isTrue);
  });

  // ==================================================
  // SECTION: Detect End Date Changes
  // ==================================================

  test('Detects changes in the end date', () {
    final state = WorkExperienceState.initial([developerExperience]);

    final updated = state.copyWith(
      draftExperiences: [
        developerExperience.copyWith(endDate: YearMonth(year: 2025, month: 6)),
      ],
    );

    expect(updated.hasUnsavedChanges, isTrue);

    expect(updated.savedExperiences.first.endDate, developerExperience.endDate);
  });

  // ==================================================
  // SECTION: Detect Employment Status Changes
  // ==================================================

  test('Detects changes between current and ended employment', () {
    final endedState = WorkExperienceState.initial([developerExperience]);

    final currentState = endedState.copyWith(
      draftExperiences: [developerExperience.copyWith(clearEndDate: true)],
    );

    expect(currentState.hasUnsavedChanges, isTrue);
    expect(currentState.draftExperiences.first.isCurrent, isTrue);

    final originalCurrentState = WorkExperienceState.initial([
      teachingExperience,
    ]);

    final ended = originalCurrentState.copyWith(
      draftExperiences: [
        teachingExperience.copyWith(endDate: YearMonth(year: 2026, month: 12)),
      ],
    );

    expect(ended.hasUnsavedChanges, isTrue);
    expect(ended.draftExperiences.first.isCurrent, isFalse);
  });

  // ==================================================
  // SECTION: Detect Active State Changes
  // ==================================================

  test('Detects activation changes', () {
    final state = WorkExperienceState.initial([developerExperience]);

    final updated = state.copyWith(
      draftExperiences: [developerExperience.copyWith(isActive: false)],
    );

    expect(updated.hasUnsavedChanges, isTrue);
    expect(updated.totalCount, 1);
    expect(updated.activeCount, 0);
    expect(updated.inactiveCount, 1);
  });

  // ==================================================
  // SECTION: Detect Order Changes
  // ==================================================

  test('Detects changes in experience order', () {
    final state = WorkExperienceState.initial([
      developerExperience,
      teachingExperience,
    ]);

    final updated = state.copyWith(
      draftExperiences: [teachingExperience, developerExperience],
    );

    expect(updated.hasUnsavedChanges, isTrue);
  });

  // ==================================================
  // SECTION: Date Value Equality
  // ==================================================

  test('Equal date values do not create unsaved changes', () {
    final state = WorkExperienceState.initial([developerExperience]);

    final restored = WorkExperience.fromJson(developerExperience.toJson());

    final updated = state.copyWith(draftExperiences: [restored]);

    expect(updated.hasUnsavedChanges, isFalse);
  });

  // ==================================================
  // SECTION: Active Saved Work Experience
  // ==================================================

  test('Exposes only active saved experiences for PDF', () {
    final state = WorkExperienceState.initial([
      developerExperience,
      teachingExperience,
    ]);

    final updated = state.copyWith(
      draftExperiences: [
        developerExperience.copyWith(isActive: false),
        teachingExperience.copyWith(isActive: true),
      ],
    );

    expect(updated.activeSavedExperiences.length, 1);

    expect(updated.activeSavedExperiences.first.id, developerExperience.id);

    expect(updated.activeSavedExperiences.first.isActive, isTrue);
  });

  // ==================================================
  // SECTION: Immutable Lists
  // ==================================================

  test('Prevents external modification of experience lists', () {
    final source = [developerExperience];

    final state = WorkExperienceState.initial(source);

    source.add(teachingExperience);

    expect(state.savedExperiences.length, 1);
    expect(state.draftExperiences.length, 1);

    expect(
      () => state.savedExperiences.add(teachingExperience),
      throwsUnsupportedError,
    );

    expect(
      () => state.draftExperiences.add(teachingExperience),
      throwsUnsupportedError,
    );
  });

  // ==================================================
  // SECTION: Saving State
  // ==================================================

  test('Updates saving state without changing experience data', () {
    final state = WorkExperienceState.initial([developerExperience]);

    final saving = state.copyWith(isSaving: true);

    expect(saving.isSaving, isTrue);
    expect(state.isSaving, isFalse);
    expect(saving.hasUnsavedChanges, isFalse);
    expect(saving.totalCount, 1);
  });
}
