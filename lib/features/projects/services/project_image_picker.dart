import 'dart:typed_data';

import 'package:file_selector/file_selector.dart';

import 'project_image_processor.dart';

// ==================================================
// SECTION: Project Image Picker
// ==================================================

class ProjectImagePicker {
  const ProjectImagePicker();

  // ==================================================
  // SECTION: Select Image
  // ==================================================

  Future<Uint8List?> pick() async {
    const imageTypes = XTypeGroup(
      label: 'Images',
      extensions: ['jpg', 'jpeg', 'png'],
    );

    final file = await openFile(acceptedTypeGroups: [imageTypes]);

    if (file == null) return null;

    // SECTION: File Size Validation

    if (await file.length() > ProjectImageProcessor.maxInputBytes) {
      throw const FormatException('The image file is too large.');
    }

    final bytes = await file.readAsBytes();

    if (bytes.length > ProjectImageProcessor.maxInputBytes) {
      throw const FormatException('The image file is too large.');
    }

    return bytes;
  }
}
