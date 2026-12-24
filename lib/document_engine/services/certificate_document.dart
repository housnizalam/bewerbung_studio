import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:path/path.dart' as p;
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

// SECTION: Certificate validation and A4 image layout
class CertificateReadException implements Exception {
  final String title;
  const CertificateReadException(this.title);
}

class CertificateDocument {
  static Future<int> pageCount(Uint8List bytes) async {
    final count = await Printing.raster(bytes, dpi: 10).length;
    if (count == 0) throw const FormatException('Empty PDF');
    return count;
  }

  static Future<({Uint8List bytes, int pages})> prepare(
    String filename,
    Uint8List bytes,
  ) async {
    final extension = p.extension(filename).toLowerCase();
    bool starts(List<int> header) =>
        bytes.length >= header.length &&
        header.asMap().entries.every((e) => bytes[e.key] == e.value);
    if (extension == '.pdf') {
      if (!starts('%PDF-'.codeUnits)) {
        throw const FormatException('Invalid PDF');
      }
      return (bytes: bytes, pages: await pageCount(bytes));
    }
    if (!(extension == '.png' && starts([137, 80, 78, 71, 13, 10, 26, 10]) ||
        (extension == '.jpg' || extension == '.jpeg') &&
            starts([255, 216, 255]))) {
      throw const FormatException('Invalid image');
    }
    final codec = await ui.instantiateImageCodec(bytes);
    try {
      (await codec.getNextFrame()).image.dispose();
    } finally {
      codec.dispose();
    }
    final image = pw.MemoryImage(bytes);
    final document = pw.Document();
    document.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        margin: pw.EdgeInsets.zero,
        build: (_) => pw.Center(
          child: pw.Image(
            image,
            width: PdfPageFormat.a4.width,
            height: PdfPageFormat.a4.height,
            fit: pw.BoxFit.contain,
          ),
        ),
      ),
    );
    return (bytes: await document.save(), pages: 1);
  }
}
