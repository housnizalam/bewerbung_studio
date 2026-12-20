import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import 'package:bewerbung_studio/core/storage/json_storage_service.dart';
import 'package:bewerbung_studio/core/storage/profile_storage_service.dart';
import 'package:bewerbung_studio/core/storage/storage_paths.dart';
import 'package:bewerbung_studio/shared/models/year_month.dart';

import 'package:bewerbung_studio/features/work_experience/models/work_experience.dart';
import 'package:bewerbung_studio/features/work_experience/repositories/work_experience_repository.dart';

// ==================================================
// SECTION: Work Experience Repository Tests
// ==================================================

void main() {
  const jsonStorage = JsonStorageService();

  late Directory tempDirectory;
  late StoragePaths storagePaths;
  late ProfileStorageService profileStorage;
  late WorkExperienceRepository repository;

  final developerExperience = WorkExperience(
    id: 'experience-001',
    jobTitle: 'Softwareentwickler',
    company: 'Muster GmbH',
    location: 'Kassel',

    startDate: YearMonth(year: 2023, month: 1),

    endDate: YearMonth(year: 2025, month: 2),

    description: 'Entwicklung von Webanwendungen.',
  );

  final teachingExperience = WorkExperience(
    id: 'experience-002',
    jobTitle: 'Dozent',
    company: 'Bildungszentrum',
    location: 'Kassel',

    startDate: YearMonth(year: 2025, month: 3),

    description: 'Vermittlung von Programmierkenntnissen.',
  );

  final webExperience = WorkExperience(
    id: 'experience-003',
    jobTitle: 'Webentwickler',
    company: 'Beispiel AG',

    startDate: YearMonth(year: 2021, month: 6),

    endDate: YearMonth(year: 2022, month: 12),

    isActive: false,
  );

  // ==================================================
  // SECTION: Test Environment
  // ==================================================

  setUp(() async {
    tempDirectory = await Directory.systemTemp.createTemp(
      'work_experience_repository_test_',
    );

    storagePaths = StoragePaths(tempDirectory);

    await storagePaths.createDirectories();

    profileStorage = ProfileStorageService(
      storagePaths: storagePaths,
      jsonStorage: jsonStorage,
    );

    repository = WorkExperienceRepository(profileStorage: profileStorage);
  });

  tearDown(() async {
    await tempDirectory.delete(recursive: true);
  });

  // ==================================================
  // SECTION: Empty Work Experience
  // ==================================================

  test('Returns an empty list on first launch', () async {
    final result = await repository.load();

    expect(result, isEmpty);
  });

  // ==================================================
  // SECTION: Save and Load
  // ==================================================

  test('Saves and loads work experiences', () async {
    final original = [developerExperience, teachingExperience];

    await repository.save(original);

    final restored = await repository.load();

    expect(
      restored.map((experience) => experience.toJson()).toList(),
      original.map((experience) => experience.toJson()).toList(),
    );
  });

  // ==================================================
  // SECTION: Active State Persistence
  // ==================================================

  test('Preserves active and inactive states', () async {
    await repository.save([developerExperience, webExperience]);

    final restored = await repository.load();

    expect(restored[0].isActive, isTrue);
    expect(restored[1].isActive, isFalse);
  });

  // ==================================================
  // SECTION: Order Persistence
  // ==================================================

  test('Preserves the order of work experiences', () async {
    await repository.save([
      teachingExperience,
      webExperience,
      developerExperience,
    ]);

    final restored = await repository.load();

    expect(restored.map((experience) => experience.id).toList(), [
      'experience-002',
      'experience-003',
      'experience-001',
    ]);
  });

  // ==================================================
  // SECTION: Update Work Experience
  // ==================================================

  test('Replaces the previously saved list', () async {
    await repository.save([developerExperience, teachingExperience]);

    await repository.save([webExperience]);

    final restored = await repository.load();

    expect(restored.length, 1);
    expect(restored.first.id, 'experience-003');
  });

  // ==================================================
  // SECTION: Employment Date Persistence
  // ==================================================

  test('Preserves current and ended employment dates', () async {
    await repository.save([developerExperience, teachingExperience]);

    final restored = await repository.load();

    // Ended employment.

    expect(restored[0].isCurrent, isFalse);

    expect(restored[0].startDate, developerExperience.startDate);

    expect(restored[0].endDate, developerExperience.endDate);

    // Current employment.

    expect(restored[1].isCurrent, isTrue);
    expect(restored[1].endDate, isNull);

    // End the current employment.

    final ended = restored[1].copyWith(
      endDate: YearMonth(year: 2026, month: 12),
    );

    await repository.save([restored[0], ended]);

    final updated = await repository.load();

    expect(updated[1].isCurrent, isFalse);
    expect(updated[1].endDate, ended.endDate);
  });

  // ==================================================
  // SECTION: Delete All Work Experience
  // ==================================================

  test('Supports saving an empty list', () async {
    await repository.save([developerExperience, teachingExperience]);

    await repository.save([]);

    final restored = await repository.load();

    expect(restored, isEmpty);
  });

  // ==================================================
  // SECTION: Preserve Other Profile Sections
  // ==================================================

  test('Preserves personal data, skills and languages', () async {
    final personalData = {'firstName': 'Max', 'lastName': 'Müller'};

    final skills = [
      {'id': 'skill-001', 'name': 'Flutter', 'isActive': true},
    ];

    final languages = [
      {
        'id': 'language-001',
        'name': 'Deutsch',
        'level': 'b2',
        'isActive': true,
      },
    ];

    await profileStorage.writeSection(
      section: 'personalData',
      value: personalData,
    );

    await profileStorage.writeSection(section: 'skills', value: skills);

    await profileStorage.writeSection(section: 'languages', value: languages);

    await repository.save([developerExperience]);

    expect(
      await profileStorage.readSection('personalData'),
      equals(personalData),
    );

    expect(await profileStorage.readSection('skills'), equals(skills));

    expect(await profileStorage.readSection('languages'), equals(languages));
  });

  // ==================================================
  // SECTION: Invalid Work Experience Structure
  // ==================================================

  test('Rejects an invalid work experience structure', () async {
    await profileStorage.writeSection(
      section: 'workExperience',
      value: 'Invalid Data',
    );

    await expectLater(repository.load(), throwsA(isA<FormatException>()));
  });

  // ==================================================
  // SECTION: Invalid Work Experience Entry
  // ==================================================

  test('Rejects invalid work experience entries', () async {
    await profileStorage.writeSection(
      section: 'workExperience',
      value: ['Invalid Entry'],
    );

    await expectLater(repository.load(), throwsA(isA<FormatException>()));
  });

  // ==================================================
  // SECTION: Invalid Employment Dates
  // ==================================================

  test('Rejects invalid stored employment periods', () async {
    final invalid = developerExperience.toJson();

    invalid['endDate'] = '2020-01';

    await profileStorage.writeSection(
      section: 'workExperience',
      value: [invalid],
    );

    await expectLater(repository.load(), throwsA(isA<FormatException>()));
  });
}
