import 'dart:typed_data';

// SECTION: Template, accent and cover are independent application preferences.
enum CoverMode { none, template, custom }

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
  const DocumentDesign({
    this.templateId = classicId,
    this.primary = classicColor,
    this.mode = CoverMode.none,
    this.cover,
  });
  DocumentDesign copyWith({
    String? templateId,
    int? primary,
    CoverMode? mode,
    CustomCover? cover,
    bool remove = false,
  }) => DocumentDesign(
    templateId: templateId ?? this.templateId,
    primary: primary ?? this.primary,
    mode: mode ?? this.mode,
    cover: remove ? null : cover ?? this.cover,
  );
  bool matches(DocumentDesign other) =>
      templateId == other.templateId &&
      primary == other.primary &&
      mode == other.mode &&
      cover == other.cover;

  factory DocumentDesign.fromJson(Map<String, dynamic> data) {
    final key = data['coverKey'] as String?;
    return DocumentDesign(
      templateId: data['template'] as String,
      primary: (data['primary'] as int) | 0xff000000,
      mode: CoverMode.values.byName(data['coverMode'] as String),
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
  };
}

class DesignState {
  final DocumentDesign saved, draft;
  final bool saving;
  const DesignState(this.saved, this.draft, {this.saving = false});
  bool get dirty => !draft.matches(saved);
  bool get valid => draft.mode != CoverMode.custom || draft.cover != null;
}
