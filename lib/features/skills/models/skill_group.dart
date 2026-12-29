import 'skill.dart';
import 'skill_category.dart';

// ==================================================
// SECTION: Skill Group Model
// ==================================================

/// Skills that belong to one category. [category] is null for uncategorized.
class SkillGroup {
  final SkillCategory? category;
  final List<Skill> skills;

  SkillGroup({required this.category, required Iterable<Skill> skills})
    : skills = List.unmodifiable(skills);

  bool get isUncategorized => category == null;

  bool get isEmpty => skills.isEmpty;
}

// ==================================================
// SECTION: Skill Grouping
// ==================================================

/// Resolves a category reference to a known category. Unknown or missing
/// assignments fall back to the uncategorized group.
String? resolveCategoryKey(String? categoryId, Set<String> knownCategoryIds) {
  if (categoryId == null || !knownCategoryIds.contains(categoryId)) {
    return null;
  }

  return categoryId;
}

/// Resolves the category a skill is displayed in.
String? skillCategoryKey(Skill skill, Set<String> knownCategoryIds) {
  return resolveCategoryKey(skill.categoryId, knownCategoryIds);
}

/// Groups skills by category, keeping the category order and the skill order.
///
/// Empty categories are skipped unless [keepEmpty] is set. The uncategorized
/// group is always placed after the configured categories.
List<SkillGroup> groupSkills(
  Iterable<Skill> skills,
  Iterable<SkillCategory> categories, {
  bool keepEmpty = false,
}) {
  final categoryList = categories.toList();
  final knownIds = {for (final category in categoryList) category.id};
  final grouped = <String?, List<Skill>>{};

  for (final skill in skills) {
    final key = skillCategoryKey(skill, knownIds);

    grouped.putIfAbsent(key, () => <Skill>[]).add(skill);
  }

  final result = <SkillGroup>[];

  for (final category in categoryList) {
    final entries = grouped[category.id] ?? const <Skill>[];

    if (keepEmpty || entries.isNotEmpty) {
      result.add(SkillGroup(category: category, skills: entries));
    }
  }

  final uncategorized = grouped[null] ?? const <Skill>[];

  if (keepEmpty || uncategorized.isNotEmpty) {
    result.add(SkillGroup(category: null, skills: uncategorized));
  }

  return result;
}
