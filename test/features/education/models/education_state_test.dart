import 'package:flutter_test/flutter_test.dart';

import 'package:bewerbung_studio/shared/models/year_month.dart';
import 'package:bewerbung_studio/features/education/models/education_entry.dart';
import 'package:bewerbung_studio/features/education/models/education_state.dart';

// ==================================================
// SECTION: Education State Tests
// ==================================================

void main() {
  final vocationalTraining = EducationEntry(
    id: 'education-001',
    title: 'Fachinformatiker',
    institution: 'IHK Kassel-Marburg',
    location: 'Kassel',
    startDate: YearMonth(year: 2023, month: 1),
    endDate: YearMonth(year: 2026, month: 1),
    description: 'Ausbildung',
  );

  final webDevelopment = EducationEntry(
    id: 'education-002',
    title: 'Webentwicklung',
    institution: 'Muster Akademie',
    startDate: YearMonth(year: 2026, month: 2),
  );

  final languageCourse = EducationEntry(
    id: 'education-003',
    title: 'Deutschkurs B2',
    institution: 'Sprachschule',
    startDate: YearMonth(year: 2021, month: 3),
    isActive: false,
  );

  // ==================================================
  // SECTION: Initial State
  // ==================================================

  test('Creates an initial state without unsaved changes', () {
    final state = EducationState.initial([vocationalTraining, webDevelopment]);

    expect(state.savedEntries.length, 2);
    expect(state.draftEntries.length, 2);
    expect(state.hasUnsavedChanges, isFalse);
    expect(state.isSaving, isFalse);
  });

  // ==================================================
  // SECTION: Empty State
  // ==================================================

  test('Supports an empty education state', () {
    final state = EducationState.initial([]);

    expect(state.savedEntries, isEmpty);
    expect(state.draftEntries, isEmpty);
    expect(state.activeSavedEntries, isEmpty);
    expect(state.totalCount, 0);
    expect(state.activeCount, 0);
    expect(state.inactiveCount, 0);
    expect(state.hasUnsavedChanges, isFalse);
  });

  // ==================================================
  // SECTION: Defensive List Copy
  // ==================================================

  test('Protects state from external list modifications', () {
    final entries = [vocationalTraining];

    final state = EducationState.initial(entries);

    entries.add(webDevelopment);

    expect(state.savedEntries.length, 1);
    expect(state.draftEntries.length, 1);
  });

  // ==================================================
  // SECTION: Immutable Collections
  // ==================================================

  test('Prevents direct modification of state lists', () {
    final state = EducationState.initial([vocationalTraining]);

    expect(
      () => state.savedEntries.add(webDevelopment),
      throwsUnsupportedError,
    );

    expect(() => state.draftEntries.clear(), throwsUnsupportedError);

    expect(() => state.activeSavedEntries.clear(), throwsUnsupportedError);
  });

  // ==================================================
  // SECTION: Statistics
  // ==================================================

  test('Calculates statistics from draft entries', () {
    final state = EducationState.initial([
      vocationalTraining,
      webDevelopment,
      languageCourse,
    ]);

    expect(state.totalCount, 3);
    expect(state.activeCount, 2);
    expect(state.inactiveCount, 1);

    final updated = state.copyWith(
      draftEntries: [
        vocationalTraining.copyWith(isActive: false),
        webDevelopment,
        languageCourse,
      ],
    );

    expect(updated.totalCount, 3);
    expect(updated.activeCount, 1);
    expect(updated.inactiveCount, 2);
  });

  // ==================================================
  // SECTION: Active Saved Entries
  // ==================================================

  test('Returns only active saved education entries', () {
    final state = EducationState(
      savedEntries: [webDevelopment, vocationalTraining, languageCourse],
      draftEntries: [
        webDevelopment,
        vocationalTraining.copyWith(isActive: false),
        languageCourse.copyWith(isActive: true),
      ],
    );

    expect(state.activeSavedEntries.map((entry) => entry.id).toList(), [
      'education-002',
      'education-001',
    ]);
  });

  // ==================================================
  // SECTION: Added Entry Detection
  // ==================================================

  test('Detects newly added education entries', () {
    final state = EducationState.initial([vocationalTraining]);

    final updated = state.copyWith(
      draftEntries: [vocationalTraining, webDevelopment],
    );

    expect(updated.hasUnsavedChanges, isTrue);
    expect(updated.savedEntries.length, 1);
    expect(updated.draftEntries.length, 2);
    expect(state.hasUnsavedChanges, isFalse);
  });

  // ==================================================
  // SECTION: Deleted Entry Detection
  // ==================================================

  test('Detects deleted education entries', () {
    final state = EducationState.initial([vocationalTraining, webDevelopment]);

    final updated = state.copyWith(draftEntries: [vocationalTraining]);

    expect(updated.hasUnsavedChanges, isTrue);
    expect(updated.savedEntries.length, 2);
    expect(updated.draftEntries.length, 1);
  });

  // ==================================================
  // SECTION: Field Change Detection
  // ==================================================

  test('Detects changes to all education fields', () {
    final state = EducationState.initial([vocationalTraining]);

    final modifiedEntries = [
      vocationalTraining.copyWith(id: 'education-004'),
      vocationalTraining.copyWith(title: 'New Title'),
      vocationalTraining.copyWith(institution: 'New Institution'),
      vocationalTraining.copyWith(location: 'Berlin'),
      vocationalTraining.copyWith(startDate: YearMonth(year: 2024, month: 1)),
      vocationalTraining.copyWith(endDate: YearMonth(year: 2025, month: 12)),
      vocationalTraining.copyWith(clearEndDate: true),
      vocationalTraining.copyWith(description: 'New Description'),
      vocationalTraining.copyWith(isActive: false),
    ];

    for (final entry in modifiedEntries) {
      final updated = state.copyWith(draftEntries: [entry]);

      expect(updated.hasUnsavedChanges, isTrue);
    }
  });

  // ==================================================
  // SECTION: Order Change Detection
  // ==================================================

  test('Detects changes to the order of education entries', () {
    final state = EducationState.initial([vocationalTraining, webDevelopment]);

    final updated = state.copyWith(
      draftEntries: [webDevelopment, vocationalTraining],
    );

    expect(updated.hasUnsavedChanges, isTrue);
  });

  // ==================================================
  // SECTION: Equivalent Entry Comparison
  // ==================================================

  test('Recognizes different instances with identical values', () {
    final state = EducationState.initial([vocationalTraining]);

    final restored = EducationEntry.fromJson(vocationalTraining.toJson());

    final updated = state.copyWith(draftEntries: [restored]);

    expect(identical(vocationalTraining, restored), isFalse);

    expect(updated.hasUnsavedChanges, isFalse);
  });

  // ==================================================
  // SECTION: Save State Update
  // ==================================================

  test('Supports saving education changes immutably', () {
    final state = EducationState(
      savedEntries: [vocationalTraining],
      draftEntries: [vocationalTraining, webDevelopment],
    );

    final saving = state.copyWith(isSaving: true);

    expect(saving.isSaving, isTrue);
    expect(saving.hasUnsavedChanges, isTrue);
    expect(state.isSaving, isFalse);

    final saved = saving.copyWith(
      savedEntries: saving.draftEntries,
      isSaving: false,
    );

    expect(saved.isSaving, isFalse);
    expect(saved.hasUnsavedChanges, isFalse);
    expect(saved.savedEntries.length, 2);
    expect(saved.draftEntries.length, 2);
  });
}
