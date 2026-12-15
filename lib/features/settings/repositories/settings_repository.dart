import '../../../core/storage/json_storage_service.dart';
import '../../../core/storage/storage_paths.dart';
import '../models/app_settings.dart';

// ==================================================
// SECTION: Settings Repository
// ==================================================

class SettingsRepository {
  final StoragePaths storagePaths;
  final JsonStorageService jsonStorage;

  static const int schemaVersion = 1;

  const SettingsRepository({
    required this.storagePaths,
    required this.jsonStorage,
  });

  // ==================================================
  // SECTION: Load Settings
  // ==================================================

  Future<AppSettings> load() async {
    final data = await jsonStorage.read(storagePaths.settingsFile);

    if (data == null) {
      return const AppSettings();
    }

    if (data['schemaVersion'] != schemaVersion) {
      throw const FormatException('Unsupported settings schema version.');
    }

    return AppSettings.fromJson(data);
  }

  // ==================================================
  // SECTION: Save Settings
  // ==================================================

  Future<void> save(AppSettings settings) async {
    await jsonStorage.write(storagePaths.settingsFile, {
      'schemaVersion': schemaVersion,
      ...settings.toJson(),
    });
  }
}
