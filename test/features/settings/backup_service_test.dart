import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:bewerbung_studio/core/storage/json_storage_service.dart';
import 'package:bewerbung_studio/core/storage/storage_paths.dart';
import 'package:bewerbung_studio/features/design/models/document_design.dart';
import 'package:bewerbung_studio/features/settings/models/app_settings.dart';
import 'package:bewerbung_studio/features/settings/repositories/settings_repository.dart';
import 'package:bewerbung_studio/features/settings/services/backup_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:path/path.dart' as p;
import 'package:pdf/widgets.dart' as pw;

class _FailInstall extends BackupService {
  _FailInstall(super.storage);

  @override
  Future<Directory> renameDirectory(Directory directory, String target) {
    if (p.basename(directory.path).startsWith('.restore_stage_')) {
      throw const FileSystemException('Synthetic install failure');
    }
    return super.renameDirectory(directory, target);
  }
}

void main() {
  const json = JsonStorageService();
  late Directory sandbox;
  late StoragePaths source;
  late StoragePaths destination;
  late File backup;
  final timestamp = DateTime.utc(2026, 12, 29, 12, 34, 56);

  File storageFile(StoragePaths storage, String name) =>
      File(p.joinAll([storage.rootDirectory.path, ...name.split('/')]));

  setUp(() async {
    sandbox = await Directory.systemTemp.createTemp('bs_backup_test_');
    source = StoragePaths(
      Directory(p.join(sandbox.path, 'computer A', 'storage')),
    );
    destination = StoragePaths(
      Directory(p.join(sandbox.path, 'computer B', 'storage')),
    );
    await source.createDirectories();
    await destination.createDirectories();
    backup = File(p.join(sandbox.path, 'transfer.zip'));
  });

  tearDown(() => sandbox.delete(recursive: true));

  test(
    'restores saved JSON and every referenced asset into a different root',
    () async {
      const photo = 'media/profile/photo_saved/profile.png';
      const project = 'media/projects/image_saved/project.png';
      const certificateKey = '1234567890abcdef1234567890abcdef.pdf';
      const certificate = 'media/certificates/$certificateKey';
      const cover = 'media/covers/cover_saved/source';
      const signature = 'media/profile/signature_saved';
      const draft = 'media/projects/image_draft/project.png';
      final png = img.encodePng(img.Image(width: 4, height: 4));
      final document = pw.Document()
        ..addPage(pw.Page(build: (_) => pw.Text('Synthetic file')));
      final pdf = await document.save();
      final assets = <String, Uint8List>{
        photo: png,
        project: png,
        certificate: pdf,
        cover: pdf,
        '$signature/original': png,
        '$signature/signature.png': png,
      };
      for (final entry in {...assets, draft: png}.entries) {
        final file = storageFile(source, entry.key);
        await file.parent.create(recursive: true);
        await file.writeAsBytes(entry.value);
      }

      final profile = {
        'schemaVersion': 1,
        'personalData': {'firstName': 'Synthetic', 'photoPath': photo},
        'skills': [
          {'id': 's', 'name': 'Dart', 'isActive': false, 'categoryId': 'cat'},
        ],
        'skillCategories': [
          {'id': 'cat', 'name': 'Sprachen'},
        ],
        'languages': [
          {'id': 'l', 'name': 'Deutsch', 'level': 'b2'},
        ],
        'workExperience': [
          {
            'id': 'w',
            'jobTitle': 'Tester',
            'company': 'Synthetic GmbH',
            'startDate': '2020-01',
          },
        ],
        'education': [
          {
            'id': 'e',
            'title': 'Training',
            'institution': 'Synthetic School',
            'startDate': '2018-01',
          },
        ],
        'projects': [
          {
            'id': 'p',
            'title': 'Synthetic project',
            'imagePath': project,
            'isActive': false,
          },
        ],
        'certificates': [
          {
            'id': 'c',
            'fileKey': certificateKey,
            'filename': 'certificate.pdf',
            'isActive': false,
          },
        ],
        'customSections': [
          {'id': 'x', 'title': 'Other', 'text': 'Synthetic details'},
        ],
        'signature': {
          'name': 'Synthetic Applicant',
          'directory': 'signature_saved',
          'threshold': 160,
        },
      };
      final application = {
        'schemaVersion': 1,
        'coverLetter': 'Saved synthetic cover letter',
        'companyName': 'Synthetic Company',
        'design': const DocumentDesign(
          templateId: 'creative',
          primary: 0xff123456,
          mode: CoverMode.custom,
          cover: CustomCover(filename: 'cover.pdf', key: 'cover_saved'),
          templateColors: {
            'creative': {DocumentColorRole.secondary: 0xff654321},
          },
        ).toJson(),
      };
      await json.write(source.profileFile, profile);
      await json.write(source.applicationFile, application);
      final settingsRepository = SettingsRepository(
        storagePaths: source,
        jsonStorage: json,
      );
      await settingsRepository.save(
        const AppSettings(
          languageCode: 'en',
          pdfExportDirectory: r'Z:\SyntheticExports',
        ),
      );
      final prior = {
        'schemaVersion': 1,
        'personalData': {'firstName': 'Previous'},
      };
      await json.write(destination.profileFile, prior);

      await BackupService(source).create(backup, timestamp);
      final receiving = BackupService(destination);
      final prepared = await receiving.prepare(backup);
      expect(await json.read(destination.profileFile), prior);
      final safety = await receiving.restore(prepared);

      expect(await json.read(destination.profileFile), profile);
      expect(await json.read(destination.applicationFile), application);
      expect(await storageFile(destination, draft).exists(), isFalse);
      for (final entry in assets.entries) {
        expect(
          await storageFile(destination, entry.key).readAsBytes(),
          entry.value,
        );
      }
      final restored = await SettingsRepository(
        storagePaths: destination,
        jsonStorage: json,
      ).load();
      expect(restored.languageCode, 'en');
      expect(restored.pdfExportDirectory, r'Z:\SyntheticExports');
      expect(restored.lastBackupAt, timestamp);

      final recovery = await receiving.prepare(safety);
      await receiving.restore(recovery);
      expect(await json.read(destination.profileFile), prior);
    },
  );

  test('rejects invalid skill categories before creating a backup', () async {
    await json.write(source.profileFile, {
      'schemaVersion': 1,
      'skillCategories': [
        {'id': 'cat'},
      ],
    });

    await expectLater(
      BackupService(source).create(backup, timestamp),
      throwsA(isA<FormatException>()),
    );
  });

  test('restores legacy profiles without skill categories', () async {
    final profile = {
      'schemaVersion': 1,
      'personalData': {'firstName': 'Legacy'},
      'skills': [
        {'id': 's', 'name': 'Dart', 'isActive': true},
        {'id': 't', 'name': 'Git', 'isActive': true, 'categoryId': 'cat-gone'},
      ],
    };
    await json.write(source.profileFile, profile);

    await BackupService(source).create(backup, timestamp);
    final receiving = BackupService(destination);
    await receiving.restore(await receiving.prepare(backup));

    expect(await json.read(destination.profileFile), profile);
  });

  test('rejects invalid archives before any live data changes', () async {
    final original = {
      'schemaVersion': 1,
      'personalData': {'firstName': 'Original'},
    };
    await json.write(destination.profileFile, original);
    await BackupService(source).create(backup, timestamp);
    final validBytes = await backup.readAsBytes();
    final service = BackupService(destination);

    Future<void> rejects(List<int> bytes) async {
      await backup.writeAsBytes(bytes);
      await expectLater(service.prepare(backup), throwsA(anything));
      expect(await json.read(destination.profileFile), original);
    }

    await rejects(validBytes.sublist(0, 20));
    for (final unsafe in [
      '../storage/file',
      '/absolute',
      r'C:\absolute',
      'media/CON.txt',
      'DATA/PROFILE.JSON',
    ]) {
      final archive = ZipDecoder().decodeBytes(validBytes)
        ..addFile(ArchiveFile.string(unsafe, 'unsafe contents'));
      await rejects(ZipEncoder().encodeBytes(archive));
    }
    final incompatible = ZipDecoder().decodeBytes(validBytes);
    final manifest = jsonDecode(
      utf8.decode(incompatible.findFile('manifest.json')!.content),
    ) as Map;
    manifest['version'] = 999;
    incompatible.addFile(
      ArchiveFile.string('manifest.json', jsonEncode(manifest)),
    );
    await rejects(ZipEncoder().encodeBytes(incompatible));

    final missing = ZipDecoder().decodeBytes(validBytes);
    missing.removeFile(missing.findFile('data/profile.json')!);
    await rejects(ZipEncoder().encodeBytes(missing));
  });

  test('failed staging install rolls back original directory and retains safety ZIP', () async {
    final prior = {
      'schemaVersion': 1,
      'personalData': {'firstName': 'Rollback target'},
    };
    await json.write(destination.profileFile, prior);
    final service = _FailInstall(destination);
    await BackupService(source).create(backup, timestamp);
    final prepared = await service.prepare(backup);
    await expectLater(
      service.restore(prepared),
      throwsA(isA<FileSystemException>()),
    );
    expect(await json.read(destination.profileFile), prior);
    expect(await destination.restoreRollbackDirectory.exists(), isFalse);
    final retained =
        await Directory(
              p.join(destination.rootDirectory.parent.path, 'safety_backups'),
            )
            .list(recursive: true)
            .where((entity) => entity is File)
            .cast<File>()
            .single;
    await service.prepare(retained);
  });

  test(
    'legacy language settings load and the default export folder can be reset',
    () async {
      await json.write(source.settingsFile, {
        'schemaVersion': 1,
        'languageCode': 'en',
      });
      final repository = SettingsRepository(
        storagePaths: source,
        jsonStorage: json,
      );
      final legacy = await repository.load();
      expect(legacy.languageCode, 'en');
      expect(legacy.pdfExportDirectory, isNull);
      await repository.save(legacy.copyWith(pdfExportDirectory: sandbox.path));
      expect((await repository.load()).pdfExportDirectory, sandbox.path);
      await repository.save(
        (await repository.load()).copyWith(resetExportDirectory: true),
      );
      expect((await repository.load()).pdfExportDirectory, isNull);
      expect(
        BackupService.filename(timestamp.toLocal()),
        matches(r'^BewerbungStudio_Backup_\d{4}-\d{2}-\d{2}_\d{6}\.zip$'),
      );
    },
  );
}
