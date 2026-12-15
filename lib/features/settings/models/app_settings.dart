// ==================================================
// SECTION: Application Settings Model
// ==================================================

class AppSettings {
  final String languageCode;

  const AppSettings({this.languageCode = 'de'})
    : assert(languageCode == 'de' || languageCode == 'en');

  // ==================================================
  // SECTION: JSON Deserialization
  // ==================================================

  factory AppSettings.fromJson(Map<String, dynamic> json) {
    final languageCode = json['languageCode'] ?? 'de';

    if (languageCode != 'de' && languageCode != 'en') {
      throw const FormatException('Unsupported application language.');
    }

    return AppSettings(languageCode: languageCode as String);
  }

  // ==================================================
  // SECTION: JSON Serialization
  // ==================================================

  Map<String, dynamic> toJson() {
    return {'languageCode': languageCode};
  }

  // ==================================================
  // SECTION: Immutable Update
  // ==================================================

  AppSettings copyWith({String? languageCode}) {
    return AppSettings(languageCode: languageCode ?? this.languageCode);
  }
}
