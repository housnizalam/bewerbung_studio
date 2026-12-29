import 'dart:io';
import 'dart:typed_data';

import 'package:pdf_combiner/pdf_combiner.dart';
import 'package:pdf_combiner/models/merge_input.dart';

// ==================================================
// SECTION: PDF Merge Service
// ==================================================

class PdfMergeService {
  // ==================================================
  // SECTION: Merge Documents
  // ==================================================

  Future<Uint8List> merge({
    required Uint8List mainDocument,
    required List<Uint8List> attachments,
  }) async {
    if (attachments.isEmpty) {
      return mainDocument;
    }

    // ==================================================
    // SECTION: Prepare Temporary Directory
    // ==================================================

    final tempDirectory = await Directory.systemTemp.createTemp(
      'bewerbung_studio_',
    );

    try {
      final outputPath =
          '${tempDirectory.path}'
          '${Platform.pathSeparator}'
          'merged_document.pdf';

      // ==================================================
      // SECTION: Prepare Merge Inputs
      // ==================================================

      // Feed the native page importer the exact source PDFs. The image
      // certificate conversion, when needed, has already happened upstream.
      final inputs = <MergeInput>[];
      for (final (index, bytes) in [mainDocument, ...attachments].indexed) {
        final file = File(
          '${tempDirectory.path}${Platform.pathSeparator}source_$index.pdf',
        );
        await file.writeAsBytes(bytes);
        inputs.add(MergeInput.path(file.path));
      }

      // ==================================================
      // SECTION: Execute PDF Merge
      // ==================================================

      final resultPath = await PdfCombiner.mergeMultiplePDFs(
        inputs: inputs,
        outputPath: outputPath,
      );

      return await File(resultPath).readAsBytes();
    } finally {
      // Remove temporary files even if merging fails.
      await tempDirectory.delete(recursive: true);
    }
  }
}
