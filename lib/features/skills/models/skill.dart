// ==================================================
// SECTION: Skill Model
// ==================================================

class Skill {
  final String id;
  final String name;
  final bool isActive;

  /// Optional category assignment. Skills without a category stay uncategorized.
  final String? categoryId;

  const Skill({
    required this.id,
    required this.name,
    this.isActive = true,
    this.categoryId,
  });

  // ==================================================
  // SECTION: JSON Deserialization
  // ==================================================

  factory Skill.fromJson(Map<String, dynamic> json) {
    final categoryId = json['categoryId'];

    return Skill(
      id: json['id'] as String,
      name: json['name'] as String,
      isActive: json['isActive'] as bool? ?? true,
      categoryId: categoryId is String && categoryId.trim().isNotEmpty
          ? categoryId
          : null,
    );
  }

  // ==================================================
  // SECTION: JSON Serialization
  // ==================================================

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'isActive': isActive,
      // Uncategorized skills keep the legacy JSON shape.
      if (categoryId != null) 'categoryId': categoryId,
    };
  }

  // ==================================================
  // SECTION: Immutable Updates
  // ==================================================

  Skill copyWith({String? name, bool? isActive}) {
    return Skill(
      id: id,
      name: name ?? this.name,
      isActive: isActive ?? this.isActive,
      categoryId: categoryId,
    );
  }

  // ==================================================
  // SECTION: Category Assignment
  // ==================================================

  /// Assigns the skill to a category; null removes the assignment.
  Skill withCategory(String? categoryId) {
    return Skill(
      id: id,
      name: name,
      isActive: isActive,
      categoryId: categoryId,
    );
  }
}
