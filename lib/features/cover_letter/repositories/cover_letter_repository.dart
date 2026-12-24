import 'package:image/image.dart' as img;

import 'dart:io';

import 'package:path/path.dart' as p;

import '../../../core/storage/json_storage_service.dart';
import '../../../core/storage/profile_storage_service.dart';
import '../models/cover_letter.dart';

// SECTION: Application text and independent signature storage
class CoverLetterRepository {
  final ProfileStorageService profile;
  final JsonStorageService json;
  CoverLetterRepository(this.profile, this.json);
  File get _application => profile.storagePaths.applicationFile;
  Directory get _media => profile.storagePaths.profileMediaDirectory;

  Future<Map<String, dynamic>> _read() async {
    final data = await json.read(_application) ?? {'schemaVersion': 1};
    if (data['schemaVersion'] != 1) {
      throw const FormatException('Unknown application schema');
    }
    return data;
  }

  Future<String> loadText() async =>
      (await _read())['coverLetter'] as String? ?? '';
  Future<void> saveText(String text) async {
    final data = await _read();
    data['coverLetter'] = text;
    await json.write(_application, data);
  }

  Directory _folder(String key) {
    if (!RegExp(r'^signature_[a-zA-Z0-9_-]+$').hasMatch(key)) {
      throw const FormatException('Invalid signature path');
    }
    return Directory(p.join(_media.path, key));
  }

  Future<LetterSignature?> loadSignature() async {
    final data =
        await profile.readSection('signature') as Map<String, dynamic>?;
    if (data == null) return null;
    final name = data['name'] as String;
    final key = data['directory'] as String?;
    if (key == null) return LetterSignature(name: name);
    final threshold = (data['threshold'] as int).clamp(
      LetterSignature.minThreshold,
      LetterSignature.maxThreshold,
    );
    try {
      final dir = _folder(key);
      final original = await File(p.join(dir.path, 'original')).readAsBytes();
      final png = await File(p.join(dir.path, 'signature.png')).readAsBytes();
      if (original.isEmpty || !img.PngDecoder().isValidFile(png)) {
        throw const FormatException('Invalid signature image');
      }
      return LetterSignature(
        name: name,
        directory: key,
        threshold: threshold,
        original: original,
        png: png,
      );
    } on FileSystemException {
      return LetterSignature(name: name, directory: key);
    } on FormatException {
      return LetterSignature(name: name, directory: key);
    }
  }

  Future<LetterSignature> saveSignature(
    LetterSignature previous,
    LetterSignature value,
  ) async {
    if (value.missing || (value.original == null) != (value.png == null)) {
      throw const SignatureUnavailable();
    }
    Directory? created;
    String? key;
    try {
      if (value.png != null) {
        if (identical(value.png, previous.png) && previous.directory != null) {
          key = previous.directory;
        } else {
          await _media.create(recursive: true);
          created = await _media.createTemp('signature_');
          key = p.basename(created.path);
          await File(p.join(created.path, 'original'))
              .writeAsBytes(value.original!, flush: true);
          await File(p.join(created.path, 'signature.png'))
              .writeAsBytes(value.png!, flush: true);
        }
      }
      await profile.writeSection(
        section: 'signature',
        value: {
          'name': value.name,
          'threshold': value.threshold,
          'directory': key,
        },
      );
    } catch (_) {
      if (created != null) await _cleanup(created);
      rethrow;
    }
    final old = previous.directory;
    if (old != null && old != key) {
      try {
        await _cleanup(_folder(old));
      } on FormatException {
        // Never touch paths outside the managed directory.
      }
    }
    return LetterSignature(
      name: value.name,
      threshold: value.threshold,
      original: value.original,
      png: value.png,
      directory: key,
    );
  }

  Future<void> _cleanup(Directory dir) async {
    try {
      for (final name in ['original', 'signature.png']) {
        final file = File(p.join(dir.path, name));
        if (await file.exists()) await file.delete();
      }
      await dir.delete();
    } on FileSystemException {
      // Cleanup failure must not undo committed metadata.
    }
  }
}
