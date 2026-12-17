import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import 'package:bewerbung_studio/core/storage/json_storage_service.dart';
import 'package:bewerbung_studio/core/storage/storage_paths.dart';
import 'package:bewerbung_studio/features/personal_data/models/personal_data.dart';
import 'package:bewerbung_studio/features/personal_data/repositories/personal_data_repository.dart';
import 'package:bewerbung_studio/core/storage/profile_storage_service.dart';

// ==================================================
// SECTION: Personal Data Repository Tests
// ==================================================

void main() {
  const jsonStorage = JsonStorageService();

  late Directory tempDirectory;
  late StoragePaths storagePaths;
  late PersonalDataRepository repository;

  // ==================================================
  // SECTION: Test Environment
  // ==================================================

  setUp(() async {
    tempDirectory = await Directory.systemTemp.createTemp('profile_test_');

    storagePaths = StoragePaths(tempDirectory);

    await storagePaths.createDirectories();

    repository = PersonalDataRepository(
      profileStorage: ProfileStorageService(
        storagePaths: storagePaths,
        jsonStorage: jsonStorage,
      ),
    );
  });

  tearDown(() async {
    await tempDirectory.delete(recursive: true);
  });

  // ==================================================
  // SECTION: Empty Profile Test
  // ==================================================

  test('Returns empty personal data on first launch', () async {
    final result = await repository.load();

    expect(result.firstName, isEmpty);
    expect(result.lastName, isEmpty);
  });

  // ==================================================
  // SECTION: Save and Load Test
  // ==================================================

  test('Saves and loads personal data', () async {
    const original = PersonalData(
      firstName: 'Max',
      lastName: 'Müller',
      city: 'Kassel',
      email: 'max@example.com',
    );

    await repository.save(original);

    final restored = await repository.load();

    expect(restored.toJson(), equals(original.toJson()));
  });

  // ==================================================
  // SECTION: Persistent File Test
  // ==================================================

  test('Creates the profile JSON file', () async {
    await repository.save(const PersonalData(firstName: 'Max'));

    expect(await storagePaths.profileFile.exists(), isTrue);
  });

  // ==================================================
  // SECTION: Preserve Other Sections Test
  // ==================================================

  test('Preserves other profile sections', () async {
    await jsonStorage.write(storagePaths.profileFile, {
      'schemaVersion': 1,
      'skills': ['Flutter', 'Dart'],
      'projects': ['Example Project'],
    });

    await repository.save(const PersonalData(firstName: 'Max'));

    final profile = await jsonStorage.read(storagePaths.profileFile);

    expect(profile!['skills'], ['Flutter', 'Dart']);
    expect(profile['projects'], ['Example Project']);
    expect(profile['personalData']['firstName'], 'Max');
  });

  // ==================================================
  // SECTION: Update Personal Data Test
  // ==================================================

  test('Updates existing personal data', () async {
    const original = PersonalData(firstName: 'Max', city: 'Berlin');

    await repository.save(original);

    await repository.save(original.copyWith(city: 'Hamburg'));

    final result = await repository.load();

    expect(result.firstName, 'Max');
    expect(result.city, 'Hamburg');
  });

  // ==================================================
  // SECTION: Unsupported Schema Test
  // ==================================================

  test('Rejects unsupported schema versions', () async {
    await jsonStorage.write(storagePaths.profileFile, {'schemaVersion': 99});

    await expectLater(repository.load(), throwsA(isA<FormatException>()));
  });

  // ==================================================
  // SECTION: Corrupted Personal Data Test
  // ==================================================

  test('Rejects invalid personal data structures', () async {
    await jsonStorage.write(storagePaths.profileFile, {
      'schemaVersion': 1,
      'personalData': ['Invalid Data'],
    });

    await expectLater(repository.load(), throwsA(isA<FormatException>()));
  });

  // ==================================================
  // SECTION: Shared Profile Storage Integration Test
  // ==================================================

  test('Preserves sections during concurrent repository writes', () async {
    final profileStorage = ProfileStorageService(
      storagePaths: storagePaths,
      jsonStorage: jsonStorage,
    );

    final sharedRepository = PersonalDataRepository(
      profileStorage: profileStorage,
    );

    final skills = [
      {'id': 'skill-001', 'name': 'Flutter', 'isActive': true},
    ];

    await Future.wait([
      sharedRepository.save(
        const PersonalData(firstName: 'Max', lastName: 'Müller'),
      ),

      profileStorage.writeSection(section: 'skills', value: skills),
    ]);

    final restored = await sharedRepository.load();

    expect(restored.firstName, 'Max');
    expect(restored.lastName, 'Müller');

    expect(await profileStorage.readSection('skills'), equals(skills));
  });
}
