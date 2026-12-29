import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

// ==================================================
// SECTION: Application Storage Paths
// ==================================================

class StoragePaths {
  final Directory rootDirectory;

  const StoragePaths(this.rootDirectory);

  // ==================================================
  // SECTION: Storage Initialization
  // ==================================================

  static Future<StoragePaths> initialize() async {
    final supportDirectory = await getApplicationSupportDirectory();

    final rootDirectory = Directory(p.join(supportDirectory.path, 'storage'));

    final storage = StoragePaths(rootDirectory);

    final rollback = storage.restoreRollbackDirectory;
    if (!await rootDirectory.exists() && await rollback.exists()) {
      await rollback.rename(rootDirectory.path);
    }
    await storage.createDirectories();

    return storage;
  }

  // ==================================================
  // SECTION: Data Directories
  // ==================================================

  Directory get restoreRollbackDirectory =>
      Directory('${rootDirectory.absolute.path}.restore_previous');

  Directory get dataDirectory => Directory(p.join(rootDirectory.path, 'data'));

  Directory get mediaDirectory =>
      Directory(p.join(rootDirectory.path, 'media'));

  Directory get profileMediaDirectory =>
      Directory(p.join(mediaDirectory.path, 'profile'));

  Directory get projectsMediaDirectory =>
      Directory(p.join(mediaDirectory.path, 'projects'));

  Directory get certificatesDirectory =>
      Directory(p.join(mediaDirectory.path, 'certificates'));

  // ==================================================
  // SECTION: JSON Files
  // ==================================================

  File get profileFile => File(p.join(dataDirectory.path, 'profile.json'));

  File get applicationFile =>
      File(p.join(dataDirectory.path, 'application.json'));

  File get settingsFile => File(p.join(dataDirectory.path, 'settings.json'));

  // ==================================================
  // SECTION: Directory Creation
  // ==================================================

  Future<void> createDirectories() async {
    final directories = [
      dataDirectory,
      profileMediaDirectory,
      projectsMediaDirectory,
      certificatesDirectory,
    ];

    for (final directory in directories) {
      await directory.create(recursive: true);
    }
  }
}
