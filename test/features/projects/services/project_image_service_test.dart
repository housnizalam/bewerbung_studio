import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;

import 'package:bewerbung_studio/core/storage/storage_paths.dart';
import 'package:bewerbung_studio/features/projects/services/project_image_service.dart';

// ==================================================
// SECTION: Project Image Service Tests
// ==================================================

void main() {
  late Directory tempDirectory;
  late StoragePaths storagePaths;
  late ProjectImageService service;

  final bytes = Uint8List.fromList([1, 2, 3, 4, 5]);

  // ==================================================
  // SECTION: Test Environment
  // ==================================================

  setUp(() async {
    tempDirectory = await Directory.systemTemp.createTemp(
      'project_image_service_test_',
    );

    storagePaths = StoragePaths(tempDirectory);

    await storagePaths.createDirectories();

    service = ProjectImageService(storagePaths: storagePaths);
  });

  tearDown(() async {
    await tempDirectory.delete(recursive: true);
  });

  // ==================================================
  // SECTION: Save JPG Image
  // ==================================================

  test('Saves an image and returns a relative path', () async {
    final relativePath = await service.saveImage(
      bytes: bytes,
      fileName: 'example.jpg',
    );

    expect(p.isAbsolute(relativePath), isFalse);

    expect(relativePath.startsWith('media/projects/image_'), isTrue);

    expect(relativePath.endsWith('/project.jpg'), isTrue);

    final imageFile = service.resolveImage(relativePath);

    expect(await imageFile.exists(), isTrue);
    expect(await imageFile.readAsBytes(), equals(bytes));
  });

  // ==================================================
  // SECTION: PNG Format
  // ==================================================

  test('Supports PNG files with uppercase extensions', () async {
    final path = await service.saveImage(
      bytes: bytes,
      fileName: 'Screenshot.PNG',
    );

    expect(path.endsWith('/project.png'), isTrue);

    expect(await service.resolveImage(path).exists(), isTrue);
  });

  // ==================================================
  // SECTION: JPEG Format
  // ==================================================

  test('Supports JPEG files', () async {
    final path = await service.saveImage(
      bytes: bytes,
      fileName: 'example.jpeg',
    );

    expect(path.endsWith('/project.jpeg'), isTrue);

    expect(await service.resolveImage(path).exists(), isTrue);
  });

  // ==================================================
  // SECTION: Unsupported Format Validation
  // ==================================================

  test('Rejects unsupported image formats', () async {
    await expectLater(
      service.saveImage(bytes: bytes, fileName: 'document.pdf'),
      throwsA(isA<FormatException>()),
    );

    expect(await storagePaths.projectsMediaDirectory.list().isEmpty, isTrue);
  });

  // ==================================================
  // SECTION: Empty Image Validation
  // ==================================================

  test('Rejects empty image files', () async {
    await expectLater(
      service.saveImage(bytes: Uint8List(0), fileName: 'example.jpg'),
      throwsA(isA<FormatException>()),
    );

    expect(await storagePaths.projectsMediaDirectory.list().isEmpty, isTrue);
  });

  // ==================================================
  // SECTION: Unique Image Storage
  // ==================================================

  test('Stores new images without overwriting existing images', () async {
    final firstPath = await service.saveImage(
      bytes: bytes,
      fileName: 'example.jpg',
    );

    final secondBytes = Uint8List.fromList([6, 7, 8]);

    final secondPath = await service.saveImage(
      bytes: secondBytes,
      fileName: 'example.jpg',
    );

    expect(firstPath, isNot(secondPath));

    expect(await service.readImage(firstPath), equals(bytes));

    expect(await service.readImage(secondPath), equals(secondBytes));
  });

  // ==================================================
  // SECTION: Read Image
  // ==================================================

  test('Reads a stored project image', () async {
    final path = await service.saveImage(bytes: bytes, fileName: 'example.png');

    final restored = await service.readImage(path);

    expect(restored, equals(bytes));
  });

  // ==================================================
  // SECTION: Invalid Path Validation
  // ==================================================

  test('Rejects invalid and external image paths', () {
    final invalidPaths = [
      '',
      '../outside.jpg',
      'media/profile/profile.jpg',
      'media/projects/../../data/profile.json',
      'media/projects/image_test/../project.jpg',
      'media/projects/unmanaged/project.jpg',
      'media/projects/image_test/document.pdf',
      'media/projects/image_test/custom.jpg',
      '/outside/project.jpg',
      r'C:\outside\project.jpg',
      p.join(tempDirectory.path, 'project.jpg'),
    ];

    for (final path in invalidPaths) {
      expect(
        () => service.resolveImage(path),
        throwsA(isA<FormatException>()),
        reason: 'Path must be rejected: $path',
      );
    }
  });

  // ==================================================
  // SECTION: Delete Project Image
  // ==================================================

  test('Deletes an image and its empty managed directory', () async {
    final path = await service.saveImage(bytes: bytes, fileName: 'example.jpg');

    final imageFile = service.resolveImage(path);
    final imageDirectory = imageFile.parent;

    expect(await imageFile.exists(), isTrue);
    expect(await imageDirectory.exists(), isTrue);

    await service.deleteImage(path);

    expect(await imageFile.exists(), isFalse);
    expect(await imageDirectory.exists(), isFalse);

    expect(await storagePaths.projectsMediaDirectory.exists(), isTrue);
  });

  // ==================================================
  // SECTION: Preserve Unrelated Files
  // ==================================================

  test('Preserves other files when deleting an image', () async {
    final firstPath = await service.saveImage(
      bytes: bytes,
      fileName: 'example.jpg',
    );

    final secondPath = await service.saveImage(
      bytes: bytes,
      fileName: 'example.png',
    );

    final firstFile = service.resolveImage(firstPath);

    final unrelatedFile = File(p.join(firstFile.parent.path, 'notes.txt'));

    await unrelatedFile.writeAsString('Keep this file');

    await service.deleteImage(firstPath);

    expect(await firstFile.exists(), isFalse);
    expect(await unrelatedFile.exists(), isTrue);

    expect(await service.resolveImage(secondPath).exists(), isTrue);
  });

  // ==================================================
  // SECTION: Empty Path Deletion
  // ==================================================

  test('Supports deleting an empty image reference', () async {
    await service.deleteImage('');

    expect(await storagePaths.projectsMediaDirectory.exists(), isTrue);
  });

  // ==================================================
  // SECTION: Repeated Deletion
  // ==================================================

  test('Supports deleting an already removed image', () async {
    final path = await service.saveImage(bytes: bytes, fileName: 'example.jpg');

    await service.deleteImage(path);

    await service.deleteImage(path);

    expect(await service.resolveImage(path).exists(), isFalse);
  });
}
