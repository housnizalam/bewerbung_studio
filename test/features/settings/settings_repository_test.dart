import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import 'package:bewerbung_studio/core/storage/json_storage_service.dart';
import 'package:bewerbung_studio/core/storage/storage_paths.dart';
import 'package:bewerbung_studio/features/settings/models/app_settings.dart';
import 'package:bewerbung_studio/features/settings/repositories/settings_repository.dart';

// ==================================================
// SECTION: Settings Repository Tests
// ==================================================

void main() {
  const jsonStorage = JsonStorageService();

  late Directory tempDirectory;
  late StoragePaths storagePaths;
  late SettingsRepository repository;

  // ==================================================
  // SECTION: Test Environment
  // ==================================================

  setUp(() async {
    tempDirectory = await Directory.systemTemp.createTemp('settings_test_');

    storagePaths = StoragePaths(tempDirectory);

    repository = SettingsRepository(
      storagePaths: storagePaths,
      jsonStorage: jsonStorage,
    );
  });

  tearDown(() async {
    await tempDirectory.delete(recursive: true);
  });

  // ==================================================
  // SECTION: Default Language Test
  // ==================================================

  test('Uses German on first launch', () async {
    final settings = await repository.load();

    expect(settings.languageCode, 'de');
  });

  // ==================================================
  // SECTION: Save and Load Test
  // ==================================================

  test('Persists the selected language', () async {
    await repository.save(const AppSettings(languageCode: 'en'));

    final settings = await repository.load();

    expect(settings.languageCode, 'en');
  });

  // ==================================================
  // SECTION: Update Language Test
  // ==================================================

  test('Updates an existing language setting', () async {
    await repository.save(const AppSettings(languageCode: 'en'));

    await repository.save(const AppSettings(languageCode: 'de'));

    final settings = await repository.load();

    expect(settings.languageCode, 'de');
  });

  // ==================================================
  // SECTION: Invalid Language Test
  // ==================================================

  test('Rejects unsupported languages', () async {
    await jsonStorage.write(storagePaths.settingsFile, {
      'schemaVersion': 1,
      'languageCode': 'invalid',
    });

    await expectLater(repository.load(), throwsA(isA<FormatException>()));
  });

  // ==================================================
  // SECTION: Invalid Schema Test
  // ==================================================

  test('Rejects unsupported schema versions', () async {
    await jsonStorage.write(storagePaths.settingsFile, {
      'schemaVersion': 99,
      'languageCode': 'en',
    });

    await expectLater(repository.load(), throwsA(isA<FormatException>()));
  });
}
