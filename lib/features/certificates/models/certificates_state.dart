import 'package:bewerbung_studio/features/certificates/models/certificate.dart';

// SECTION: Certificates State

class CertificatesState {
  final List<Certificate> savedCertificates;
  final List<Certificate> draftCertificates;
  final bool isSaving;

  CertificatesState({
    required List<Certificate> savedCertificates,
    required List<Certificate> draftCertificates,
    this.isSaving = false,
  }) : savedCertificates = List.unmodifiable(savedCertificates),
       draftCertificates = List.unmodifiable(draftCertificates);

  // SECTION: Initial State

  factory CertificatesState.initial(List<Certificate> certificates) {
    return CertificatesState(
      savedCertificates: certificates,
      draftCertificates: certificates,
    );
  }

  // SECTION: Computed Properties

  bool get hasUnsavedChanges {
    if (savedCertificates.length != draftCertificates.length) {
      return true;
    }

    for (var i = 0; i < savedCertificates.length; i++) {
      final saved = savedCertificates[i];
      final draft = draftCertificates[i];

      if (saved.id != draft.id ||
          saved.title != draft.title ||
          saved.issuer != draft.issuer ||
          saved.issueDate != draft.issueDate ||
          saved.fileKey != draft.fileKey ||
          saved.filename != draft.filename ||
          saved.isActive != draft.isActive) {
        return true;
      }
    }

    return false;
  }

  int get totalCount => draftCertificates.length;

  int get activeCount =>
      draftCertificates.where((certificate) => certificate.isActive).length;

  int get inactiveCount => totalCount - activeCount;

  List<Certificate> get activeSavedCertificates => List.unmodifiable(
    savedCertificates.where((certificate) => certificate.isActive),
  );

  // SECTION: Immutable Updates

  CertificatesState copyWith({
    List<Certificate>? savedCertificates,
    List<Certificate>? draftCertificates,
    bool? isSaving,
  }) {
    return CertificatesState(
      savedCertificates: savedCertificates ?? this.savedCertificates,
      draftCertificates: draftCertificates ?? this.draftCertificates,
      isSaving: isSaving ?? this.isSaving,
    );
  }
}
