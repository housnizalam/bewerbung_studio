import 'package:flutter_test/flutter_test.dart';

import 'package:bewerbung_studio/features/skills/models/skill.dart';
import 'package:bewerbung_studio/features/skills/models/skill_category.dart';
import 'package:bewerbung_studio/features/skills/models/skills_state.dart';

// ==================================================
// SECTION: Skills State Tests
// ==================================================

void main() {
  const languages = SkillCategory(id: 'cat-lang', name: 'Sprachen');
  const data = SkillCategory(id: 'cat-data', name: 'Daten');

  const dart = Skill(id: 's1', name: 'Dart', categoryId: 'cat-lang');
  const git = Skill(id: 's2', name: 'Git');

  SkillsState initialState({List<SkillCategory> categories = const []}) {
    return SkillsState.initial([dart, git], categories: categories);
  }

  // ==================================================
  // SECTION: Category Availability
  // ==================================================

  test('Profiles without categories stay flat', () {
    final state = initialState();

    expect(state.hasCategories, isFalse);

    final groups = state.draftGroups;

    expect(groups, hasLength(1));
    expect(groups.single.isUncategorized, isTrue);
    expect(groups.single.skills.map((skill) => skill.name).toList(), [
      'Dart',
      'Git',
    ]);
  });

  test('Profiles with categories expose every configured group', () {
    final state = initialState(categories: const [languages, data]);

    expect(state.hasCategories, isTrue);

    final groups = state.draftGroups;

    expect(groups.map((group) => group.category?.name).toList(), [
      'Sprachen',
      'Daten',
      null,
    ]);

    expect(groups[0].skills.map((skill) => skill.name).toList(), ['Dart']);
    expect(groups[1].isEmpty, isTrue);
    expect(groups[2].skills.map((skill) => skill.name).toList(), ['Git']);
  });

  // ==================================================
  // SECTION: Unsaved Changes
  // ==================================================

  test('A loaded state has no unsaved changes', () {
    expect(
      initialState(categories: const [languages]).hasUnsavedChanges,
      isFalse,
    );
  });

  test('Detects added categories', () {
    final state = initialState().copyWith(draftCategories: const [languages]);

    expect(state.hasUnsavedChanges, isTrue);
  });

  test('Detects renamed categories', () {
    final state = initialState(categories: const [languages]).copyWith(
      draftCategories: const [
        SkillCategory(id: 'cat-lang', name: 'Sprachen & Tools'),
      ],
    );

    expect(state.hasUnsavedChanges, isTrue);
  });

  test('Detects reordered categories', () {
    final state = initialState(categories: const [languages, data])
        .copyWith(draftCategories: const [data, languages]);

    expect(state.hasUnsavedChanges, isTrue);
  });

  test('Detects changed skill category assignments', () {
    final state = initialState(categories: const [languages]).copyWith(
      draftSkills: [dart.withCategory(null), git.withCategory('cat-lang')],
    );

    expect(state.hasUnsavedChanges, isTrue);
  });

  // ==================================================
  // SECTION: Immutability
  // ==================================================

  test('Prevents external modification of category lists', () {
    final state = initialState(categories: const [languages]);

    expect(() => state.draftCategories.add(data), throwsUnsupportedError);

    expect(() => state.savedCategories.add(data), throwsUnsupportedError);
  });
}
