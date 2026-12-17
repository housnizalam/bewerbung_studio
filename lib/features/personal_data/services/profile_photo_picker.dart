import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:file_selector/file_selector.dart';

// ==================================================
// SECTION: Selected Profile Photo
// ==================================================

class SelectedProfilePhoto {
  final Uint8List bytes;
  final String fileName;

  const SelectedProfilePhoto({required this.bytes, required this.fileName});
}

// ==================================================
// SECTION: Photo Size Exception
// ==================================================

class PhotoTooLargeException implements Exception {
  const PhotoTooLargeException();
}

// ==================================================
// SECTION: Profile Photo Picker
// ==================================================

class ProfilePhotoPicker {
  static const int maxFileSize = 20 * 1024 * 1024;

  const ProfilePhotoPicker();

  // ==================================================
  // SECTION: Select Image
  // ==================================================

  Future<SelectedProfilePhoto?> pick() async {
    const imageTypes = XTypeGroup(
      label: 'Images',
      extensions: ['jpg', 'jpeg', 'png'],
    );

    final file = await openFile(acceptedTypeGroups: [imageTypes]);

    if (file == null) return null;

    if (await file.length() > maxFileSize) {
      throw const PhotoTooLargeException();
    }

    final bytes = await file.readAsBytes();

    if (bytes.length > maxFileSize) {
      throw const PhotoTooLargeException();
    }

    // SECTION: Validate Image Content

    final codec = await ui.instantiateImageCodec(bytes);

    try {
      final frame = await codec.getNextFrame();

      frame.image.dispose();
    } finally {
      codec.dispose();
    }

    return SelectedProfilePhoto(bytes: bytes, fileName: file.name);
  }
}
