import '../../../core/storage/profile_storage_service.dart';
import '../models/certificate.dart';

// SECTION: Certificates Repository

class CertificatesRepository {
  final ProfileStorageService profileStorage;

  static const String sectionName = 'certificates';

  const CertificatesRepository({required this.profileStorage});

  // SECTION: Load Certificates

  Future<List<Certificate>> load() async {
    final certificates = await profileStorage.readSection(sectionName);

    if (certificates == null) {
      return [];
    }

    if (certificates is! List) {
      throw const FormatException('Invalid certificates structure.');
    }

    final result = <Certificate>[];

    for (final item in certificates) {
      if (item is! Map<String, dynamic>) {
        throw const FormatException('Invalid certificate entry.');
      }

      result.add(Certificate.fromJson(item));
    }

    return result;
  }

  // SECTION: Save Certificates

  Future<void> save(List<Certificate> certificates) {
    final json = certificates
        .map((certificate) => certificate.toJson())
        .toList();

    return profileStorage.writeSection(section: sectionName, value: json);
  }
}
