// ==================================================
// SECTION: Skill Category Model
// ==================================================

/// Optional grouping for skills. The order is defined by the list position.
class SkillCategory {
  final String id;
  final String name;

  const SkillCategory({required this.id, required this.name});

  // ==================================================
  // SECTION: JSON Deserialization
  // ==================================================

  factory SkillCategory.fromJson(Map<String, dynamic> json) {
    final id = json['id'];
    final name = json['name'];

    if (id is! String || id.trim().isEmpty) {
      throw const FormatException('Invalid skill category id.');
    }

    if (name is! String || name.trim().isEmpty) {
      throw const FormatException('Invalid skill category name.');
    }

    return SkillCategory(id: id, name: name.trim());
  }

  // ==================================================
  // SECTION: JSON Serialization
  // ==================================================

  Map<String, dynamic> toJson() {
    return {'id': id, 'name': name};
  }

  // ==================================================
  // SECTION: Immutable Updates
  // ==================================================

  SkillCategory copyWith({String? name}) {
    return SkillCategory(id: id, name: name ?? this.name);
  }
}
