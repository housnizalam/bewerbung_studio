import '../../../core/storage/profile_storage_service.dart';
import '../models/personal_data.dart';

// ==================================================
// SECTION: Personal Data Repository
// ==================================================

class PersonalDataRepository {
  final ProfileStorageService profileStorage;

  static const String sectionName = 'personalData';

  const PersonalDataRepository({required this.profileStorage});

  // ==================================================
  // SECTION: Load Personal Data
  // ==================================================

  Future<PersonalData> load() async {
    final personalData = await profileStorage.readSection(sectionName);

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

  Future<void> save(PersonalData personalData) {
    return profileStorage.writeSection(
      section: sectionName,
      value: personalData.toJson(),
    );
  }
}
