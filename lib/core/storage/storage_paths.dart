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

  static Future<StoragePaths> initialize({
    Map<String, String>? environment,
  }) async {
    final String rootPath;
    if (Platform.isWindows) {
      final appData = (environment ?? Platform.environment)['APPDATA'];
      if (appData == null || appData.trim().isEmpty || !p.isAbsolute(appData)) {
        throw StateError('Windows APPDATA must be an absolute directory.');
      }

      // Keep the original data location independent of executable metadata.
      rootPath = p.join(
        appData,
        'com.bewerbungstudio',
        'bewerbung_studio',
        'storage',
      );
    } else {
      final supportDirectory = await getApplicationSupportDirectory();
      rootPath = p.join(supportDirectory.path, 'storage');
    }

    final storage = StoragePaths(Directory(rootPath));

    final rollback = storage.restoreRollbackDirectory;
    if (!await storage.rootDirectory.exists() && await rollback.exists()) {
      await rollback.rename(storage.rootDirectory.path);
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
