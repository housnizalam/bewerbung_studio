import 'dart:io';
import 'dart:math';
import 'dart:typed_data';

import 'package:path/path.dart' as p;

import '../../../core/storage/storage_paths.dart';
import '../models/certificate.dart';

// SECTION: Managed files
class CertificateFiles {
  final StoragePaths paths;
  CertificateFiles(this.paths);
  static final _random = Random.secure();
  static String newId() => List.generate(
    16,
    (_) => _random.nextInt(256).toRadixString(16).padLeft(2, '0'),
  ).join();

  File _file(String key) {
    if (!RegExp(r'^[a-f0-9]{32}\.(pdf|jpg|jpeg|png)$').hasMatch(key)) {
      throw const FormatException('Invalid certificate key');
    }
    return File(p.join(paths.certificatesDirectory.path, key));
  }

  Future<Uint8List> read(Certificate item) async =>
      item.pendingBytes ?? await _file(item.fileKey).readAsBytes();

  // Write new files before committing metadata. Roll back only our own creations.
  Future<List<Certificate>> persist(
    List<Certificate> items,
    Future<void> Function(List<Certificate>) commit,
  ) async {
    final created = <Certificate>[];
    try {
      final saved = <Certificate>[];
      for (final item in items) {
        final file = _file(item.fileKey);
        final bytes = item.pendingBytes;
        if (bytes != null) {
          await file.create(exclusive: true);
          created.add(item);
          await file.writeAsBytes(bytes, flush: true);
        }
        saved.add(item.copyWith(persisted: true));
      }
      await commit(saved);
      return saved;
    } catch (_) {
      await removeUnused(created, []);
      rethrow;
    }
  }

  Future<void> removeUnused(
    List<Certificate> old,
    List<Certificate> saved,
  ) async {
    final retained = saved.map((e) => e.fileKey).toSet();
    for (final item in old) {
      if (retained.contains(item.fileKey)) continue;
      try {
        await _file(item.fileKey).delete();
      } on FileSystemException {
        // Cleanup is best effort after committing.
        continue;
      } on FormatException {
        continue;
      }
    }
  }
}
