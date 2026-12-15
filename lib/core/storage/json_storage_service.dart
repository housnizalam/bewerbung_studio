import 'dart:convert';
import 'dart:io';

import 'package:path/path.dart' as p;

// ==================================================
// SECTION: JSON Storage Service
// ==================================================

class JsonStorageService {
  const JsonStorageService();

  // ==================================================
  // SECTION: Read JSON
  // ==================================================

  Future<Map<String, dynamic>?> read(File file) async {
    if (!await file.exists()) {
      return null;
    }

    final content = await file.readAsString(encoding: utf8);

    final decoded = jsonDecode(content);

    if (decoded is! Map<String, dynamic>) {
      throw const FormatException('Expected a JSON object.');
    }

    return decoded;
  }

  // ==================================================
  // SECTION: Write JSON
  // ==================================================

  Future<void> write(File file, Map<String, dynamic> data) async {
    await file.parent.create(recursive: true);

    final content = const JsonEncoder.withIndent('  ').convert(data);

    // ==================================================
    // SECTION: Safe File Replacement
    // ==================================================

    final tempDirectory = await file.parent.createTemp('.json_write_');

    final tempFile = File(p.join(tempDirectory.path, 'data.tmp'));

    try {
      await tempFile.writeAsString(content, encoding: utf8, flush: true);

      await tempFile.rename(file.path);
    } finally {
      if (await tempDirectory.exists()) {
        await tempDirectory.delete(recursive: true);
      }
    }
  }
}
