import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../storage/json_storage_service.dart';
import '../storage/storage_paths.dart';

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
