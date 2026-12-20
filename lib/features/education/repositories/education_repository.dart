import '../../../core/storage/profile_storage_service.dart';
import '../models/education_entry.dart';

// ==================================================
// SECTION: Education Repository
// ==================================================

class EducationRepository {
  final ProfileStorageService profileStorage;

  static const String sectionName = 'education';

  const EducationRepository({required this.profileStorage});

  // ==================================================
  // SECTION: Load Education
  // ==================================================

  Future<List<EducationEntry>> load() async {
    final education = await profileStorage.readSection(sectionName);

    if (education == null) {
      return [];
    }

    if (education is! List) {
      throw const FormatException('Invalid education structure.');
    }

    final result = <EducationEntry>[];

    for (final item in education) {
      if (item is! Map<String, dynamic>) {
        throw const FormatException('Invalid education entry.');
      }

      result.add(EducationEntry.fromJson(item));
    }

    return result;
  }

  // ==================================================
  // SECTION: Save Education
  // ==================================================

  Future<void> save(List<EducationEntry> education) {
    final json = education.map((entry) => entry.toJson()).toList();

    return profileStorage.writeSection(section: sectionName, value: json);
  }
}
