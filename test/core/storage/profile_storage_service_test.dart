import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import 'package:bewerbung_studio/core/storage/json_storage_service.dart';
import 'package:bewerbung_studio/core/storage/profile_storage_service.dart';
import 'package:bewerbung_studio/core/storage/storage_paths.dart';

// ==================================================
// SECTION: Profile Storage Service Tests
// ==================================================

void main() {
  late Directory tempDirectory;
  late StoragePaths storagePaths;
  late ProfileStorageService service;

  const jsonStorage = JsonStorageService();

  // SECTION: Test Environment

  setUp(() async {
    tempDirectory = await Directory.systemTemp.createTemp(
      'profile_storage_test_',
    );

    storagePaths = StoragePaths(tempDirectory);

    await storagePaths.createDirectories();

    service = ProfileStorageService(
      storagePaths: storagePaths,
      jsonStorage: jsonStorage,
    );
  });

  tearDown(() async {
    await tempDirectory.delete(recursive: true);
  });

  // ==================================================
  // SECTION: Empty Profile
  // ==================================================

  test('Returns null for a missing section', () async {
    final result = await service.readSection('skills');

    expect(result, isNull);
  });

  // ==================================================
  // SECTION: Save and Load
  // ==================================================

  test('Writes and reads a profile section', () async {
    final skills = [
      {'id': 'skill-001', 'name': 'Flutter', 'isActive': true},
    ];

    await service.writeSection(section: 'skills', value: skills);

    final result = await service.readSection('skills');

    expect(result, equals(skills));
  });

  // ==================================================
  // SECTION: Preserve Other Sections
  // ==================================================

  test('Preserves other profile sections', () async {
    await service.writeSection(
      section: 'personalData',
      value: {'firstName': 'Max'},
    );

    await service.writeSection(section: 'skills', value: ['Flutter', 'Dart']);

    expect(
      await service.readSection('personalData'),
      equals({'firstName': 'Max'}),
    );

    expect(await service.readSection('skills'), equals(['Flutter', 'Dart']));
  });

  // ==================================================
  // SECTION: Concurrent Writes
  // ==================================================

  test('Serializes concurrent writes', () async {
    await Future.wait([
      service.writeSection(
        section: 'personalData',
        value: {'firstName': 'Max'},
      ),
      service.writeSection(section: 'skills', value: ['Flutter']),
      service.writeSection(section: 'languages', value: ['Deutsch']),
    ]);

    expect(
      await service.readSection('personalData'),
      equals({'firstName': 'Max'}),
    );

    expect(await service.readSection('skills'), equals(['Flutter']));

    expect(await service.readSection('languages'), equals(['Deutsch']));
  });

  // ==================================================
  // SECTION: Update Existing Section
  // ==================================================

  test('Updates an existing section', () async {
    await service.writeSection(section: 'skills', value: ['Flutter']);

    await service.writeSection(section: 'skills', value: ['Flutter', 'Dart']);

    expect(await service.readSection('skills'), equals(['Flutter', 'Dart']));
  });

  // ==================================================
  // SECTION: Schema Validation
  // ==================================================

  test('Rejects unsupported schema versions', () async {
    await jsonStorage.write(storagePaths.profileFile, {'schemaVersion': 999});

    await expectLater(
      service.readSection('skills'),
      throwsA(isA<FormatException>()),
    );
  });

  // ==================================================
  // SECTION: Reserved Section Protection
  // ==================================================

  test('Prevents overwriting the schema version', () {
    expect(
      () => service.writeSection(section: 'schemaVersion', value: 999),
      throwsArgumentError,
    );
  });

  // ==================================================
  // SECTION: Queue Recovery
  // ==================================================

  test('Queue remains usable after a failed write', () async {
    await jsonStorage.write(storagePaths.profileFile, {'schemaVersion': 999});

    await expectLater(
      service.writeSection(section: 'skills', value: ['Flutter']),
      throwsA(isA<FormatException>()),
    );

    await jsonStorage.write(storagePaths.profileFile, {'schemaVersion': 1});

    await service.writeSection(section: 'skills', value: ['Dart']);

    expect(await service.readSection('skills'), equals(['Dart']));
  });
}
