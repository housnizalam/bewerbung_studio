import 'dart:typed_data';

// SECTION: Certificate metadata and pending import
class Certificate {
  final String id, fileKey, filename, title, issuer;
  final DateTime? issueDate;
  final bool isActive;
  final Uint8List? pendingBytes;

  const Certificate({
    required this.id,
    required this.fileKey,
    required this.filename,
    this.title = '',
    this.issuer = '',
    this.issueDate,
    this.isActive = true,
    this.pendingBytes,
  });
  String get displayTitle => title.trim().isEmpty ? filename : title.trim();

  factory Certificate.fromJson(Map<String, dynamic> json) => Certificate(
    id: json['id'] as String,
    fileKey: json['fileKey'] as String,
    filename: json['filename'] as String,
    title: json['title'] as String? ?? '',
    issuer: json['issuer'] as String? ?? '',
    issueDate: DateTime.tryParse(json['issueDate'] as String? ?? ''),
    isActive: json['isActive'] as bool? ?? true,
  );
  Map<String, dynamic> toJson() => {
    'id': id,
    'fileKey': fileKey,
    'filename': filename,
    'title': title,
    'issuer': issuer,
    'issueDate': issueDate?.toIso8601String(),
    'isActive': isActive,
  };
  Certificate copyWith({bool? isActive, bool persisted = false}) => Certificate(
    id: id,
    fileKey: fileKey,
    filename: filename,
    title: title,
    issuer: issuer,
    issueDate: issueDate,
    isActive: isActive ?? this.isActive,
    pendingBytes: persisted ? null : pendingBytes,
  );
}
