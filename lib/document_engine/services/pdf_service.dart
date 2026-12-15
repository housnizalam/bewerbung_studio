import 'dart:typed_data';

import 'package:flutter/services.dart' show rootBundle;
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../components/document_footer.dart';
import '../components/experience_entry.dart';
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
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        theme: theme,

        margin: const pw.EdgeInsets.all(2 * PdfPageFormat.cm),

        maxPages: 30,

        // ==================================================
        // SECTION: Page Footer
        // ==================================================
        footer: DocumentFooter.build,

        // ==================================================
        // SECTION: Document Content
        // ==================================================
        build: (context) => [
          _buildTitle(),

          pw.SizedBox(height: 24),

          _buildPersonalInformation(photo),

          pw.SizedBox(height: 24),

          _buildSkills(),

          pw.SizedBox(height: 24),

          _buildSectionTitle('Berufserfahrung'),

          pw.SizedBox(height: 12),

          // ==================================================
          // SECTION: Pagination Test Data
          // ==================================================
          ...List.generate(
            20,
            (index) => ExperienceEntry.build(
              title: 'Softwareentwickler ${index + 1}',
              company: 'Muster GmbH ${index + 1}',
              period: '2023 – 2025',
              description:
                  'Entwicklung und Wartung moderner '
                  'Webanwendungen. Zusammenarbeit im '
                  'Team, Analyse technischer Anforderungen '
                  'und Umsetzung individueller Lösungen. '
                  'Optimierung bestehender Anwendungen.',
            ),
          ),
        ],
      ),
    );

    return document.save();
  }

  // ==================================================
  // SECTION: Document Title
  // ==================================================

  pw.Widget _buildTitle() {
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
      ],
    );
  }

  // ==================================================
  // SECTION: Personal Information
  // ==================================================

  pw.Widget _buildPersonalInformation(pw.ImageProvider photo) {
    return pw.Row(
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

        pw.Image(photo, width: 110, height: 140, fit: pw.BoxFit.contain),
      ],
    );
  }

  // ==================================================
  // SECTION: Technical Skills
  // ==================================================

  pw.Widget _buildSkills() {
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        _buildSectionTitle('Technische Kenntnisse'),

        pw.SizedBox(height: 12),

        pw.Bullet(text: 'Flutter & Dart'),
        pw.Bullet(text: 'JavaScript'),
        pw.Bullet(text: 'PHP & Laravel'),
        pw.Bullet(text: 'SQL'),
      ],
    );
  }

  // ==================================================
  // SECTION: Shared Section Title
  // ==================================================

  pw.Widget _buildSectionTitle(String title) {
    return pw.Text(
      title,
      style: pw.TextStyle(fontSize: 18, fontWeight: pw.FontWeight.bold),
    );
  }
}
