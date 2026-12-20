import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import 'package:bewerbung_studio/core/storage/json_storage_service.dart';
import 'package:bewerbung_studio/core/storage/profile_storage_service.dart';
import 'package:bewerbung_studio/core/storage/storage_paths.dart';
import 'package:bewerbung_studio/features/languages/models/language.dart';
import 'package:bewerbung_studio/features/languages/models/language_level.dart';
import 'package:bewerbung_studio/features/languages/repositories/languages_repository.dart';

// ==================================================
// SECTION: Languages Repository Tests
// ==================================================

void main() {
  const jsonStorage = JsonStorageService();

  late Directory tempDirectory;
  late StoragePaths storagePaths;
  late ProfileStorageService profileStorage;
  late LanguagesRepository repository;

  const arabicLanguage = Language(
    id: 'language-001',
    name: 'Arabisch',
    level: LanguageLevel.native,
  );

  const germanLanguage = Language(
    id: 'language-002',
    name: 'Deutsch',
    level: LanguageLevel.b2,
  );

  const englishLanguage = Language(
    id: 'language-003',
    name: 'Englisch',
    level: LanguageLevel.b1,
    isActive: false,
  );

  // ==================================================
  // SECTION: Test Environment
  // ==================================================

  setUp(() async {
    tempDirectory = await Directory.systemTemp.createTemp(
      'languages_repository_test_',
    );

    storagePaths = StoragePaths(tempDirectory);

    await storagePaths.createDirectories();

    profileStorage = ProfileStorageService(
      storagePaths: storagePaths,
      jsonStorage: jsonStorage,
    );

    repository = LanguagesRepository(profileStorage: profileStorage);
  });

  tearDown(() async {
    await tempDirectory.delete(recursive: true);
  });

  // ==================================================
  // SECTION: Empty Languages
  // ==================================================

  test('Returns an empty list on first launch', () async {
    final result = await repository.load();

    expect(result, isEmpty);
  });

  // ==================================================
  // SECTION: Save and Load
  // ==================================================

  test('Saves and loads languages', () async {
    const original = [arabicLanguage, germanLanguage];

    await repository.save(original);

    final restored = await repository.load();

    expect(
      restored.map((language) => language.toJson()).toList(),
      original.map((language) => language.toJson()).toList(),
    );
  });

  // ==================================================
  // SECTION: Active State Persistence
  // ==================================================

  test('Preserves active and inactive states', () async {
    await repository.save([germanLanguage, englishLanguage]);

    final restored = await repository.load();

    expect(restored[0].isActive, isTrue);
    expect(restored[1].isActive, isFalse);
  });

  // ==================================================
  // SECTION: Order Persistence
  // ==================================================

  test('Preserves the order of languages', () async {
    await repository.save([englishLanguage, arabicLanguage, germanLanguage]);

    final restored = await repository.load();

    expect(restored.map((language) => language.id).toList(), [
      'language-003',
      'language-001',
      'language-002',
    ]);
  });

  // ==================================================
  // SECTION: Update Languages
  // ==================================================

  test('Replaces the previously saved languages list', () async {
    await repository.save([arabicLanguage, germanLanguage]);

    await repository.save([englishLanguage]);

    final restored = await repository.load();

    expect(restored.length, 1);
    expect(restored.first.id, 'language-003');
  });

  // ==================================================
  // SECTION: Language Level Persistence
  // ==================================================

  test('Persists updated language levels', () async {
    await repository.save([germanLanguage]);

    final updated = germanLanguage.copyWith(level: LanguageLevel.c1);

    await repository.save([updated]);

    final restored = await repository.load();

    expect(restored.first.level, LanguageLevel.c1);
  });

  // ==================================================
  // SECTION: Delete All Languages
  // ==================================================

  test('Supports saving an empty list', () async {
    await repository.save([arabicLanguage, germanLanguage]);

    await repository.save([]);

    final restored = await repository.load();

    expect(restored, isEmpty);
  });

  // ==================================================
  // SECTION: Preserve Other Profile Sections
  // ==================================================

  test('Preserves personal data and skills', () async {
    await profileStorage.writeSection(
      section: 'personalData',
      value: {'firstName': 'Max', 'lastName': 'Müller'},
    );

    await profileStorage.writeSection(
      section: 'skills',
      value: [
        {'id': 'skill-001', 'name': 'Flutter', 'isActive': true},
      ],
    );

    await repository.save([germanLanguage]);

    expect(
      await profileStorage.readSection('personalData'),
      equals({'firstName': 'Max', 'lastName': 'Müller'}),
    );

    expect(
      await profileStorage.readSection('skills'),
      equals([
        {'id': 'skill-001', 'name': 'Flutter', 'isActive': true},
      ]),
    );
  });

  // ==================================================
  // SECTION: Invalid Languages Structure
  // ==================================================

  test('Rejects an invalid languages structure', () async {
    await profileStorage.writeSection(
      section: 'languages',
      value: 'Invalid Data',
    );

    await expectLater(repository.load(), throwsA(isA<FormatException>()));
  });

  // ==================================================
  // SECTION: Invalid Language Entry
  // ==================================================

  test('Rejects invalid language entries', () async {
    await profileStorage.writeSection(
      section: 'languages',
      value: ['Invalid Language'],
    );

    await expectLater(repository.load(), throwsA(isA<FormatException>()));
  });

  // ==================================================
  // SECTION: Invalid Language Level
  // ==================================================

  test('Rejects invalid language levels', () async {
    await profileStorage.writeSection(
      section: 'languages',
      value: [
        {
          'id': 'language-001',
          'name': 'Deutsch',
          'level': 'invalid',
          'isActive': true,
        },
      ],
    );

    await expectLater(repository.load(), throwsA(isA<FormatException>()));
  });
}
