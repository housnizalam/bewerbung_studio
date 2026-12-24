import 'project_image_format.dart';

// ==================================================
// SECTION: Project Entry Model
// ==================================================

class ProjectEntry {
  final String id;
  final String title;
  final String description;
  final String technologies;
  final String projectUrl;

  final String imagePath;
  final ProjectImageFormat imageFormat;

  final bool isActive;

  ProjectEntry({
    required this.id,
    required this.title,
    this.description = '',
    this.technologies = '',
    this.projectUrl = '',
    this.imagePath = '',
    this.imageFormat = ProjectImageFormat.landscape,
    this.isActive = true,
  }) {
    if (title.trim().isEmpty) {
      throw ArgumentError('Project title must not be empty.');
    }
  }

  // ==================================================
  // SECTION: Image Availability
  // ==================================================

  bool get hasImage => imagePath.trim().isNotEmpty;

  // ==================================================
  // SECTION: JSON Deserialization
  // ==================================================

  factory ProjectEntry.fromJson(Map<String, dynamic> json) {
    try {
      final format = json['imageFormat'] as String?;

      return ProjectEntry(
        id: json['id'] as String,

        title: json['title'] as String,

        description: json['description'] as String? ?? '',

        technologies: json['technologies'] as String? ?? '',

        projectUrl: json['projectUrl'] as String? ?? '',

        imagePath: json['imagePath'] as String? ?? '',

        imageFormat: format == null
            ? ProjectImageFormat.landscape
            : ProjectImageFormat.values.byName(format),

        isActive: json['isActive'] as bool? ?? true,
      );
    } on ArgumentError catch (error) {
      throw FormatException('Invalid project entry: ${error.message}');
    } on TypeError {
      throw const FormatException('Invalid project data types.');
    }
  }

  // ==================================================
  // SECTION: JSON Serialization
  // ==================================================

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'technologies': technologies,
      'projectUrl': projectUrl,
      'imagePath': imagePath,
      'imageFormat': imageFormat.name,
      'isActive': isActive,
    };
  }

  // ==================================================
  // SECTION: Immutable Update
  // ==================================================

  ProjectEntry copyWith({
    String? id,
    String? title,
    String? description,
    String? technologies,
    String? projectUrl,
    String? imagePath,
    ProjectImageFormat? imageFormat,
    bool? isActive,
  }) {
    return ProjectEntry(
      id: id ?? this.id,

      title: title ?? this.title,

      description: description ?? this.description,

      technologies: technologies ?? this.technologies,

      projectUrl: projectUrl ?? this.projectUrl,

      imagePath: imagePath ?? this.imagePath,

      imageFormat: imageFormat ?? this.imageFormat,

      isActive: isActive ?? this.isActive,
    );
  }
}
