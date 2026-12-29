import '../../../core/storage/profile_storage_service.dart';
import '../models/skill.dart';
import '../models/skill_category.dart';

// ==================================================
// SECTION: Skills Repository
// ==================================================

class SkillsRepository {
  final ProfileStorageService profileStorage;

  static const String sectionName = 'skills';
  static const String categoriesSectionName = 'skillCategories';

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
  // SECTION: Load Skill Categories
  // ==================================================

  /// Missing sections belong to profiles without categories and read as empty.
  Future<List<SkillCategory>> loadCategories() async {
    final categories = await profileStorage.readSection(categoriesSectionName);

    if (categories == null) {
      return [];
    }

    if (categories is! List) {
      throw const FormatException('Invalid skill categories structure.');
    }

    final result = <SkillCategory>[];

    for (final item in categories) {
      if (item is! Map<String, dynamic>) {
        throw const FormatException('Invalid skill category entry.');
      }

      result.add(SkillCategory.fromJson(item));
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

  // ==================================================
  // SECTION: Save Skill Categories
  // ==================================================

  Future<void> saveCategories(List<SkillCategory> categories) {
    final json = categories.map((category) => category.toJson()).toList();

    return profileStorage.writeSection(
      section: categoriesSectionName,
      value: json,
    );
  }

  // ==================================================
  // SECTION: Save Skills and Categories
  // ==================================================

  /// Stores skills and categories together so assignments never go stale.
  Future<void> saveAll({
    required List<Skill> skills,
    required List<SkillCategory> categories,
  }) {
    return profileStorage.writeSections({
      sectionName: skills.map((skill) => skill.toJson()).toList(),
      categoriesSectionName: categories
          .map((category) => category.toJson())
          .toList(),
    });
  }
}
