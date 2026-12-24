import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import 'package:bewerbung_studio/core/storage/json_storage_service.dart';
import 'package:bewerbung_studio/core/storage/profile_storage_service.dart';
import 'package:bewerbung_studio/core/storage/storage_paths.dart';

import 'package:bewerbung_studio/features/projects/models/project_entry.dart';
import 'package:bewerbung_studio/features/projects/models/project_image_format.dart';
import 'package:bewerbung_studio/features/projects/repositories/projects_repository.dart';

// ==================================================
// SECTION: Projects Repository Tests
// ==================================================

void main() {
  const jsonStorage = JsonStorageService();

  late Directory tempDirectory;
  late StoragePaths storagePaths;
  late ProfileStorageService profileStorage;
  late ProjectsRepository repository;

  final takeWithYou = ProjectEntry(
    id: 'project-001',
    title: 'Take With You',
    description: 'Transport platform',
    technologies: 'React, Node.js, CouchDB',
    projectUrl: 'https://example.com',
    imagePath: 'media/projects/project-001.jpg',
    imageFormat: ProjectImageFormat.landscape,
  );

  final gymUp = ProjectEntry(
    id: 'project-002',
    title: 'Gym Up',
    description: 'Fitness application',
    technologies: 'Flutter, Dart',
    imagePath: 'media/projects/project-002.jpg',
    imageFormat: ProjectImageFormat.portrait,
  );

  final teamManager = ProjectEntry(
    id: 'project-003',
    title: 'Team Manager',
    technologies: 'PHP, JavaScript, MySQL',
    imagePath: 'media/projects/project-003.jpg',
    imageFormat: ProjectImageFormat.square,
    isActive: false,
  );

  // ==================================================
  // SECTION: Test Environment
  // ==================================================

  setUp(() async {
    tempDirectory = await Directory.systemTemp.createTemp(
      'projects_repository_test_',
    );

    storagePaths = StoragePaths(tempDirectory);

    await storagePaths.createDirectories();

    profileStorage = ProfileStorageService(
      storagePaths: storagePaths,
      jsonStorage: jsonStorage,
    );

    repository = ProjectsRepository(profileStorage: profileStorage);
  });

  tearDown(() async {
    await tempDirectory.delete(recursive: true);
  });

  // ==================================================
  // SECTION: Empty Projects
  // ==================================================

  test('Returns an empty list on first launch', () async {
    final result = await repository.load();

    expect(result, isEmpty);
  });

  // ==================================================
  // SECTION: Save and Load
  // ==================================================

  test('Saves and loads project entries', () async {
    final original = [takeWithYou, gymUp, teamManager];

    await repository.save(original);

    final restored = await repository.load();

    expect(
      restored.map((project) => project.toJson()).toList(),
      original.map((project) => project.toJson()).toList(),
    );
  });

  // ==================================================
  // SECTION: Active State Persistence
  // ==================================================

  test('Preserves active and inactive project states', () async {
    await repository.save([takeWithYou, teamManager]);

    final restored = await repository.load();

    expect(restored[0].isActive, isTrue);
    expect(restored[1].isActive, isFalse);
  });

  // ==================================================
  // SECTION: Order Persistence
  // ==================================================

  test('Preserves the user-defined project order', () async {
    await repository.save([teamManager, takeWithYou, gymUp]);

    final restored = await repository.load();

    expect(restored.map((project) => project.id).toList(), [
      'project-003',
      'project-001',
      'project-002',
    ]);
  });

  // ==================================================
  // SECTION: Image Metadata Persistence
  // ==================================================

  test('Preserves image paths and all supported image formats', () async {
    await repository.save([takeWithYou, gymUp, teamManager]);

    final restored = await repository.load();

    expect(restored[0].imagePath, takeWithYou.imagePath);
    expect(restored[1].imagePath, gymUp.imagePath);
    expect(restored[2].imagePath, teamManager.imagePath);

    expect(restored[0].imageFormat, ProjectImageFormat.landscape);

    expect(restored[1].imageFormat, ProjectImageFormat.portrait);

    expect(restored[2].imageFormat, ProjectImageFormat.square);
  });

  // ==================================================
  // SECTION: Remove Image Reference
  // ==================================================

  test('Supports removing a saved project image reference', () async {
    await repository.save([takeWithYou]);

    final updated = takeWithYou.copyWith(imagePath: '');

    await repository.save([updated]);

    final restored = await repository.load();

    expect(restored.single.hasImage, isFalse);
    expect(restored.single.imagePath, isEmpty);
    expect(restored.single.id, takeWithYou.id);
  });

  // ==================================================
  // SECTION: Update Projects
  // ==================================================

  test('Replaces previously saved projects', () async {
    await repository.save([takeWithYou, gymUp]);

    await repository.save([teamManager]);

    final restored = await repository.load();

    expect(restored.length, 1);
    expect(restored.single.id, teamManager.id);
  });

  // ==================================================
  // SECTION: Delete All Projects
  // ==================================================

  test('Supports saving an empty projects list', () async {
    await repository.save([takeWithYou, gymUp]);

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
      'education': ['Fachinformatiker'],
      'certificates': ['IHK Certificate'],
    };

    for (final section in sections.entries) {
      await profileStorage.writeSection(
        section: section.key,
        value: section.value,
      );
    }

    await repository.save([takeWithYou]);

    for (final section in sections.entries) {
      expect(
        await profileStorage.readSection(section.key),
        equals(section.value),
      );
    }
  });

  // ==================================================
  // SECTION: Invalid Projects Structure
  // ==================================================

  test('Rejects an invalid projects structure', () async {
    await profileStorage.writeSection(
      section: 'projects',
      value: 'Invalid Data',
    );

    await expectLater(repository.load(), throwsA(isA<FormatException>()));
  });

  // ==================================================
  // SECTION: Invalid Project Entry
  // ==================================================

  test('Rejects invalid project entries', () async {
    await profileStorage.writeSection(
      section: 'projects',
      value: ['Invalid Project'],
    );

    await expectLater(repository.load(), throwsA(isA<FormatException>()));
  });

  // ==================================================
  // SECTION: Invalid Stored Image Format
  // ==================================================

  test('Rejects projects with invalid stored image formats', () async {
    final invalidProject = takeWithYou.toJson();

    invalidProject['imageFormat'] = 'unsupportedFormat';

    await profileStorage.writeSection(
      section: 'projects',
      value: [invalidProject],
    );

    await expectLater(repository.load(), throwsA(isA<FormatException>()));
  });
}
