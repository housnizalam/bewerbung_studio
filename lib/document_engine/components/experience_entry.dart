import '../theme/document_style.dart';

import 'package:pdf/widgets.dart' as pw;

typedef ExperienceDetails = ({
  String title,
  String company,
  String period,
  String description,
});

// ==================================================
// SECTION: Experience Entry
// ==================================================

abstract final class ExperienceEntry {
  static pw.Widget build({
    DocumentStyle style = const DocumentStyle(),
    required String title,
    required String company,
    required String period,
    required String description,
  }) {
    // Keep the entire experience entry on a single page.
    return pw.Inseparable(
      canSpan: false,
      child: pw.Container(
        margin: const pw.EdgeInsets.only(bottom: 14),
        padding: const pw.EdgeInsets.all(12),

        decoration: pw.BoxDecoration(
          border: pw.Border.all(color: DocumentStyle.rule, width: 0.5),
          borderRadius: pw.BorderRadius.circular(4),
        ),

        child: pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,

          children: [
            // ==================================================
            // SECTION: Position & Period
            // ==================================================

            pw.Row(
              children: [
                pw.Expanded(child: pw.Text(title, style: style.title(13))),

                pw.Text(period, style: DocumentStyle.detail),
              ],
            ),

            pw.SizedBox(height: 5),

            // ==================================================
            // SECTION: Company
            // ==================================================
            pw.Text(
              company,
              style: pw.TextStyle(fontSize: 11, fontWeight: pw.FontWeight.bold),
            ),

            // ==================================================
            // SECTION: Description
            // ==================================================
            if (description.trim().isNotEmpty) ...[
              pw.SizedBox(height: DocumentStyle.bodyGap),

              pw.Text(
                description,
                style: const pw.TextStyle(fontSize: 10, lineSpacing: 3),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
