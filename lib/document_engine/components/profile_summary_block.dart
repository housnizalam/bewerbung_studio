import '../theme/document_style.dart';

import 'package:pdf/widgets.dart' as pw;

// ==================================================
// SECTION: PDF Profile Summary Block
// ==================================================

abstract final class ProfileSummaryBlock {
  // ==================================================
  // SECTION: Profile Summary Layout
  // ==================================================

  static List<pw.Widget> build({
    DocumentStyle style = const DocumentStyle(),
    required String summary,
  }) {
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
            pw.Text(style.label('Kurzprofil', 'Profile'), style: style.heading),
          ],
        ),
      ),

      pw.SizedBox(height: DocumentStyle.bodyGap),

      // SECTION: Summary Paragraphs
      for (final paragraph in content.split('\n'))
        if (paragraph.trim().isNotEmpty)
          pw.Text(
            paragraph.trim(),
            overflow: pw.TextOverflow.span,
            style: const pw.TextStyle(
              fontSize: 11,
              lineSpacing: 4,
              color: DocumentStyle.ink,
            ),
          ),

      pw.SizedBox(height: 16),
    ];
  }
}
