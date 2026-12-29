import 'json_storage_service.dart';
import 'storage_paths.dart';

// ==================================================
// SECTION: Profile Storage Service
// ==================================================

class ProfileStorageService {
  final StoragePaths storagePaths;
  final JsonStorageService jsonStorage;

  static const int schemaVersion = 1;

  Future<void> _writeQueue = Future<void>.value();

  ProfileStorageService({
    required this.storagePaths,
    required this.jsonStorage,
  });

  // ==================================================
  // SECTION: Read Profile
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

  // ==================================================
  // SECTION: Read Profile Section
  // ==================================================

  Future<Object?> readSection(String section) async {
    _validateSectionName(section);

    await _writeQueue;

    final profile = await _readProfile();

    return profile[section];
  }

  // ==================================================
  // SECTION: Write Profile Section
  // ==================================================

  Future<void> writeSection({required String section, required Object value}) {
    return writeSections({section: value});
  }

  // ==================================================
  // SECTION: Write Profile Sections
  // ==================================================

  /// Writes several sections in one profile write so related data stays
  /// consistent.
  Future<void> writeSections(Map<String, Object> sections) {
    for (final section in sections.keys) {
      _validateSectionName(section);
    }

    final operation = _writeQueue.then((_) async {
      final profile = await _readProfile();

      profile.addAll(sections);

      await jsonStorage.write(storagePaths.profileFile, profile);
    });

    // Keep the queue usable even if an operation fails.

    _writeQueue = operation.then<void>(
      (_) {},
      onError: (Object error, StackTrace stackTrace) {},
    );

    return operation;
  }

  // ==================================================
  // SECTION: Section Name Validation
  // ==================================================

  void _validateSectionName(String section) {
    if (section.trim().isEmpty || section == 'schemaVersion') {
      throw ArgumentError('Invalid profile section name.');
    }
  }
}
