import 'dart:io';
import 'dart:typed_data';

import 'package:path/path.dart' as p;

import '../../../core/storage/storage_paths.dart';

// ==================================================
// SECTION: Profile Photo Service
// ==================================================

class ProfilePhotoService {
  final StoragePaths storagePaths;

  const ProfilePhotoService({required this.storagePaths});

  // ==================================================
  // SECTION: Supported Image Formats
  // ==================================================

  static const supportedExtensions = ['.jpg', '.jpeg', '.png'];

  // ==================================================
  // SECTION: Save Profile Photo
  // ==================================================

  Future<String> savePhoto({
    required Uint8List bytes,
    required String fileName,
  }) async {
    final extension = p.extension(fileName).toLowerCase();

    if (!supportedExtensions.contains(extension)) {
      throw const FormatException('Unsupported image format.');
    }

    if (bytes.isEmpty) {
      throw const FormatException('The image file is empty.');
    }

    final profileDirectory = storagePaths.profileMediaDirectory;

    await profileDirectory.create(recursive: true);

    // SECTION: Create Unique Photo Directory

    final photoDirectory = await profileDirectory.createTemp('photo_');

    final photoFile = File(p.join(photoDirectory.path, 'profile$extension'));

    try {
      await photoFile.writeAsBytes(bytes, flush: true);

      return p
          .relative(photoFile.path, from: storagePaths.rootDirectory.path)
          .replaceAll('\\', '/');
    } catch (_) {
      await photoDirectory.delete(recursive: true);
      rethrow;
    }
  }

  // ==================================================
  // SECTION: Resolve Photo Path
  // ==================================================

  File resolvePhoto(String relativePath) {
    if (relativePath.trim().isEmpty || p.isAbsolute(relativePath)) {
      throw const FormatException('Invalid profile photo path.');
    }

    final photoPath = p.normalize(
      p.join(storagePaths.rootDirectory.path, relativePath),
    );

    if (!p.isWithin(storagePaths.profileMediaDirectory.path, photoPath)) {
      throw const FormatException(
        'Photo path is outside the profile directory.',
      );
    }

    return File(photoPath);
  }

  // ==================================================
  // SECTION: Delete Profile Photo
  // ==================================================

  Future<void> deletePhoto(String relativePath) async {
    if (relativePath.isEmpty) return;

    final photoFile = resolvePhoto(relativePath);

    if (await photoFile.exists()) {
      await photoFile.delete();
    }

    final parentDirectory = photoFile.parent;

    final isManagedDirectory =
        p.equals(
          parentDirectory.parent.path,
          storagePaths.profileMediaDirectory.path,
        ) &&
        p.basename(parentDirectory.path).startsWith('photo_');

    if (isManagedDirectory &&
        await parentDirectory.exists() &&
        await parentDirectory.list().isEmpty) {
      await parentDirectory.delete();
    }
  }
}
