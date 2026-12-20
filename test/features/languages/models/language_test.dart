import 'package:flutter_test/flutter_test.dart';

import 'package:bewerbung_studio/features/languages/models/language.dart';
import 'package:bewerbung_studio/features/languages/models/language_level.dart';

// ==================================================
// SECTION: Language Model Tests
// ==================================================

void main() {
  const language = Language(
    id: 'language-1',
    name: 'Deutsch',
    level: LanguageLevel.b2,
  );

  // ==================================================
  // SECTION: Default Values
  // ==================================================

  test('New languages are active by default', () {
    expect(language.isActive, isTrue);
  });

  // ==================================================
  // SECTION: JSON Serialization
  // ==================================================

  test('Converts language to JSON', () {
    expect(language.toJson(), {
      'id': 'language-1',
      'name': 'Deutsch',
      'level': 'b2',
      'isActive': true,
    });
  });

  // ==================================================
  // SECTION: JSON Deserialization
  // ==================================================

  test('Restores language from JSON', () {
    final restored = Language.fromJson(language.toJson());

    expect(restored.id, language.id);
    expect(restored.name, language.name);
    expect(restored.level, language.level);
    expect(restored.isActive, language.isActive);
  });

  test('Restores inactive languages correctly', () {
    final restored = Language.fromJson({
      'id': 'language-2',
      'name': 'Englisch',
      'level': 'b1',
      'isActive': false,
    });

    expect(restored.isActive, isFalse);
  });

  // ==================================================
  // SECTION: Immutable Updates
  // ==================================================

  test('Updates language level using copyWith', () {
    final updated = language.copyWith(level: LanguageLevel.c1);

    expect(updated.level, LanguageLevel.c1);
    expect(language.level, LanguageLevel.b2);

    expect(updated.id, language.id);
    expect(updated.name, language.name);
    expect(updated.isActive, language.isActive);
  });

  test('Deactivates language without changing original', () {
    final updated = language.copyWith(isActive: false);

    expect(updated.isActive, isFalse);
    expect(language.isActive, isTrue);
  });

  // ==================================================
  // SECTION: Language Level Serialization
  // ==================================================

  test('All language levels support JSON round trips', () {
    for (final level in LanguageLevel.values) {
      final restored = LanguageLevel.fromJson(level.toJson());

      expect(restored, level);
    }
  });

  // ==================================================
  // SECTION: Invalid Data
  // ==================================================

  test('Rejects unknown language levels', () {
    expect(
      () => LanguageLevel.fromJson('invalid'),
      throwsA(isA<FormatException>()),
    );
  });
}
