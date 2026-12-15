import 'package:flutter/material.dart';

import 'app/app.dart';
import 'core/storage/storage_paths.dart';
import 'core/storage/json_storage_service.dart';
import 'features/settings/models/app_settings.dart';
import 'features/settings/repositories/settings_repository.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/providers/storage_providers.dart';

// ==================================================
// SECTION: Application Entry Point
// ==================================================

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // ==================================================
  // SECTION: Storage Initialization
  // ==================================================

  final storage = await StoragePaths.initialize();

  debugPrint('Storage directory: ${storage.rootDirectory.path}');

  // ==================================================
  // SECTION: Settings Initialization
  // ==================================================

  final settingsRepository = SettingsRepository(
    storagePaths: storage,
    jsonStorage: const JsonStorageService(),
  );

  AppSettings settings;
  SettingsRepository? writableSettingsRepository;

  try {
    settings = await settingsRepository.load();
    writableSettingsRepository = settingsRepository;
  } catch (error) {
    debugPrint('Failed to load settings: $error');

    // Keep the application usable without overwriting
    // potentially corrupted or unsupported settings.
    settings = const AppSettings();
  }

  // ==================================================
  // SECTION: Start Application
  // ==================================================

  runApp(
    ProviderScope(
      overrides: [storagePathsProvider.overrideWithValue(storage)],
      child: BewerbungStudioApp(
        initialSettings: settings,
        settingsRepository: writableSettingsRepository,
      ),
    ),
  );
}
