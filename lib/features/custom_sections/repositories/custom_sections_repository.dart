import '../../../core/storage/profile_storage_service.dart';
import '../models/custom_section.dart';

// SECTION: Custom Sections Repository

class CustomSectionsRepository {
  final ProfileStorageService profileStorage;

  static const String sectionName = 'customSections';

  const CustomSectionsRepository({required this.profileStorage});

  // SECTION: Load Custom Sections

  Future<List<CustomSection>> load() async {
    final customSections = await profileStorage.readSection(sectionName);

    if (customSections == null) {
      return [];
    }

    if (customSections is! List) {
      throw const FormatException('Invalid customSections structure.');
    }

    final result = <CustomSection>[];

    for (final item in customSections) {
      if (item is! Map<String, dynamic>) {
        throw const FormatException('Invalid customSection entry.');
      }

      result.add(CustomSection.fromJson(item));
    }

    return result;
  }

  // SECTION: Save Custom Sections

  Future<void> save(List<CustomSection> customSections) {
    final json = customSections
        .map((customSection) => customSection.toJson())
        .toList();

    return profileStorage.writeSection(section: sectionName, value: json);
  }
}
