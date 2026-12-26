import 'dart:typed_data';

// SECTION: Template, accent and cover are independent application preferences.
enum CoverMode { none, template, custom }

enum DocumentColorRole { primary, secondary, coverText, headingText, bodyText }

class CustomCover {
  final String filename;
  final String? key;
  final Uint8List? pending;
  const CustomCover({required this.filename, this.key, this.pending});
}

class DocumentDesign {
  static const classicId = 'classic';
  static const classicColor = 0xff17465b;
  final String templateId;
  final int primary;
  final CoverMode mode;
  final CustomCover? cover;
  final Map<String, Map<DocumentColorRole, int>> templateColors;
  const DocumentDesign({
    this.templateId = classicId,
    this.primary = classicColor,
    this.mode = CoverMode.none,
    this.cover,
    this.templateColors = const {},
  });
  DocumentDesign copyWith({
    String? templateId,
    int? primary,
    CoverMode? mode,
    CustomCover? cover,
    bool remove = false,
    Map<String, Map<DocumentColorRole, int>>? templateColors,
  }) => DocumentDesign(
    templateId: templateId ?? this.templateId,
    primary: primary ?? this.primary,
    mode: mode ?? this.mode,
    cover: remove ? null : cover ?? this.cover,
    templateColors: templateColors ?? this.templateColors,
  );
  int? colorOverride(DocumentColorRole role) =>
      templateColors[templateId]?[role];

  DocumentDesign withColor(DocumentColorRole role, int value) {
    final color = value | 0xff000000;
    if (role == DocumentColorRole.primary) return copyWith(primary: color);
    return copyWith(
      templateColors: Map.unmodifiable({
        ...templateColors,
        templateId: Map<DocumentColorRole, int>.unmodifiable({
          ...?templateColors[templateId],
          role: color,
        }),
      }),
    );
  }

  DocumentDesign resetPalette(int defaultPrimary) {
    final remaining = {...templateColors}..remove(templateId);
    return copyWith(
      primary: defaultPrimary,
      templateColors: Map.unmodifiable(remaining),
    );
  }

  bool _sameColors(DocumentDesign other) =>
      templateColors.length == other.templateColors.length &&
      templateColors.entries.every((entry) {
        final values = other.templateColors[entry.key];
        return values != null &&
            values.length == entry.value.length &&
            entry.value.entries.every(
              (color) => values[color.key] == color.value,
            );
      });

  bool matches(DocumentDesign other) =>
      templateId == other.templateId &&
      primary == other.primary &&
      mode == other.mode &&
      cover == other.cover &&
      _sameColors(other);

  factory DocumentDesign.fromJson(Map<String, dynamic> data) {
    final key = data['coverKey'] as String?;
    final savedColors = data['colors'];
    final colors = <String, Map<DocumentColorRole, int>>{};
    if (savedColors is Map<String, dynamic>) {
      for (final entry in savedColors.entries) {
        final raw = entry.value;
        if (raw is! Map<String, dynamic>) continue;
        final palette = <DocumentColorRole, int>{
          for (final role in DocumentColorRole.values)
            if (role != DocumentColorRole.primary && raw[role.name] is int)
              role: (raw[role.name] as int) | 0xff000000,
        };
        if (palette.isNotEmpty) colors[entry.key] = Map.unmodifiable(palette);
      }
    }
    return DocumentDesign(
      templateId: data['template'] as String,
      primary: (data['primary'] as int) | 0xff000000,
      mode: CoverMode.values.byName(data['coverMode'] as String),
      templateColors: Map.unmodifiable(colors),
      cover: key == null
          ? null
          : CustomCover(filename: data['filename'] as String, key: key),
    );
  }
  Map<String, dynamic> toJson() => {
    'template': templateId,
    'primary': primary,
    'coverMode': mode.name,
    'coverKey': cover?.key,
    'filename': cover?.filename,
    if (templateColors.isNotEmpty)
      'colors': {
        for (final entry in templateColors.entries)
          entry.key: {
            for (final color in entry.value.entries)
              color.key.name: color.value,
          },
      },
  };
}

class DesignState {
  final DocumentDesign saved, draft;
  final bool saving;
  const DesignState(this.saved, this.draft, {this.saving = false});
  bool get dirty => !draft.matches(saved);
  bool get valid => draft.mode != CoverMode.custom || draft.cover != null;
}
