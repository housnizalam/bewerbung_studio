// SECTION: Plain text section
class CustomSection {
  final String id;
  final String title;
  final String text;
  final bool isActive;
  const CustomSection({
    required this.id,
    required this.title,
    this.text = '',
    this.isActive = true,
  });

  factory CustomSection.fromJson(Map<String, dynamic> json) {
    final title = (json['title'] as String).trim();
    if (title.isEmpty) {
      throw const FormatException('Missing section title');
    }
    return CustomSection(
      id: json['id'] as String,
      title: title,
      text: json['text'] as String? ?? '',
      isActive: json['isActive'] as bool? ?? true,
    );
  }
  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'text': text,
    'isActive': isActive,
  };
  CustomSection copyWith({String? title, String? text, bool? isActive}) =>
      CustomSection(
        id: id,
        title: title ?? this.title,
        text: text ?? this.text,
        isActive: isActive ?? this.isActive,
      );
}
