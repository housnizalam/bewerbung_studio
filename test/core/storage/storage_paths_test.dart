import 'dart:io';

import 'package:bewerbung_studio/core/storage/storage_paths.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;

void main() {
  test('Windows initialization reopens the canonical store in place', () async {
    final workspace = await Directory.systemTemp.createTemp('studio_storage_');
    addTearDown(() => workspace.delete(recursive: true));
    final appData = p.join(workspace.path, 'Synthetic Roaming');
    final canonical = StoragePaths(
      Directory(
        p.join(appData, 'com.bewerbungstudio', 'bewerbung_studio', 'storage'),
      ),
    );
    await canonical.createDirectories();
    final contents = {
      canonical.profileFile: '{"skills":[]}',
      canonical.applicationFile: '{"coverLetter":"Synthetic"}',
      canonical.settingsFile: '{"language":"en"}',
      File(p.join(canonical.profileMediaDirectory.path, 'photo.png')): 'photo',
      File(p.join(canonical.projectsMediaDirectory.path, 'project.png')):
          'project',
      File(p.join(canonical.certificatesDirectory.path, 'certificate.pdf')):
          'certificate',
    };
    for (final entry in contents.entries) {
      await entry.key.writeAsString(entry.value);
    }

    final brandingPath = p.join(appData, 'Housni Zalam', 'Bewerbung Studio');
    await Directory(brandingPath).create(recursive: true);
    final first = await StoragePaths.initialize(
      environment: {'APPDATA': appData},
    );
    final second = await StoragePaths.initialize(
      environment: {'APPDATA': appData},
    );
    expect(first.rootDirectory.path, canonical.rootDirectory.path);
    expect(second.rootDirectory.path, canonical.rootDirectory.path);
    for (final entry in contents.entries) {
      expect(await entry.key.readAsString(), entry.value);
    }
    expect(await Directory(brandingPath).list().isEmpty, isTrue);
  }, skip: !Platform.isWindows);

  test('Windows rejects missing or relative AppData', () async {
    for (final environment in <Map<String, String>>[
      {},
      {'APPDATA': 'relative'},
    ]) {
      await expectLater(
        StoragePaths.initialize(environment: environment),
        throwsStateError,
      );
    }
  }, skip: !Platform.isWindows);
}
