import 'dart:io';
import 'dart:typed_data';

import 'package:path/path.dart' as p;

import '../../../core/storage/application_storage_service.dart';
import '../../../core/storage/storage_paths.dart';
import '../../../document_engine/services/custom_cover_document.dart';
import '../models/document_design.dart';

// SECTION: Keep the old source until the new reference has been committed.
class DesignRepository {
  final ApplicationStorageService application;
  final StoragePaths paths;
  DesignRepository(this.application, this.paths);
  Directory get _root => Directory(p.join(paths.mediaDirectory.path, 'covers'));
  File _source(String key) {
    if (!RegExp(r'^cover_[A-Za-z0-9_-]+$').hasMatch(key)) {
      throw CoverError.unreadable;
    }
    return File(p.join(_root.path, key, 'source'));
  }

  Future<DocumentDesign> load() async {
    final data = await application.read('design');
    return data == null
        ? const DocumentDesign()
        : DocumentDesign.fromJson(data as Map<String, dynamic>);
  }

  Future<Uint8List> prepare(CustomCover cover) async {
    try {
      final bytes = cover.pending ?? await _source(cover.key!).readAsBytes();
      return await CustomCoverDocument.prepare(cover.filename, bytes);
    } on FileSystemException {
      throw CoverError.unreadable;
    }
  }

  Future<DocumentDesign> save(
    DocumentDesign saved,
    DocumentDesign draft,
  ) async {
    final cover = draft.cover;
    if (draft.mode == CoverMode.custom && cover == null) {
      throw CoverError.unreadable;
    }
    var result = draft;
    String? created;
    try {
      if (cover?.pending != null) {
        await _root.create(recursive: true);
        final dir = await _root.createTemp('cover_');
        created = p.basename(dir.path);
        await _source(created).writeAsBytes(cover!.pending!, flush: true);
        result = draft.copyWith(
          cover: CustomCover(filename: cover.filename, key: created),
        );
      }
      await application.write('design', result.toJson());
    } catch (_) {
      if (created != null) await _cleanup(created);
      rethrow;
    }
    final old = saved.cover?.key;
    if (old != null && old != result.cover?.key) await _cleanup(old);
    return result;
  }

  Future<void> _cleanup(String key) async {
    try {
      final file = _source(key);
      if (await file.exists()) await file.delete();
      await file.parent.delete();
    } on FileSystemException {
      return;
    } on CoverError {
      return;
    }
  }
}
