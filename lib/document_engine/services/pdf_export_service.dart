import 'dart:typed_data';

import 'package:file_selector/file_selector.dart';

// ==================================================
// SECTION: PDF Export Service
// ==================================================

class PdfExportService {
  // ==================================================
  // SECTION: Save PDF to Local File
  // ==================================================

  Future<String?> savePdf({
    required Uint8List bytes,
    String suggestedName = 'Bewerbung.pdf',
  }) async {
    const pdfType = XTypeGroup(label: 'PDF', extensions: ['pdf']);

    final location = await getSaveLocation(
      suggestedName: suggestedName,
      acceptedTypeGroups: [pdfType],
    );

    // User canceled the save dialog.
    if (location == null) {
      return null;
    }

    final filePath = location.path.toLowerCase().endsWith('.pdf')
        ? location.path
        : '${location.path}.pdf';

    final file = XFile.fromData(
      bytes,
      mimeType: 'application/pdf',
      name: suggestedName,
    );

    await file.saveTo(filePath);

    return filePath;
  }
}
