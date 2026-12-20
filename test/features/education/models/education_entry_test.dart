import 'package:flutter_test/flutter_test.dart';

import 'package:bewerbung_studio/shared/models/year_month.dart';
import 'package:bewerbung_studio/features/education/models/education_entry.dart';

// ==================================================
// SECTION: Education Entry Model Tests
// ==================================================

void main() {
  final start = YearMonth(year: 2022, month: 8);

  final end = YearMonth(year: 2026, month: 1);

  final education = EducationEntry(
    id: 'education-001',
    title: 'Fachinformatiker',
    institution: 'Berufsbildungszentrum',
    location: 'Kassel',
    startDate: start,
    endDate: end,
    description: 'Ausbildung mit IHK-Abschluss.',
  );

  // ==================================================
  // SECTION: Default Values
  // ==================================================

  test('Creates an active current education entry', () {
    final entry = EducationEntry(
      id: 'education-002',
      title: 'Studium',
      institution: 'Universität',
      startDate: start,
    );

    expect(entry.isActive, isTrue);
    expect(entry.isCurrent, isTrue);
    expect(entry.endDate, isNull);
    expect(entry.location, isEmpty);
    expect(entry.description, isEmpty);
  });

  // ==================================================
  // SECTION: JSON Serialization
  // ==================================================

  test('Converts education entry to JSON', () {
    expect(education.toJson(), {
      'id': 'education-001',
      'title': 'Fachinformatiker',
      'institution': 'Berufsbildungszentrum',
      'location': 'Kassel',
      'startDate': '2022-08',
      'endDate': '2026-01',
      'description': 'Ausbildung mit IHK-Abschluss.',
      'isActive': true,
    });
  });

  // ==================================================
  // SECTION: JSON Round Trip
  // ==================================================

  test('Restores education entry from JSON', () {
    final restored = EducationEntry.fromJson(education.toJson());

    expect(restored.toJson(), education.toJson());
  });

  // ==================================================
  // SECTION: Current Education
  // ==================================================

  test('Preserves current education during JSON round trip', () {
    final current = education.copyWith(clearEndDate: true);

    final restored = EducationEntry.fromJson(current.toJson());

    expect(restored.isCurrent, isTrue);
    expect(restored.endDate, isNull);
  });

  // ==================================================
  // SECTION: Required Field Validation
  // ==================================================

  test('Rejects empty titles and institutions', () {
    expect(() => education.copyWith(title: '   '), throwsArgumentError);

    expect(() => education.copyWith(institution: ''), throwsArgumentError);
  });

  // ==================================================
  // SECTION: Invalid Date Range
  // ==================================================

  test('Rejects end dates before start dates', () {
    expect(
      () => education.copyWith(endDate: YearMonth(year: 2021, month: 12)),
      throwsArgumentError,
    );
  });

  // ==================================================
  // SECTION: Same Month Education
  // ==================================================

  test('Accepts identical start and end months', () {
    final updated = education.copyWith(endDate: start);

    expect(updated.startDate, updated.endDate);
  });

  // ==================================================
  // SECTION: Invalid Stored Date Range
  // ==================================================

  test('Rejects invalid stored education periods', () {
    final json = education.toJson();

    json['endDate'] = '2021-12';

    expect(
      () => EducationEntry.fromJson(json),
      throwsA(isA<FormatException>()),
    );
  });

  // ==================================================
  // SECTION: Immutable Updates
  // ==================================================

  test('Updates education without modifying the original', () {
    final updated = education.copyWith(
      title: 'Anwendungsentwicklung',
      isActive: false,
    );

    expect(updated.title, 'Anwendungsentwicklung');
    expect(updated.isActive, isFalse);

    expect(updated.id, education.id);
    expect(updated.institution, education.institution);
    expect(updated.startDate, education.startDate);
    expect(updated.endDate, education.endDate);

    expect(education.title, 'Fachinformatiker');
    expect(education.isActive, isTrue);
  });

  // ==================================================
  // SECTION: Education Status Updates
  // ==================================================

  test('Switches between current and completed education', () {
    final current = education.copyWith(clearEndDate: true);

    expect(current.isCurrent, isTrue);
    expect(current.endDate, isNull);

    final completed = current.copyWith(endDate: end);

    expect(completed.isCurrent, isFalse);
    expect(completed.endDate, end);

    expect(education.endDate, end);
  });

  // ==================================================
  // SECTION: Conflicting End Date Updates
  // ==================================================

  test('Rejects conflicting end date updates', () {
    expect(
      () => education.copyWith(clearEndDate: true, endDate: end),
      throwsArgumentError,
    );
  });
}
