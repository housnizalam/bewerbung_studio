import '../../../core/storage/profile_storage_service.dart';
import '../models/skill.dart';

// ==================================================
// SECTION: Skills Repository
// ==================================================

class SkillsRepository {
  final ProfileStorageService profileStorage;

  static const String sectionName = 'skills';

  const SkillsRepository({required this.profileStorage});

  // ==================================================
  // SECTION: Load Skills
  // ==================================================

  Future<List<Skill>> load() async {
    final skills = await profileStorage.readSection(sectionName);

    if (skills == null) {
      return [];
    }

    if (skills is! List) {
      throw const FormatException('Invalid skills structure.');
    }

    final result = <Skill>[];

    for (final item in skills) {
      if (item is! Map<String, dynamic>) {
        throw const FormatException('Invalid skill entry.');
      }

      result.add(Skill.fromJson(item));
    }

    return result;
  }

  // ==================================================
  // SECTION: Save Skills
  // ==================================================

  Future<void> save(List<Skill> skills) {
    final json = skills.map((skill) => skill.toJson()).toList();

    return profileStorage.writeSection(section: sectionName, value: json);
  }
}
