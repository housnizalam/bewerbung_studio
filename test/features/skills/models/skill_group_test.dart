import 'package:flutter_test/flutter_test.dart';

import 'package:bewerbung_studio/features/skills/models/skill.dart';
import 'package:bewerbung_studio/features/skills/models/skill_category.dart';
import 'package:bewerbung_studio/features/skills/models/skill_group.dart';

// ==================================================
// SECTION: Skill Group Tests
// ==================================================

void main() {
  const languages = SkillCategory(id: 'cat-lang', name: 'Sprachen');
  const data = SkillCategory(id: 'cat-data', name: 'Daten');

  const dart = Skill(id: 's1', name: 'Dart', categoryId: 'cat-lang');
  const sql = Skill(id: 's2', name: 'SQL', categoryId: 'cat-data');
  const git = Skill(id: 's3', name: 'Git');
  const orphan = Skill(id: 's4', name: 'Orphan', categoryId: 'cat-deleted');

  // ==================================================
  // SECTION: Category Key Resolution
  // ==================================================

  test('Keeps known category assignments', () {
    expect(resolveCategoryKey('cat-lang', {'cat-lang'}), 'cat-lang');
    expect(skillCategoryKey(dart, {'cat-lang'}), 'cat-lang');
  });

  test('Falls back to uncategorized for unknown or missing assignments', () {
    final knownIds = {'cat-lang'};

    expect(resolveCategoryKey(null, knownIds), isNull);
    expect(resolveCategoryKey('', knownIds), isNull);
    expect(resolveCategoryKey('cat-deleted', knownIds), isNull);
    expect(skillCategoryKey(orphan, knownIds), isNull);
    expect(skillCategoryKey(git, knownIds), isNull);
  });

  // ==================================================
  // SECTION: Grouping
  // ==================================================

  test('Groups skills by category and keeps category and skill order', () {
    final groups = groupSkills([sql, git, dart], [languages, data]);

    expect(groups.map((group) => group.category?.name).toList(), [
      'Sprachen',
      'Daten',
      null,
    ]);

    expect(groups[0].skills.map((skill) => skill.name).toList(), ['Dart']);
    expect(groups[1].skills.map((skill) => skill.name).toList(), ['SQL']);
    expect(groups[2].skills.map((skill) => skill.name).toList(), ['Git']);
  });

  test('Skips empty categories by default', () {
    final groups = groupSkills([dart], [languages, data]);

    expect(groups.map((group) => group.category?.name).toList(), ['Sprachen']);
  });

  test('Keeps empty categories when keepEmpty is set', () {
    final groups = groupSkills([dart], [languages, data], keepEmpty: true);

    expect(groups.map((group) => group.category?.name).toList(), [
      'Sprachen',
      'Daten',
      null,
    ]);

    expect(groups[1].isEmpty, isTrue);
    expect(groups[2].isEmpty, isTrue);
    expect(groups[2].isUncategorized, isTrue);
  });

  test('Treats unknown category references as uncategorized', () {
    final groups = groupSkills([orphan, dart], [languages]);

    expect(groups.first.isUncategorized, isFalse);
    expect(groups.first.skills.map((skill) => skill.name).toList(), ['Dart']);

    expect(groups.last.isUncategorized, isTrue);
    expect(groups.last.skills.map((skill) => skill.name).toList(), ['Orphan']);
  });

  test('Places uncategorized skills last even when they lead the input', () {
    final groups = groupSkills([git, dart], [languages]);

    expect(groups.map((group) => group.category?.name).toList(), [
      'Sprachen',
      null,
    ]);
  });

  test('Returns no groups without skills or categories', () {
    expect(groupSkills(const [], const []), isEmpty);
  });

  // ==================================================
  // SECTION: Immutability
  // ==================================================

  test('Prevents external modification of grouped skills', () {
    final group = SkillGroup(category: languages, skills: const [dart]);

    expect(
      () => group.skills.add(const Skill(id: 'external', name: 'External')),
      throwsUnsupportedError,
    );
  });
}
