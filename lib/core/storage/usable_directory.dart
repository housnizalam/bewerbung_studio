import 'dart:io';

Future<String?> usableDirectory(String? path) async {
  if (path == null || path.isEmpty) return null;
  try {
    final directory = Directory(path);
    await directory.list().take(1).drain<void>();
    return directory.path;
  } on FileSystemException {
    return null;
  } on ArgumentError {
    return null;
  }
}
