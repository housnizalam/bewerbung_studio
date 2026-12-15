import '../../../core/storage/json_storage_service.dart';
import '../../../core/storage/storage_paths.dart';
import '../models/personal_data.dart';

// ==================================================
// SECTION: Personal Data Repository
// ==================================================

class PersonalDataRepository {
  final StoragePaths storagePaths;
  final JsonStorageService jsonStorage;

  static const int schemaVersion = 1;

  const PersonalDataRepository({
    required this.storagePaths,
    required this.jsonStorage,
  });

  // ==================================================
  // SECTION: Load Personal Data
  // ==================================================

  Future<PersonalData> load() async {
    final profile = await _readProfile();

    final personalData = profile['personalData'];

    if (personalData == null) {
      return const PersonalData();
    }

    if (personalData is! Map<String, dynamic>) {
      throw const FormatException('Invalid personal data structure.');
    }

    return PersonalData.fromJson(personalData);
  }

  // ==================================================
  // SECTION: Save Personal Data
  // ==================================================

  Future<void> save(PersonalData personalData) async {
    final profile = await _readProfile();

    profile['schemaVersion'] = schemaVersion;
    profile['personalData'] = personalData.toJson();

    await jsonStorage.write(storagePaths.profileFile, profile);
  }

  // ==================================================
  // SECTION: Read Profile Document
  // ==================================================

  Future<Map<String, dynamic>> _readProfile() async {
    final profile = await jsonStorage.read(storagePaths.profileFile);

    if (profile == null) {
      return {'schemaVersion': schemaVersion};
    }

    if (profile['schemaVersion'] != schemaVersion) {
      throw const FormatException('Unsupported profile schema version.');
    }

    return profile;
  }
}
