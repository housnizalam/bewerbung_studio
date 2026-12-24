import 'package:bewerbung_studio/core/providers/storage_providers.dart';
import 'package:bewerbung_studio/features/certificates/models/certificate.dart';
import 'package:bewerbung_studio/features/certificates/repositories/certificates_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/certificates_state.dart';
import '../services/certificate_files.dart';

// SECTION: Certificates Repository Provider

final certificateFilesProvider = Provider(
  (ref) => CertificateFiles(ref.watch(storagePathsProvider)),
);
final certificatesRepositoryProvider = Provider<CertificatesRepository>((ref) {
  return CertificatesRepository(
    profileStorage: ref.watch(profileStorageProvider),
  );
});

// SECTION: Certificates State Provider

final certificatesProvider =
    AsyncNotifierProvider<CertificatesNotifier, CertificatesState>(
      CertificatesNotifier.new,
    );

// SECTION: Certificates Notifier

class CertificatesNotifier extends AsyncNotifier<CertificatesState> {
  // SECTION: Load Certificates

  @override
  Future<CertificatesState> build() async {
    final repository = ref.watch(certificatesRepositoryProvider);

    final certificates = await repository.load();

    return CertificatesState.initial(certificates);
  }

  // SECTION: Add or update certificate

  void apply(Certificate item) {
    final current = _requireEditableState();
    final items = [...current.draftCertificates];
    final index = items.indexWhere((e) => e.id == item.id);
    if (index < 0) {
      items.add(item);
    } else {
      items[index] = item;
    }
    state = AsyncData(current.copyWith(draftCertificates: items));
  }

  // SECTION: Delete Certificate
  void deleteCertificate(String id) {
    final current = _requireEditableState();
    final index = _findCertificateIndex(current, id);

    final certificates = [...current.draftCertificates];

    certificates.removeAt(index);

    state = AsyncData(current.copyWith(draftCertificates: certificates));
  }

  // SECTION: Toggle Active State

  void toggleCertificate(String id) {
    final current = _requireEditableState();
    final index = _findCertificateIndex(current, id);

    final certificates = [...current.draftCertificates];
    final certificate = certificates[index];

    certificates[index] = certificate.copyWith(isActive: !certificate.isActive);

    state = AsyncData(current.copyWith(draftCertificates: certificates));
  }

  // SECTION: Reorder Certificates

  void reorderCertificates(int oldIndex, int newIndex) {
    final current = _requireEditableState();
    final certificates = [...current.draftCertificates];

    if (oldIndex < 0 ||
        oldIndex >= certificates.length ||
        newIndex < 0 ||
        newIndex > certificates.length) {
      throw RangeError('Invalid certificate position.');
    }

    // Adjust index for Flutter ReorderableListView.

    if (newIndex > oldIndex) {
      newIndex--;
    }

    final certificate = certificates.removeAt(oldIndex);

    certificates.insert(newIndex, certificate);

    state = AsyncData(current.copyWith(draftCertificates: certificates));
  }

  // SECTION: Save Certificates

  Future<void> save() async {
    final current = _requireEditableState();

    if (!current.hasUnsavedChanges) return;

    state = AsyncData(current.copyWith(isSaving: true));

    try {
      final repository = ref.read(certificatesRepositoryProvider);

      final files = ref.read(certificateFilesProvider);
      final saved = await files.persist(
        current.draftCertificates,
        repository.save,
      );
      state = AsyncData(CertificatesState.initial(saved));
      await files.removeUnused(current.savedCertificates, saved);
    } catch (_) {
      // Preserve the draft when saving fails.

      state = AsyncData(current.copyWith(isSaving: false));

      rethrow;
    }
  }

  // SECTION: Discard Unsaved Changes

  void discardChanges() {
    final current = _requireEditableState();

    state = AsyncData(CertificatesState.initial(current.savedCertificates));
  }

  // SECTION: Editable State Guard

  CertificatesState _requireEditableState() {
    final current = state.asData?.value;

    if (current == null || current.isSaving) {
      throw StateError('Certificates are not ready for editing.');
    }

    return current;
  }

  // SECTION: Find Certificate

  int _findCertificateIndex(CertificatesState current, String id) {
    final index = current.draftCertificates.indexWhere(
      (certificate) => certificate.id == id,
    );

    if (index == -1) {
      throw StateError('Certificate not found: $id');
    }

    return index;
  }
}
