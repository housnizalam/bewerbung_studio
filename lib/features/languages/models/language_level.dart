// ==================================================
// SECTION: Language Proficiency Levels
// ==================================================

enum LanguageLevel {
  a1,
  a2,
  b1,
  b2,
  c1,
  c2,
  native;

  // ==================================================
  // SECTION: Storage Serialization
  // ==================================================

  String toJson() => name;

  static LanguageLevel fromJson(String value) {
    for (final level in values) {
      if (level.name == value) {
        return level;
      }
    }

    throw FormatException('Invalid language level: $value');
  }
}
