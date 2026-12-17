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
}
