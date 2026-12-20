import '../../../core/storage/profile_storage_service.dart';
import '../models/language.dart';

// ==================================================
// SECTION: Languages Repository
// ==================================================

class LanguagesRepository {
  final ProfileStorageService profileStorage;

  static const String sectionName = 'languages';

  const LanguagesRepository({required this.profileStorage});

  // ==================================================
  // SECTION: Load Languages
  // ==================================================

  Future<List<Language>> load() async {
    final languages = await profileStorage.readSection(sectionName);

    if (languages == null) {
      return [];
    }

    if (languages is! List) {
      throw const FormatException('Invalid languages structure.');
    }

    final result = <Language>[];

    for (final item in languages) {
      if (item is! Map<String, dynamic>) {
        throw const FormatException('Invalid language entry.');
      }

      result.add(Language.fromJson(item));
    }

    return result;
  }

  // ==================================================
  // SECTION: Save Languages
  // ==================================================

  Future<void> save(List<Language> languages) {
    final json = languages.map((language) => language.toJson()).toList();

    return profileStorage.writeSection(section: sectionName, value: json);
  }
}
