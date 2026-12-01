import 'dart:typed_data';

import 'package:flutter/services.dart' show rootBundle;
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../theme/document_theme.dart';

// ==================================================
// SECTION: PDF Generation Service
// ==================================================

class PdfService {
  // ==================================================
  // SECTION: Technical Prototype
  // ==================================================

  Future<Uint8List> generatePrototype() async {
    final theme = await DocumentTheme.create();

    final photoData = await rootBundle.load(
      'assets/images/prototype_photo.jpg',
    );

    final photo = pw.MemoryImage(
      photoData.buffer.asUint8List(
        photoData.offsetInBytes,
        photoData.lengthInBytes,
      ),
    );

    final document = pw.Document();

    document.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        theme: theme,
        margin: const pw.EdgeInsets.all(2 * PdfPageFormat.cm),
        build: (context) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              // ==================================================
              // SECTION: Document Title
              // ==================================================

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

              // ==================================================
              // SECTION: Personal Information & Photo
              // ==================================================
              pw.Row(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.Expanded(
                    child: pw.Column(
                      crossAxisAlignment: pw.CrossAxisAlignment.start,
                      children: [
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
                      ],
                    ),
                  ),

                  pw.SizedBox(width: 20),

                  pw.Image(
                    photo,
                    width: 110,
                    height: 140,
                    fit: pw.BoxFit.contain,
                  ),
                ],
              ),

              pw.SizedBox(height: 32),

              // ==================================================
              // SECTION: Technical Skills
              // ==================================================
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

              pw.SizedBox(height: 32),

              // ==================================================
              // SECTION: German Character Test
              // ==================================================
              pw.Text(
                'Persönliche Fähigkeiten',
                style: pw.TextStyle(
                  fontSize: 18,
                  fontWeight: pw.FontWeight.bold,
                ),
              ),

              pw.SizedBox(height: 12),

              pw.Bullet(text: 'Zuverlässigkeit'),
              pw.Bullet(text: 'Selbstständigkeit'),
              pw.Bullet(text: 'Lösungsorientiertes Denken'),
              pw.Bullet(text: 'Große Lernbereitschaft'),

              pw.SizedBox(height: 24),

              pw.Text('Ä Ö Ü ä ö ü ß € – •'),
            ],
          );
        },
      ),
    );

    return document.save();
  }
}
