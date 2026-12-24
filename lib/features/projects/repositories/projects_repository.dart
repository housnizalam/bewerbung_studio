import '../../../core/storage/profile_storage_service.dart';
import '../models/project_entry.dart';

// ==================================================
// SECTION: Projects Repository
// ==================================================

class ProjectsRepository {
  final ProfileStorageService profileStorage;

  static const String sectionName = 'projects';

  const ProjectsRepository({required this.profileStorage});

  // ==================================================
  // SECTION: Load Projects
  // ==================================================

  Future<List<ProjectEntry>> load() async {
    final projects = await profileStorage.readSection(sectionName);

    if (projects == null) {
      return [];
    }

    if (projects is! List) {
      throw const FormatException('Invalid projects structure.');
    }

    final result = <ProjectEntry>[];

    for (final item in projects) {
      if (item is! Map<String, dynamic>) {
        throw const FormatException('Invalid project entry.');
      }

      result.add(ProjectEntry.fromJson(item));
    }

    return result;
  }

  // ==================================================
  // SECTION: Save Projects
  // ==================================================

  Future<void> save(List<ProjectEntry> projects) {
    final json = projects.map((project) => project.toJson()).toList();

    return profileStorage.writeSection(section: sectionName, value: json);
  }
}
