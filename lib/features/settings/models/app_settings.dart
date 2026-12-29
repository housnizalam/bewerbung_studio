class AppSettings {
  final String languageCode;
  final String? pdfExportDirectory;
  final DateTime? lastBackupAt;

  const AppSettings({
    this.languageCode = 'de',
    this.pdfExportDirectory,
    this.lastBackupAt,
  }) : assert(languageCode == 'de' || languageCode == 'en');

  factory AppSettings.fromJson(Map<String, dynamic> json) {
    final languageCode = json['languageCode'] ?? 'de';
    if (languageCode != 'de' && languageCode != 'en') {
      throw const FormatException('Unsupported application language.');
    }
    final timestamp = json['lastBackupAt'] as String?;
    return AppSettings(
      languageCode: languageCode as String,
      pdfExportDirectory: json['pdfExportDirectory'] as String?,
      lastBackupAt: timestamp == null ? null : DateTime.parse(timestamp),
    );
  }

  Map<String, dynamic> toJson() => {
    'languageCode': languageCode,
    if (pdfExportDirectory != null) 'pdfExportDirectory': pdfExportDirectory,
    if (lastBackupAt != null)
      'lastBackupAt': lastBackupAt!.toUtc().toIso8601String(),
  };

  AppSettings copyWith({
    String? languageCode,
    String? pdfExportDirectory,
    bool resetExportDirectory = false,
    DateTime? lastBackupAt,
  }) => AppSettings(
    languageCode: languageCode ?? this.languageCode,
    pdfExportDirectory: resetExportDirectory
        ? null
        : pdfExportDirectory ?? this.pdfExportDirectory,
    lastBackupAt: lastBackupAt ?? this.lastBackupAt,
  );
}
