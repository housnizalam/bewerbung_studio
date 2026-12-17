import 'dart:typed_data';

import '../../features/personal_data/models/personal_data.dart';
import '../components/personal_information_block.dart';

import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../components/document_footer.dart';
import '../components/experience_entry.dart';
import '../theme/document_theme.dart';
import '../components/profile_summary_block.dart';

// ==================================================
// SECTION: PDF Generation Service
// ==================================================

class PdfService {
  // ==================================================
  // SECTION: Technical Prototype
  // ==================================================

  Future<Uint8List> generatePrototype({
    required PersonalData personalData,
    Uint8List? photoBytes,
  }) async {
    final theme = await DocumentTheme.create();

    // SECTION: Optional Profile Photo

    final photo = photoBytes == null ? null : pw.MemoryImage(photoBytes);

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

          PersonalInformationBlock.build(data: personalData, photo: photo),

          pw.SizedBox(height: 24),

          // ==================================================
          // SECTION: Profile Summary
          // ==================================================
          ...ProfileSummaryBlock.build(summary: personalData.summary),

          // ==================================================
          // SECTION: Technical Skills
          // ==================================================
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
