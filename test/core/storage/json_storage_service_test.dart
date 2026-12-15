import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;

import 'package:bewerbung_studio/core/storage/json_storage_service.dart';

// ==================================================
// SECTION: JSON Storage Tests
// ==================================================

void main() {
  const storage = JsonStorageService();

  late Directory tempDirectory;
  late File testFile;

  // ==================================================
  // SECTION: Test Environment
  // ==================================================

  setUp(() async {
    tempDirectory = await Directory.systemTemp.createTemp('bewerbung_test_');

    testFile = File(p.join(tempDirectory.path, 'test.json'));
  });

  tearDown(() async {
    await tempDirectory.delete(recursive: true);
  });

  // ==================================================
  // SECTION: Missing File Test
  // ==================================================

  test('Returns null when file does not exist', () async {
    final result = await storage.read(testFile);

    expect(result, isNull);
  });

  // ==================================================
  // SECTION: Write and Read Test
  // ==================================================

  test('Writes and reads JSON correctly', () async {
    final data = {
      'name': 'Max Mustermann',
      'skills': ['Flutter', 'Dart', 'PHP'],
      'active': true,
      'schemaVersion': 1,
    };

    await storage.write(testFile, data);

    final result = await storage.read(testFile);

    expect(result, equals(data));
  });

  // ==================================================
  // SECTION: Update Existing File Test
  // ==================================================

  test('Replaces existing JSON data', () async {
    await storage.write(testFile, {'name': 'Old Name'});

    await storage.write(testFile, {'name': 'New Name'});

    final result = await storage.read(testFile);

    expect(result, equals({'name': 'New Name'}));
  });

  // ==================================================
  // SECTION: Unicode Test
  // ==================================================

  test('Preserves Unicode characters', () async {
    final data = {
      'german': 'Müller, Straße, Österreich',
      'arabic': 'مهندس برمجيات',
      'english': 'Software Developer',
    };

    await storage.write(testFile, data);

    final result = await storage.read(testFile);

    expect(result, equals(data));
  });

  // ==================================================
  // SECTION: Invalid JSON Test
  // ==================================================

  test('Rejects corrupted JSON', () async {
    await testFile.writeAsString('{ invalid json }');

    await expectLater(storage.read(testFile), throwsA(isA<FormatException>()));
  });

  // ==================================================
  // SECTION: Invalid Root Type Test
  // ==================================================

  test('Rejects JSON arrays as root objects', () async {
    await testFile.writeAsString('["Flutter", "Dart"]');

    await expectLater(storage.read(testFile), throwsA(isA<FormatException>()));
  });
}
