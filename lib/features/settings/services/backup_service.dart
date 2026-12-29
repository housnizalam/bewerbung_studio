import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:path/path.dart' as p;

import '../../../core/storage/storage_paths.dart';
import '../../../document_engine/templates/template_registry.dart';
import '../../certificates/models/certificate.dart';
import '../../custom_sections/models/custom_section.dart';
import '../../design/models/document_design.dart';
import '../../education/models/education_entry.dart';
import '../../languages/models/language.dart';
import '../../personal_data/models/personal_data.dart';
import '../../projects/models/project_entry.dart';
import '../../skills/models/skill.dart';
import '../../skills/models/skill_category.dart';
import '../../work_experience/models/work_experience.dart';
import '../models/app_settings.dart';

class PreparedBackup {
  final Map<String, Uint8List> _files;
  final AppSettings settings;

  const PreparedBackup._(this._files, this.settings);
}

class BackupService {
  static const _manifest = 'manifest.json';
  static const _format = 'bewerbung-studio';
  static const _profile = 'data/profile.json';
  static const _application = 'data/application.json';
  static const _settings = 'data/settings.json';
  static const _dataFiles = [_profile, _application, _settings];
  static const _maxBytes = 512 * 1024 * 1024;
  static const _maxEntries = 20000;

  final StoragePaths storage;

  const BackupService(this.storage);

  static String filename(DateTime timestamp) {
    final date = timestamp.toLocal().toIso8601String();
    return 'BewerbungStudio_Backup_${date.substring(0, 10)}_${date.substring(11, 19).replaceAll(':', '')}.zip';
  }

  Future<void> create(
    File destination,
    DateTime timestamp, {
    bool recordTimestamp = true,
  }) async {
    final root = await storage.rootDirectory.resolveSymbolicLinks();
    final parent = await destination.parent.resolveSymbolicLinks();
    final target = p.join(parent, p.basename(destination.path));
    if (p.equals(root, target) || p.isWithin(root, target)) {
      throw const FileSystemException('Backup destination is inside storage.');
    }

    final files = <String, Uint8List>{};
    var size = 0;
    Future<void> collect(String path, {bool optional = false}) async {
      final file = _file(storage.rootDirectory, path);
      if (optional && !await file.exists()) {
        files[path] = _encode({'schemaVersion': 1});
        return;
      }
      final resolved = await file.resolveSymbolicLinks();
      if (!p.isWithin(root, resolved)) {
        throw const FormatException('Asset is outside storage.');
      }
      size += await file.length();
      if (size > _maxBytes) throw const FormatException('Backup is too large.');
      files[path] = await file.readAsBytes();
    }

    for (final path in _dataFiles) {
      await collect(path, optional: true);
    }
    for (final path in _assetPaths(files)) {
      await collect(path);
    }
    _validateFiles(files);
    if (recordTimestamp) {
      files[_settings] = _encode({
        ..._schema(files[_settings]),
        'lastBackupAt': timestamp.toUtc().toIso8601String(),
      });
    }
    final manifest = _encode({
      'format': _format,
      'version': 1,
      'createdAt': timestamp.toUtc().toIso8601String(),
      'files': files.map((name, bytes) => MapEntry(name, bytes.length)),
    });
    final archive = Archive()..addFile(ArchiveFile.bytes(_manifest, manifest));
    for (final entry in files.entries) {
      archive.addFile(ArchiveFile.bytes(entry.key, entry.value));
    }
    final temporary = await destination.parent.createTemp('.backup_');
    try {
      final file = File(p.join(temporary.path, 'backup.zip'));
      await file.writeAsBytes(ZipEncoder().encodeBytes(archive), flush: true);
      await file.rename(target);
    } finally {
      await _cleanUp(temporary);
    }
  }

  Future<PreparedBackup> prepare(File source) async {
    if (await source.length() > _maxBytes) {
      throw const FormatException('Backup is too large.');
    }

    var size = 0;
    final names = <String>{};
    final archive = ZipDecoder().decodeBytes(
      await source.readAsBytes(),
      verify: true,
      callback: (entry) {
        _validatePath(entry.name);
        size += entry.size;
        if (!entry.isFile ||
            entry.isSymbolicLink ||
            !names.add(entry.name.toLowerCase()) ||
            names.length > _maxEntries ||
            entry.size < 0 ||
            size > _maxBytes) {
          throw const FormatException('Unsafe ZIP entry.');
        }
      },
    );
    final files = <String, Uint8List>{};
    for (final entry in archive) {
      final bytes = entry.content;
      if (bytes.length != entry.size || getCrc32(bytes) != entry.crc32) {
        throw const FormatException('Damaged ZIP entry.');
      }
      files[entry.name] = bytes;
    }

    final manifest = _decode(files.remove(_manifest));
    if (manifest['format'] != _format ||
        manifest['version'] != 1 ||
        DateTime.tryParse(manifest['createdAt'] as String? ?? '') == null) {
      throw const FormatException('Unsupported backup manifest.');
    }
    final listed = manifest['files'] as Map<String, dynamic>;
    if (listed.length != files.length ||
        files.entries.any((entry) => listed[entry.key] != entry.value.length)) {
      throw const FormatException('Backup files do not match manifest.');
    }
    return PreparedBackup._(files, _validateFiles(files));
  }

  Future<File> restore(PreparedBackup backup) async {
    final live = storage.rootDirectory.absolute;
    final previous = storage.restoreRollbackDirectory;
    if (await previous.exists()) {
      throw const FileSystemException('A restore rollback directory exists.');
    }
    final staging = await live.parent.createTemp('.restore_stage_');
    try {
      await StoragePaths(staging).createDirectories();
      for (final entry in backup._files.entries) {
        final file = _file(staging, entry.key);
        await file.parent.create(recursive: true);
        await file.writeAsBytes(entry.value, flush: true);
      }
      final safetyRoot = Directory(p.join(live.parent.path, 'safety_backups'));
      await safetyRoot.create(recursive: true);
      final safetyFolder = await safetyRoot.createTemp('restore_');
      final now = DateTime.now();
      final safety = File(p.join(safetyFolder.path, filename(now)));
      await create(safety, now, recordTimestamp: false);

      await renameDirectory(live, previous.path);
      try {
        await renameDirectory(staging, live.path);
      } catch (_) {
        await renameDirectory(previous, live.path);
        rethrow;
      }
      await _cleanUp(previous);
      return safety;
    } finally {
      await _cleanUp(staging);
    }
  }

  Future<Directory> renameDirectory(Directory directory, String target) =>
      directory.rename(target);

  static Future<void> _cleanUp(Directory directory) async {
    try {
      if (await directory.exists()) await directory.delete(recursive: true);
    } on FileSystemException {
      // Preserve recoverable leftovers if the OS still has files open.
    }
  }

  static AppSettings _validateFiles(Map<String, Uint8List> files) {
    final required = {..._dataFiles, ..._assetPaths(files)};
    if (files.length != required.length ||
        required.any((name) => !files.containsKey(name)) ||
        files.length >= _maxEntries ||
        files.values.fold(0, (total, bytes) => total + bytes.length) >
            _maxBytes) {
      throw const FormatException('Missing or unexpected backup files.');
    }
    return AppSettings.fromJson(_schema(files[_settings]));
  }

  static Set<String> _assetPaths(Map<String, Uint8List> files) {
    final profile = _schema(files[_profile]);
    final application = _schema(files[_application]);
    final assets = <String>{};
    void asset(String path, String prefix) {
      _validatePath(path);
      if (!path.startsWith(prefix)) {
        throw const FormatException('Invalid asset location.');
      }
      assets.add(path);
    }

    final personal = profile['personalData'] as Map<String, dynamic>?;
    if (personal != null) {
      final photo = PersonalData.fromJson(personal).photoPath;
      if (photo.isNotEmpty) asset(photo, 'media/profile/');
    }
    final sectionReaders = <String, Object Function(Map<String, dynamic>)>{
      'skills': Skill.fromJson,
      'skillCategories': SkillCategory.fromJson,
      'languages': Language.fromJson,
      'workExperience': WorkExperience.fromJson,
      'education': EducationEntry.fromJson,
      'projects': ProjectEntry.fromJson,
      'certificates': Certificate.fromJson,
      'customSections': CustomSection.fromJson,
    };
    for (final entry in sectionReaders.entries) {
      final items = profile[entry.key] as List<dynamic>? ?? const [];
      for (final item in items) {
        final object = entry.value(item as Map<String, dynamic>);
        if (object is ProjectEntry && object.imagePath.isNotEmpty) {
          final path = object.imagePath;
          _requirePattern(
            path,
            r'^media/projects/image_[a-zA-Z0-9_-]+/project\.(jpg|jpeg|png)$',
          );
          asset(path, 'media/projects/');
        }
        if (object is Certificate) {
          final key = object.fileKey;
          _requirePattern(key, r'^[a-f0-9]{32}\.(pdf|jpg|jpeg|png)$');
          asset('media/certificates/$key', 'media/certificates/');
        }
      }
    }

    final signature = profile['signature'] as Map<String, dynamic>?;
    if (signature != null) {
      final directory = signature['directory'] as String?;
      if (signature['name'] is! String ||
          (directory != null && signature['threshold'] is! int)) {
        throw const FormatException('Invalid signature metadata.');
      }
      if (directory != null) {
        _requirePattern(directory, r'^signature_[a-zA-Z0-9_-]+$');
        for (final name in ['original', 'signature.png']) {
          asset('media/profile/$directory/$name', 'media/profile/');
        }
      }
    }

    if (application['coverLetter'] != null &&
        application['coverLetter'] is! String) {
      throw const FormatException('Invalid cover letter.');
    }
    if (application['companyName'] != null &&
        application['companyName'] is! String) {
      throw const FormatException('Invalid company name.');
    }
    final design = application['design'] as Map<String, dynamic>?;
    if (design != null) {
      final saved = DocumentDesign.fromJson(design);
      TemplateRegistry.resolve(saved.templateId);
      final cover = saved.cover;
      if (saved.mode == CoverMode.custom && cover == null) {
        throw const FormatException('Missing custom cover reference.');
      }
      if (cover != null) {
        _requirePattern(cover.key!, r'^cover_[a-zA-Z0-9_-]+$');
        asset('media/covers/${cover.key}/source', 'media/covers/');
      }
    }
    return assets;
  }

  static void _requirePattern(String value, String pattern) {
    if (!RegExp(pattern).hasMatch(value)) {
      throw const FormatException('Invalid asset key.');
    }
  }

  static void _validatePath(String name) {
    for (final part in name.split('/')) {
      if (!RegExp(r'^[A-Za-z0-9_.-]+$').hasMatch(part) ||
          part.endsWith('.') ||
          RegExp(
            r'^(CON|PRN|AUX|NUL|COM[0-9]|LPT[0-9])(?:\.|$)',
            caseSensitive: false,
          ).hasMatch(part)) {
        throw const FormatException('Unsafe backup path.');
      }
    }
  }

  static File _file(Directory directory, String path) =>
      File(p.joinAll([directory.path, ...path.split('/')]));

  static Uint8List _encode(Map<String, dynamic> json) =>
      Uint8List.fromList(utf8.encode(jsonEncode(json)));

  static Map<String, dynamic> _decode(Uint8List? bytes) {
    if (bytes == null) throw const FormatException('Missing backup metadata.');
    return jsonDecode(utf8.decode(bytes)) as Map<String, dynamic>;
  }

  static Map<String, dynamic> _schema(Uint8List? bytes) {
    final data = _decode(bytes);
    if (data['schemaVersion'] != 1) {
      throw const FormatException('Unsupported storage schema.');
    }
    return data;
  }
}
