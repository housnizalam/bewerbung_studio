import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import 'package:bewerbung_studio/core/storage/json_storage_service.dart';
import 'package:bewerbung_studio/core/storage/profile_storage_service.dart';
import 'package:bewerbung_studio/core/storage/storage_paths.dart';
import 'package:bewerbung_studio/features/skills/models/skill.dart';
import 'package:bewerbung_studio/features/skills/repositories/skills_repository.dart';

// ==================================================
// SECTION: Skills Repository Tests
// ==================================================

void main() {
  const jsonStorage = JsonStorageService();

  late Directory tempDirectory;
  late StoragePaths storagePaths;
  late ProfileStorageService profileStorage;
  late SkillsRepository repository;

  const flutterSkill = Skill(id: 'skill-001', name: 'Flutter');

  const javascriptSkill = Skill(id: 'skill-002', name: 'JavaScript');

  const wordpressSkill = Skill(
    id: 'skill-003',
    name: 'WordPress',
    isActive: false,
  );

  // ==================================================
  // SECTION: Test Environment
  // ==================================================

  setUp(() async {
    tempDirectory = await Directory.systemTemp.createTemp(
      'skills_repository_test_',
    );

    storagePaths = StoragePaths(tempDirectory);

    await storagePaths.createDirectories();

    profileStorage = ProfileStorageService(
      storagePaths: storagePaths,
      jsonStorage: jsonStorage,
    );

    repository = SkillsRepository(profileStorage: profileStorage);
  });

  tearDown(() async {
    await tempDirectory.delete(recursive: true);
  });

  // ==================================================
  // SECTION: Empty Skills
  // ==================================================

  test('Returns an empty list on first launch', () async {
    final result = await repository.load();

    expect(result, isEmpty);
  });

  // ==================================================
  // SECTION: Save and Load
  // ==================================================

  test('Saves and loads skills', () async {
    const original = [flutterSkill, javascriptSkill];

    await repository.save(original);

    final restored = await repository.load();

    expect(
      restored.map((skill) => skill.toJson()).toList(),
      original.map((skill) => skill.toJson()).toList(),
    );
  });

  // ==================================================
  // SECTION: Active State Persistence
  // ==================================================

  test('Preserves active and inactive states', () async {
    await repository.save([flutterSkill, wordpressSkill]);

    final restored = await repository.load();

    expect(restored[0].isActive, isTrue);
    expect(restored[1].isActive, isFalse);
  });

  // ==================================================
  // SECTION: Order Persistence
  // ==================================================

  test('Preserves the order of skills', () async {
    await repository.save([wordpressSkill, flutterSkill, javascriptSkill]);

    final restored = await repository.load();

    expect(restored.map((skill) => skill.id).toList(), [
      'skill-003',
      'skill-001',
      'skill-002',
    ]);
  });

  // ==================================================
  // SECTION: Update Skills
  // ==================================================

  test('Replaces the previously saved skills list', () async {
    await repository.save([flutterSkill, javascriptSkill]);

    await repository.save([wordpressSkill]);

    final restored = await repository.load();

    expect(restored.length, 1);
    expect(restored.first.id, 'skill-003');
  });

  // ==================================================
  // SECTION: Delete All Skills
  // ==================================================

  test('Supports saving an empty list', () async {
    await repository.save([flutterSkill, javascriptSkill]);

    await repository.save([]);

    final restored = await repository.load();

    expect(restored, isEmpty);
  });

  // ==================================================
  // SECTION: Preserve Other Profile Sections
  // ==================================================

  test('Preserves personal data and other sections', () async {
    await profileStorage.writeSection(
      section: 'personalData',
      value: {'firstName': 'Max', 'lastName': 'Müller'},
    );

    await profileStorage.writeSection(
      section: 'projects',
      value: ['Example Project'],
    );

    await repository.save([flutterSkill]);

    expect(
      await profileStorage.readSection('personalData'),
      equals({'firstName': 'Max', 'lastName': 'Müller'}),
    );

    expect(
      await profileStorage.readSection('projects'),
      equals(['Example Project']),
    );
  });

  // ==================================================
  // SECTION: Invalid Skills Structure
  // ==================================================

  test('Rejects an invalid skills structure', () async {
    await profileStorage.writeSection(section: 'skills', value: 'Invalid Data');

    await expectLater(repository.load(), throwsA(isA<FormatException>()));
  });

  // ==================================================
  // SECTION: Invalid Skill Entry
  // ==================================================

  test('Rejects invalid skill entries', () async {
    await profileStorage.writeSection(
      section: 'skills',
      value: ['Invalid Skill'],
    );

    await expectLater(repository.load(), throwsA(isA<FormatException>()));
  });
}
