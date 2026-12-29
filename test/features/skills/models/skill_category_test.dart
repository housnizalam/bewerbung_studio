import 'package:flutter_test/flutter_test.dart';

import 'package:bewerbung_studio/features/skills/models/skill_category.dart';

// ==================================================
// SECTION: Skill Category Model Tests
// ==================================================

void main() {
  const category = SkillCategory(id: 'cat-001', name: 'Programmiersprachen');

  // ==================================================
  // SECTION: JSON Serialization
  // ==================================================

  test('Serializes a category to JSON', () {
    expect(category.toJson(), {'id': 'cat-001', 'name': 'Programmiersprachen'});
  });

  // ==================================================
  // SECTION: JSON Deserialization
  // ==================================================

  test('Creates a category from JSON and trims the name', () {
    final result = SkillCategory.fromJson({'id': 'cat-002', 'name': ' Tools '});

    expect(result.id, 'cat-002');
    expect(result.name, 'Tools');
  });

  test('Rejects missing or blank category IDs', () {
    for (final json in <Map<String, dynamic>>[
      {'name': 'Tools'},
      {'id': '', 'name': 'Tools'},
      {'id': '   ', 'name': 'Tools'},
      {'id': 5, 'name': 'Tools'},
    ]) {
      expect(
        () => SkillCategory.fromJson(json),
        throwsA(isA<FormatException>()),
        reason: json.toString(),
      );
    }
  });

  test('Rejects missing or blank category names', () {
    for (final json in <Map<String, dynamic>>[
      {'id': 'cat-002'},
      {'id': 'cat-002', 'name': ''},
      {'id': 'cat-002', 'name': '   '},
      {'id': 'cat-002', 'name': 7},
    ]) {
      expect(
        () => SkillCategory.fromJson(json),
        throwsA(isA<FormatException>()),
        reason: json.toString(),
      );
    }
  });

  // ==================================================
  // SECTION: Update Category
  // ==================================================

  test('Renames a category without changing its ID', () {
    final updated = category.copyWith(name: 'Sprachen');

    expect(updated.id, category.id);
    expect(updated.name, 'Sprachen');
    expect(category.name, 'Programmiersprachen');
  });

  test('Keeps the existing name when copyWith omits it', () {
    expect(category.copyWith().name, category.name);
  });

  // ==================================================
  // SECTION: JSON Round Trip
  // ==================================================

  test('Preserves a category during JSON round trip', () {
    final restored = SkillCategory.fromJson(category.toJson());

    expect(restored.id, category.id);
    expect(restored.name, category.name);
  });
}
