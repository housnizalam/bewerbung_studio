import 'language_level.dart';

// ==================================================
// SECTION: Language Data Model
// ==================================================

class Language {
  final String id;
  final String name;
  final LanguageLevel level;
  final bool isActive;

  const Language({
    required this.id,
    required this.name,
    required this.level,
    this.isActive = true,
  });

  // ==================================================
  // SECTION: JSON Deserialization
  // ==================================================

  factory Language.fromJson(Map<String, dynamic> json) {
    return Language(
      id: json['id'] as String,
      name: json['name'] as String,
      level: LanguageLevel.fromJson(json['level'] as String),
      isActive: json['isActive'] as bool? ?? true,
    );
  }

  // ==================================================
  // SECTION: JSON Serialization
  // ==================================================

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'level': level.toJson(),
      'isActive': isActive,
    };
  }

  // ==================================================
  // SECTION: Immutable Updates
  // ==================================================

  Language copyWith({
    String? id,
    String? name,
    LanguageLevel? level,
    bool? isActive,
  }) {
    return Language(
      id: id ?? this.id,
      name: name ?? this.name,
      level: level ?? this.level,
      isActive: isActive ?? this.isActive,
    );
  }
}
