// ==================================================
// SECTION: Skill Model
// ==================================================

class Skill {
  final String id;
  final String name;
  final bool isActive;

  const Skill({required this.id, required this.name, this.isActive = true});

  // ==================================================
  // SECTION: JSON Deserialization
  // ==================================================

  factory Skill.fromJson(Map<String, dynamic> json) {
    return Skill(
      id: json['id'] as String,
      name: json['name'] as String,
      isActive: json['isActive'] as bool? ?? true,
    );
  }

  // ==================================================
  // SECTION: JSON Serialization
  // ==================================================

  Map<String, dynamic> toJson() {
    return {'id': id, 'name': name, 'isActive': isActive};
  }

  // ==================================================
  // SECTION: Immutable Updates
  // ==================================================

  Skill copyWith({String? name, bool? isActive}) {
    return Skill(
      id: id,
      name: name ?? this.name,
      isActive: isActive ?? this.isActive,
    );
  }
}
