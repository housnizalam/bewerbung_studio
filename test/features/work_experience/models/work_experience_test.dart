import 'package:flutter_test/flutter_test.dart';

import 'package:bewerbung_studio/shared/models/year_month.dart';
import 'package:bewerbung_studio/features/work_experience/models/work_experience.dart';

// ==================================================
// SECTION: Work Experience Model Tests
// ==================================================

void main() {
  final start = YearMonth(year: 2023, month: 1);

  final end = YearMonth(year: 2025, month: 3);

  final experience = WorkExperience(
    id: 'experience-001',
    jobTitle: 'Softwareentwickler',
    company: 'Muster GmbH',
    location: 'Kassel',
    startDate: start,
    endDate: end,
    description: 'Entwicklung von Webanwendungen.',
  );

  // ==================================================
  // SECTION: Default Values
  // ==================================================

  test('Creates an active current work experience', () {
    final currentExperience = WorkExperience(
      id: 'experience-002',
      jobTitle: 'Dozent',
      company: 'Bildungszentrum',
      startDate: start,
    );

    expect(currentExperience.isActive, isTrue);
    expect(currentExperience.isCurrent, isTrue);
    expect(currentExperience.endDate, isNull);
    expect(currentExperience.location, isEmpty);
    expect(currentExperience.description, isEmpty);
  });

  // ==================================================
  // SECTION: JSON Serialization
  // ==================================================

  test('Converts work experience to JSON', () {
    expect(experience.toJson(), {
      'id': 'experience-001',
      'jobTitle': 'Softwareentwickler',
      'company': 'Muster GmbH',
      'location': 'Kassel',
      'startDate': '2023-01',
      'endDate': '2025-03',
      'description': 'Entwicklung von Webanwendungen.',
      'isActive': true,
    });
  });

  // ==================================================
  // SECTION: JSON Round Trip
  // ==================================================

  test('Restores work experience from JSON', () {
    final restored = WorkExperience.fromJson(experience.toJson());

    expect(restored.toJson(), experience.toJson());
  });

  // ==================================================
  // SECTION: Current Employment
  // ==================================================

  test('Preserves current employment during JSON round trip', () {
    final currentExperience = experience.copyWith(clearEndDate: true);

    final restored = WorkExperience.fromJson(currentExperience.toJson());

    expect(restored.isCurrent, isTrue);
    expect(restored.endDate, isNull);
  });

  // ==================================================
  // SECTION: Required Field Validation
  // ==================================================

  test('Rejects empty job titles and companies', () {
    expect(() => experience.copyWith(jobTitle: '   '), throwsArgumentError);

    expect(() => experience.copyWith(company: ''), throwsArgumentError);
  });

  // ==================================================
  // SECTION: Invalid Date Range
  // ==================================================

  test('Rejects end dates before start dates', () {
    expect(
      () => experience.copyWith(endDate: YearMonth(year: 2022, month: 12)),
      throwsArgumentError,
    );
  });

  // ==================================================
  // SECTION: Same Month Employment
  // ==================================================

  test('Accepts identical start and end months', () {
    final updated = experience.copyWith(endDate: start);

    expect(updated.startDate, updated.endDate);
  });

  // ==================================================
  // SECTION: Invalid Stored Date Range
  // ==================================================

  test('Rejects invalid stored work experience periods', () {
    final json = experience.toJson();

    json['endDate'] = '2022-12';

    expect(
      () => WorkExperience.fromJson(json),
      throwsA(isA<FormatException>()),
    );
  });

  // ==================================================
  // SECTION: Immutable Updates
  // ==================================================

  test('Updates fields without modifying the original', () {
    final updated = experience.copyWith(
      jobTitle: 'Senior Softwareentwickler',
      isActive: false,
    );

    expect(updated.jobTitle, 'Senior Softwareentwickler');
    expect(updated.isActive, isFalse);

    expect(updated.id, experience.id);
    expect(updated.company, experience.company);
    expect(updated.startDate, experience.startDate);
    expect(updated.endDate, experience.endDate);

    expect(experience.jobTitle, 'Softwareentwickler');
    expect(experience.isActive, isTrue);
  });

  // ==================================================
  // SECTION: Employment Status Updates
  // ==================================================

  test('Supports switching between current and ended employment', () {
    final currentExperience = experience.copyWith(clearEndDate: true);

    expect(currentExperience.isCurrent, isTrue);
    expect(currentExperience.endDate, isNull);

    final endedExperience = currentExperience.copyWith(endDate: end);

    expect(endedExperience.isCurrent, isFalse);
    expect(endedExperience.endDate, end);

    expect(experience.endDate, end);
  });

  // ==================================================
  // SECTION: Conflicting End Date Updates
  // ==================================================

  test('Rejects conflicting end date updates', () {
    expect(
      () => experience.copyWith(clearEndDate: true, endDate: end),
      throwsArgumentError,
    );
  });
}
