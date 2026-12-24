import '../storage/application_storage_service.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../storage/json_storage_service.dart';
import '../storage/storage_paths.dart';
import '../storage/profile_storage_service.dart';

// ==================================================
// SECTION: Storage Paths Provider
// ==================================================

final storagePathsProvider = Provider<StoragePaths>((ref) {
  throw StateError('StoragePaths has not been initialized.');
});

// ==================================================
// SECTION: JSON Storage Service Provider
// ==================================================

final jsonStorageProvider = Provider<JsonStorageService>((ref) {
  return const JsonStorageService();
});

// ==================================================
// SECTION: Shared Profile Storage Provider
// ==================================================

final profileStorageProvider = Provider<ProfileStorageService>((ref) {
  return ProfileStorageService(
    storagePaths: ref.watch(storagePathsProvider),
    jsonStorage: ref.watch(jsonStorageProvider),
  );
});

final applicationStorageProvider = Provider(
  (ref) => ApplicationStorageService(
    ref.watch(storagePathsProvider).applicationFile,
    ref.watch(jsonStorageProvider),
  ),
);
