import 'dart:io';
import 'dart:typed_data';

import 'package:path/path.dart' as p;

import '../../../core/storage/storage_paths.dart';

// ==================================================
// SECTION: Project Image Service
// ==================================================

class ProjectImageService {
  final StoragePaths storagePaths;

  const ProjectImageService({required this.storagePaths});

  // ==================================================
  // SECTION: Supported Image Formats
  // ==================================================

  static const supportedExtensions = ['.jpg', '.jpeg', '.png'];

  // ==================================================
  // SECTION: Save Project Image
  // ==================================================

  Future<String> saveImage({
    required Uint8List bytes,
    required String fileName,
  }) async {
    final extension = p.extension(fileName).toLowerCase();

    if (!supportedExtensions.contains(extension)) {
      throw const FormatException('Unsupported project image format.');
    }

    if (bytes.isEmpty) {
      throw const FormatException('The project image file is empty.');
    }

    final projectsDirectory = storagePaths.projectsMediaDirectory;

    await projectsDirectory.create(recursive: true);

    // SECTION: Create Unique Image Directory

    final imageDirectory = await projectsDirectory.createTemp('image_');

    final imageFile = File(p.join(imageDirectory.path, 'project$extension'));

    try {
      await imageFile.writeAsBytes(bytes, flush: true);

      return p
          .relative(imageFile.path, from: storagePaths.rootDirectory.path)
          .replaceAll('\\', '/');
    } catch (_) {
      await imageDirectory.delete(recursive: true);

      rethrow;
    }
  }

  // ==================================================
  // SECTION: Resolve Project Image Path
  // ==================================================

  File resolveImage(String relativePath) {
    // Only accept canonical, application-managed relative paths.
    final managedPathPattern = RegExp(
      r'^media/projects/image_[a-zA-Z0-9_-]+/project\.(jpg|jpeg|png)$',
    );

    if (!managedPathPattern.hasMatch(relativePath)) {
      throw const FormatException('Invalid project image path.');
    }

    final imagePath = p.normalize(
      p.join(storagePaths.rootDirectory.path, relativePath),
    );

    if (!p.isWithin(storagePaths.projectsMediaDirectory.path, imagePath)) {
      throw const FormatException(
        'Image path is outside the projects directory.',
      );
    }

    final imageFile = File(imagePath);

    _validateManagedLocation(imageFile);

    return imageFile;
  }

  // ==================================================
  // SECTION: Managed Location Validation
  // ==================================================

  void _validateManagedLocation(File imageFile) {
    final managedDirectories = [
      storagePaths.mediaDirectory,
      storagePaths.projectsMediaDirectory,
      imageFile.parent,
    ];

    for (final directory in managedDirectories) {
      final type = FileSystemEntity.typeSync(
        directory.path,
        followLinks: false,
      );

      if (type != FileSystemEntityType.directory &&
          type != FileSystemEntityType.notFound) {
        throw const FormatException('Invalid managed image directory.');
      }
    }

    final fileType = FileSystemEntity.typeSync(
      imageFile.path,
      followLinks: false,
    );

    if (fileType != FileSystemEntityType.file &&
        fileType != FileSystemEntityType.notFound) {
      throw const FormatException('Invalid managed image file.');
    }
  }

  // ==================================================
  // SECTION: Read Project Image
  // ==================================================

  Future<Uint8List> readImage(String relativePath) async {
    final imageFile = resolveImage(relativePath);

    return imageFile.readAsBytes();
  }

  // ==================================================
  // SECTION: Delete Project Image
  // ==================================================

  Future<void> deleteImage(String relativePath) async {
    if (relativePath.isEmpty) return;

    final imageFile = resolveImage(relativePath);

    if (await imageFile.exists()) {
      await imageFile.delete();
    }

    final parentDirectory = imageFile.parent;

    // Remove only an empty directory belonging to this image.

    if (await parentDirectory.exists() &&
        await parentDirectory.list().isEmpty) {
      await parentDirectory.delete();
    }
  }
}
