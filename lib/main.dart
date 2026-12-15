import 'package:flutter/material.dart';

import 'app/app.dart';
import 'core/storage/storage_paths.dart';

// ==================================================
// SECTION: Application Entry Point
// ==================================================

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // ==================================================
  // SECTION: Storage Initialization
  // ==================================================

  final storage = await StoragePaths.initialize();

  debugPrint('Storage directory: ${storage.rootDirectory.path}');

  // ==================================================
  // SECTION: Start Application
  // ==================================================

  runApp(const BewerbungStudioApp());
}
