import '../../../core/storage/profile_storage_service.dart';
import '../models/work_experience.dart';

// ==================================================
// SECTION: Work Experience Repository
// ==================================================

class WorkExperienceRepository {
  final ProfileStorageService profileStorage;

  static const String sectionName = 'workExperience';

  const WorkExperienceRepository({required this.profileStorage});

  // ==================================================
  // SECTION: Load Work Experience
  // ==================================================

  Future<List<WorkExperience>> load() async {
    final experiences = await profileStorage.readSection(sectionName);

    if (experiences == null) {
      return [];
    }

    if (experiences is! List) {
      throw const FormatException('Invalid work experience structure.');
    }

    final result = <WorkExperience>[];

    for (final item in experiences) {
      if (item is! Map<String, dynamic>) {
        throw const FormatException('Invalid work experience entry.');
      }

      result.add(WorkExperience.fromJson(item));
    }

    return result;
  }

  // ==================================================
  // SECTION: Save Work Experience
  // ==================================================

  Future<void> save(List<WorkExperience> experiences) {
    final json = experiences.map((experience) => experience.toJson()).toList();

    return profileStorage.writeSection(section: sectionName, value: json);
  }
}
