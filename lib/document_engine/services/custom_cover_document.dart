import 'dart:typed_data';

import 'package:path/path.dart' as p;
import 'package:pdf/pdf.dart';
import 'package:printing/printing.dart';

import 'certificate_document.dart';

enum CoverError implements Exception { unreadable, pageCount, pageSize }

// SECTION: Validate the rendered PDF page without rasterizing the exported file.
abstract final class CustomCoverDocument {
  static void validatePage(int width, int height) {
    final a4 = PdfPageFormat.a4;
    if ((width - a4.width).abs() > 2 || (height - a4.height).abs() > 2) {
      throw CoverError.pageSize;
    }
  }

  static Future<Uint8List> prepare(String filename, Uint8List bytes) async {
    try {
      if (p.extension(filename).toLowerCase() != '.pdf') {
        return (await CertificateDocument.prepare(filename, bytes)).bytes;
      }
      if (bytes.length < 5 || String.fromCharCodes(bytes.take(5)) != '%PDF-') {
        throw CoverError.unreadable;
      }
      // 72 dpi gives points, with integer rounding on Windows.
      var count = 0;
      await for (final page in Printing.raster(
        bytes,
        pages: const [0, 1],
        dpi: 72,
      )) {
        if (++count > 1) throw CoverError.pageCount;
        validatePage(page.width, page.height);
      }
      if (count != 1) throw CoverError.unreadable;
      return bytes;
    } on CoverError {
      rethrow;
    } catch (_) {
      throw CoverError.unreadable;
    }
  }
}
