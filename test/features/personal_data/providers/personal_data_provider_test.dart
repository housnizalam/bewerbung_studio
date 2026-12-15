import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:bewerbung_studio/core/providers/storage_providers.dart';
import 'package:bewerbung_studio/core/storage/storage_paths.dart';
import 'package:bewerbung_studio/features/personal_data/models/personal_data.dart';
import 'package:bewerbung_studio/features/personal_data/providers/personal_data_provider.dart';

// ==================================================
// SECTION: Personal Data Provider Tests
// ==================================================

void main() {
  late Directory tempDirectory;
  late StoragePaths storagePaths;
  late ProviderContainer container;

  // ==================================================
  // SECTION: Test Environment
  // ==================================================

  setUp(() async {
    tempDirectory = await Directory.systemTemp.createTemp(
      'personal_data_provider_test_',
    );

    storagePaths = StoragePaths(tempDirectory);

    await storagePaths.createDirectories();

    container = ProviderContainer(
      overrides: [storagePathsProvider.overrideWithValue(storagePaths)],
    );
  });

  tearDown(() async {
    container.dispose();

    await tempDirectory.delete(recursive: true);
  });

  // ==================================================
  // SECTION: Initial State Test
  // ==================================================

  test('Loads empty personal data on first launch', () async {
    final profile = await container.read(personalDataProvider.future);

    expect(profile.firstName, isEmpty);
    expect(profile.lastName, isEmpty);
  });

  // ==================================================
  // SECTION: Save and State Update Test
  // ==================================================

  test('Saves personal data and updates shared state', () async {
    await container.read(personalDataProvider.future);

    const profile = PersonalData(firstName: 'Max', lastName: 'Müller');

    await container.read(personalDataProvider.notifier).save(profile);

    final state = container.read(personalDataProvider);

    expect(state.asData?.value.fullName, 'Max Müller');

    final repository = container.read(personalDataRepositoryProvider);

    final savedProfile = await repository.load();

    expect(savedProfile.fullName, 'Max Müller');
  });

  // ==================================================
  // SECTION: Reload Persisted Data Test
  // ==================================================

  test('Loads saved data in a new container', () async {
    final repository = container.read(personalDataRepositoryProvider);

    await repository.save(const PersonalData(firstName: 'Max'));

    final newContainer = ProviderContainer(
      overrides: [storagePathsProvider.overrideWithValue(storagePaths)],
    );

    try {
      final profile = await newContainer.read(personalDataProvider.future);

      expect(profile.firstName, 'Max');
    } finally {
      newContainer.dispose();
    }
  });
}
