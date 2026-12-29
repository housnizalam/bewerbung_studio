import 'package:flutter_test/flutter_test.dart';

import 'package:bewerbung_studio/features/skills/models/skill.dart';

// ==================================================
// SECTION: Skill Model Tests
// ==================================================

void main() {
  const skill = Skill(id: 'skill-001', name: 'Flutter');

  // SECTION: Default State

  test('New skills are active by default', () {
    expect(skill.isActive, isTrue);
  });

  // SECTION: JSON Serialization

  test('Serializes skill to JSON', () {
    expect(skill.toJson(), {
      'id': 'skill-001',
      'name': 'Flutter',
      'isActive': true,
    });
  });

  // SECTION: JSON Deserialization

  test('Creates skill from JSON', () {
    final result = Skill.fromJson({
      'id': 'skill-002',
      'name': 'JavaScript',
      'isActive': false,
    });

    expect(result.id, 'skill-002');
    expect(result.name, 'JavaScript');
    expect(result.isActive, isFalse);
  });

  test('Defaults to active when isActive is missing', () {
    final result = Skill.fromJson({'id': 'skill-003', 'name': 'SQL'});

    expect(result.isActive, isTrue);
  });

  // SECTION: Update Skill

  test('Updates skill name without changing its ID', () {
    final updated = skill.copyWith(name: 'Flutter & Dart');

    expect(updated.id, skill.id);
    expect(updated.name, 'Flutter & Dart');
    expect(updated.isActive, isTrue);
  });

  // SECTION: Toggle Active State

  test('Deactivates a skill without deleting its data', () {
    final updated = skill.copyWith(isActive: false);

    expect(updated.isActive, isFalse);
    expect(updated.id, skill.id);
    expect(updated.name, skill.name);
  });

  // SECTION: Immutability

  test('Updating a skill preserves the original object', () {
    final updated = skill.copyWith(name: 'React', isActive: false);

    expect(skill.name, 'Flutter');
    expect(skill.isActive, isTrue);

    expect(updated.name, 'React');
    expect(updated.isActive, isFalse);
  });

  // SECTION: JSON Round Trip

  test('Preserves inactive state during JSON round trip', () {
    final inactiveSkill = skill.copyWith(isActive: false);

    final restored = Skill.fromJson(inactiveSkill.toJson());

    expect(restored.id, inactiveSkill.id);
    expect(restored.name, inactiveSkill.name);
    expect(restored.isActive, isFalse);
  });

  // ==================================================
  // SECTION: Optional Category
  // ==================================================

  test('Uncategorized skills keep the legacy JSON shape', () {
    expect(skill.categoryId, isNull);
    expect(skill.toJson().containsKey('categoryId'), isFalse);
  });

  test('Serializes and restores a category assignment', () {
    final categorized = skill.withCategory('cat-lang');

    expect(categorized.toJson(), {
      'id': 'skill-001',
      'name': 'Flutter',
      'isActive': true,
      'categoryId': 'cat-lang',
    });

    final restored = Skill.fromJson(categorized.toJson());

    expect(restored.categoryId, 'cat-lang');
  });

  test('Ignores blank or non-string category values', () {
    for (final value in <Object?>[null, '', '   ', 5]) {
      final restored = Skill.fromJson({
        'id': 'skill-004',
        'name': 'Dart',
        'categoryId': value,
      });

      expect(restored.categoryId, isNull, reason: '$value');
    }
  });

  test('Keeps the category when renaming or toggling a skill', () {
    final categorized = skill.withCategory('cat-lang');

    final updated = categorized.copyWith(name: 'Dart', isActive: false);

    expect(updated.categoryId, 'cat-lang');
    expect(updated.name, 'Dart');
    expect(updated.isActive, isFalse);
  });

  test('Removing a category keeps the skill itself', () {
    final categorized = skill.withCategory('cat-lang');
    final uncategorized = categorized.withCategory(null);

    expect(uncategorized.categoryId, isNull);
    expect(uncategorized.id, skill.id);
    expect(uncategorized.name, skill.name);
    expect(uncategorized.isActive, skill.isActive);
    expect(categorized.categoryId, 'cat-lang');
  });
}
