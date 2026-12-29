import 'dart:io';

import 'json_storage_service.dart';

// SECTION: Serialize read-modify-write operations across letter and design editors.
class ApplicationStorageService {
  final File file;
  final JsonStorageService json;
  ApplicationStorageService(this.file, this.json);
  Future<void> _queue = Future.value();
  Future<Map<String, dynamic>> _read() async {
    final data = await json.read(file) ?? {'schemaVersion': 1};
    if (data['schemaVersion'] != 1) {
      throw const FormatException('Unknown application schema');
    }
    return data;
  }

  Future<Object?> read(String section) async {
    await _queue;
    return (await _read())[section];
  }

  Future<void> write(String section, Object value) =>
      writeSections({section: value});

  Future<void> writeSections(Map<String, Object> values) {
    final operation = _queue.then((_) async {
      final data = await _read();
      data.addAll(values);
      await json.write(file, data);
    });
    _queue = operation.catchError((Object _) {});
    return operation;
  }
}
