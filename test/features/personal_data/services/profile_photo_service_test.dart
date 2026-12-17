import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';

import 'package:bewerbung_studio/core/storage/storage_paths.dart';
import 'package:bewerbung_studio/features/personal_data/services/profile_photo_service.dart';

// ==================================================
// SECTION: Profile Photo Service Tests
// ==================================================

void main() {
  late Directory tempDirectory;
  late StoragePaths storagePaths;
  late ProfilePhotoService service;

  final testBytes = Uint8List.fromList([1, 2, 3, 4, 5]);

  // ==================================================
  // SECTION: Test Environment
  // ==================================================

  setUp(() async {
    tempDirectory = await Directory.systemTemp.createTemp(
      'profile_photo_test_',
    );

    storagePaths = StoragePaths(tempDirectory);

    await storagePaths.createDirectories();

    service = ProfilePhotoService(storagePaths: storagePaths);
  });

  tearDown(() async {
    await tempDirectory.delete(recursive: true);
  });

  // ==================================================
  // SECTION: Save Photo Test
  // ==================================================

  test('Saves photo bytes using a relative path', () async {
    final relativePath = await service.savePhoto(
      bytes: testBytes,
      fileName: 'photo.jpg',
    );

    final file = service.resolvePhoto(relativePath);

    expect(relativePath.startsWith('media/profile/'), isTrue);

    expect(await file.exists(), isTrue);

    expect(await file.readAsBytes(), equals(testBytes));
  });

  // ==================================================
  // SECTION: Unique Photo Test
  // ==================================================

  test('Does not overwrite an existing photo', () async {
    final firstPath = await service.savePhoto(
      bytes: testBytes,
      fileName: 'photo.jpg',
    );

    final secondPath = await service.savePhoto(
      bytes: testBytes,
      fileName: 'photo.jpg',
    );

    expect(firstPath, isNot(secondPath));

    expect(await service.resolvePhoto(firstPath).exists(), isTrue);

    expect(await service.resolvePhoto(secondPath).exists(), isTrue);
  });

  // ==================================================
  // SECTION: Unsupported Format Test
  // ==================================================

  test('Rejects unsupported file extensions', () async {
    await expectLater(
      service.savePhoto(bytes: testBytes, fileName: 'document.pdf'),
      throwsA(isA<FormatException>()),
    );
  });

  // ==================================================
  // SECTION: Empty Image Test
  // ==================================================

  test('Rejects empty image files', () async {
    await expectLater(
      service.savePhoto(bytes: Uint8List(0), fileName: 'photo.png'),
      throwsA(isA<FormatException>()),
    );
  });

  // ==================================================
  // SECTION: Delete Photo Test
  // ==================================================

  test('Deletes a saved profile photo', () async {
    final path = await service.savePhoto(
      bytes: testBytes,
      fileName: 'photo.png',
    );

    await service.deletePhoto(path);

    expect(await service.resolvePhoto(path).exists(), isFalse);
  });

  // ==================================================
  // SECTION: Path Security Test
  // ==================================================

  test('Rejects paths outside the profile directory', () {
    expect(
      () => service.resolvePhoto('data/profile.json'),
      throwsA(isA<FormatException>()),
    );

    expect(
      () => service.resolvePhoto('media/profile/../../data/profile.json'),
      throwsA(isA<FormatException>()),
    );
  });
}
