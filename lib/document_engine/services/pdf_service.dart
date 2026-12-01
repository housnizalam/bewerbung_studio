import 'dart:typed_data';

import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

// ==================================================
// SECTION: PDF Generation Service
// ==================================================

class PdfService {
  // ==================================================
  // SECTION: Technical Prototype
  // ==================================================

  Future<Uint8List> generatePrototype() async {
    final document = pw.Document();

    document.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(2 * PdfPageFormat.cm),
        build: (context) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Text(
                'Bewerbung',
                style: pw.TextStyle(
                  fontSize: 32,
                  fontWeight: pw.FontWeight.bold,
                  color: PdfColors.blue800,
                ),
              ),

              pw.SizedBox(height: 12),

              pw.Divider(color: PdfColors.blue800),

              pw.SizedBox(height: 24),

              pw.Text(
                'Max Mustermann',
                style: pw.TextStyle(
                  fontSize: 24,
                  fontWeight: pw.FontWeight.bold,
                ),
              ),

              pw.SizedBox(height: 8),

              pw.Text(
                'Softwareentwickler',
                style: const pw.TextStyle(
                  fontSize: 16,
                  color: PdfColors.grey700,
                ),
              ),

              pw.SizedBox(height: 32),

              pw.Text(
                'Technische Kenntnisse',
                style: pw.TextStyle(
                  fontSize: 18,
                  fontWeight: pw.FontWeight.bold,
                ),
              ),

              pw.SizedBox(height: 12),

              pw.Bullet(text: 'Flutter & Dart'),
              pw.Bullet(text: 'JavaScript'),
              pw.Bullet(text: 'PHP & Laravel'),
              pw.Bullet(text: 'SQL'),
            ],
          );
        },
      ),
    );

    return document.save();
  }
}
