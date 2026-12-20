import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import 'package:bewerbung_studio/core/storage/json_storage_service.dart';
import 'package:bewerbung_studio/core/storage/profile_storage_service.dart';
import 'package:bewerbung_studio/core/storage/storage_paths.dart';
import 'package:bewerbung_studio/shared/models/year_month.dart';
import 'package:bewerbung_studio/features/education/models/education_entry.dart';
import 'package:bewerbung_studio/features/education/repositories/education_repository.dart';

// ==================================================
// SECTION: Education Repository Tests
// ==================================================

void main() {
  const jsonStorage = JsonStorageService();

  late Directory tempDirectory;
  late StoragePaths storagePaths;
  late ProfileStorageService profileStorage;
  late EducationRepository repository;

  final vocationalTraining = EducationEntry(
    id: 'education-001',
    title: 'Fachinformatiker für Anwendungsentwicklung',
    institution: 'IHK Kassel-Marburg',
    location: 'Kassel',
    startDate: YearMonth(year: 2023, month: 1),
    endDate: YearMonth(year: 2026, month: 1),
    description: 'Ausbildung mit IHK-Abschluss',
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
    endDate: YearMonth(year: 2022, month: 1),
    isActive: false,
  );

  // ==================================================
  // SECTION: Test Environment
  // ==================================================

  setUp(() async {
    tempDirectory = await Directory.systemTemp.createTemp(
      'education_repository_test_',
    );

    storagePaths = StoragePaths(tempDirectory);

    await storagePaths.createDirectories();

    profileStorage = ProfileStorageService(
      storagePaths: storagePaths,
      jsonStorage: jsonStorage,
    );

    repository = EducationRepository(profileStorage: profileStorage);
  });

  tearDown(() async {
    await tempDirectory.delete(recursive: true);
  });

  // ==================================================
  // SECTION: Empty Education
  // ==================================================

  test('Returns an empty list on first launch', () async {
    final result = await repository.load();

    expect(result, isEmpty);
  });

  // ==================================================
  // SECTION: Save and Load
  // ==================================================

  test('Saves and loads education entries', () async {
    final original = [vocationalTraining, webDevelopment];

    await repository.save(original);

    final restored = await repository.load();

    expect(
      restored.map((entry) => entry.toJson()).toList(),
      original.map((entry) => entry.toJson()).toList(),
    );
  });

  // ==================================================
  // SECTION: Active State Persistence
  // ==================================================

  test('Preserves active and inactive states', () async {
    await repository.save([vocationalTraining, languageCourse]);

    final restored = await repository.load();

    expect(restored[0].isActive, isTrue);
    expect(restored[1].isActive, isFalse);
  });

  // ==================================================
  // SECTION: Order Persistence
  // ==================================================

  test('Preserves the order of education entries', () async {
    await repository.save([languageCourse, vocationalTraining, webDevelopment]);

    final restored = await repository.load();

    expect(restored.map((entry) => entry.id).toList(), [
      'education-003',
      'education-001',
      'education-002',
    ]);
  });

  // ==================================================
  // SECTION: Update Education
  // ==================================================

  test('Replaces previously saved education entries', () async {
    await repository.save([vocationalTraining, webDevelopment]);

    await repository.save([languageCourse]);

    final restored = await repository.load();

    expect(restored.length, 1);
    expect(restored.first.id, 'education-003');
  });

  // ==================================================
  // SECTION: Date Persistence
  // ==================================================

  test('Preserves completed and ongoing education periods', () async {
    await repository.save([vocationalTraining, webDevelopment]);

    final restored = await repository.load();

    expect(restored[0].isCurrent, isFalse);
    expect(restored[0].startDate, vocationalTraining.startDate);
    expect(restored[0].endDate, vocationalTraining.endDate);

    expect(restored[1].isCurrent, isTrue);
    expect(restored[1].startDate, webDevelopment.startDate);
    expect(restored[1].endDate, isNull);
  });

  // ==================================================
  // SECTION: Delete All Education
  // ==================================================

  test('Supports saving an empty list', () async {
    await repository.save([vocationalTraining, webDevelopment]);

    await repository.save([]);

    final restored = await repository.load();

    expect(restored, isEmpty);
  });

  // ==================================================
  // SECTION: Preserve Other Profile Sections
  // ==================================================

  test('Preserves other profile sections', () async {
    final sections = <String, dynamic>{
      'personalData': {'firstName': 'Max', 'lastName': 'Müller'},
      'skills': ['Flutter', 'Dart'],
      'languages': ['Deutsch', 'Englisch'],
      'workExperience': ['Softwareentwickler'],
      'projects': ['Example Project'],
    };

    for (final section in sections.entries) {
      await profileStorage.writeSection(
        section: section.key,
        value: section.value,
      );
    }

    await repository.save([vocationalTraining]);

    for (final section in sections.entries) {
      expect(
        await profileStorage.readSection(section.key),
        equals(section.value),
      );
    }
  });

  // ==================================================
  // SECTION: Invalid Education Structure
  // ==================================================

  test('Rejects an invalid education structure', () async {
    await profileStorage.writeSection(
      section: 'education',
      value: 'Invalid Data',
    );

    await expectLater(repository.load(), throwsA(isA<FormatException>()));
  });

  // ==================================================
  // SECTION: Invalid Education Entry
  // ==================================================

  test('Rejects invalid education entries', () async {
    await profileStorage.writeSection(
      section: 'education',
      value: ['Invalid Entry'],
    );

    await expectLater(repository.load(), throwsA(isA<FormatException>()));
  });

  // ==================================================
  // SECTION: Invalid Education Period
  // ==================================================

  test('Rejects an education period with invalid date order', () async {
    final invalidEntry = vocationalTraining.toJson();

    invalidEntry['startDate'] = '2025-01';
    invalidEntry['endDate'] = '2024-01';

    await profileStorage.writeSection(
      section: 'education',
      value: [invalidEntry],
    );

    await expectLater(repository.load(), throwsA(isA<FormatException>()));
  });
}
