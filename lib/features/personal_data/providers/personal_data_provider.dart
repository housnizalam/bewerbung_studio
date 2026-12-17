import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers/storage_providers.dart';
import '../models/personal_data.dart';
import '../repositories/personal_data_repository.dart';
import '../services/profile_photo_service.dart';

// ==================================================
// SECTION: Personal Data Repository Provider
// ==================================================

final personalDataRepositoryProvider = Provider<PersonalDataRepository>((ref) {
  return PersonalDataRepository(
    storagePaths: ref.watch(storagePathsProvider),
    jsonStorage: ref.watch(jsonStorageProvider),
  );
});

// ==================================================
// SECTION: Profile Photo Service Provider
// ==================================================

final profilePhotoServiceProvider = Provider<ProfilePhotoService>((ref) {
  return ProfilePhotoService(storagePaths: ref.watch(storagePathsProvider));
});

// ==================================================
// SECTION: Personal Data State Provider
// ==================================================

final personalDataProvider =
    AsyncNotifierProvider<PersonalDataNotifier, PersonalData>(
      PersonalDataNotifier.new,
    );

// ==================================================
// SECTION: Personal Data Notifier
// ==================================================

class PersonalDataNotifier extends AsyncNotifier<PersonalData> {
  bool _isSaving = false;

  // ==================================================
  // SECTION: Load Personal Data
  // ==================================================

  @override
  Future<PersonalData> build() {
    final repository = ref.watch(personalDataRepositoryProvider);

    return repository.load();
  }

  // ==================================================
  // SECTION: Save Personal Data
  // ==================================================

  Future<void> save(PersonalData personalData) async {
    if (_isSaving || state is! AsyncData<PersonalData>) {
      throw StateError('Personal data is not ready for saving.');
    }

    _isSaving = true;

    try {
      final repository = ref.read(personalDataRepositoryProvider);

      await repository.save(personalData);

      state = AsyncData(personalData);
    } finally {
      _isSaving = false;
    }
  }
}
