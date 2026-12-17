import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

// ==================================================
// SECTION: PDF Profile Summary Block
// ==================================================

abstract final class ProfileSummaryBlock {
  // ==================================================
  // SECTION: Profile Summary Layout
  // ==================================================

  static List<pw.Widget> build({required String summary}) {
    final content = summary.trim();

    if (content.isEmpty) {
      return [];
    }

    return [
      pw.Inseparable(
        canSpan: false,

        child: pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,

          children: [
            pw.Text(
              'Kurzprofil',
              style: pw.TextStyle(fontSize: 18, fontWeight: pw.FontWeight.bold),
            ),

            pw.SizedBox(height: 8),

            pw.Divider(color: PdfColors.grey400),
          ],
        ),
      ),

      pw.SizedBox(height: 8),

      // SECTION: Summary Paragraphs
      for (final paragraph in content.split('\n'))
        if (paragraph.trim().isNotEmpty)
          pw.Paragraph(
            text: paragraph.trim(),
            style: const pw.TextStyle(
              fontSize: 11,
              lineSpacing: 4,
              color: PdfColors.grey800,
            ),
          ),

      pw.SizedBox(height: 16),
    ];
  }
}
