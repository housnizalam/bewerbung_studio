import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

// ==================================================
// SECTION: Experience Entry
// ==================================================

abstract final class ExperienceEntry {
  static pw.Widget build({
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
          border: pw.Border.all(color: PdfColors.grey300, width: 0.5),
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
                pw.Expanded(
                  child: pw.Text(
                    title,
                    style: pw.TextStyle(
                      fontSize: 13,
                      fontWeight: pw.FontWeight.bold,
                      color: PdfColors.blue800,
                    ),
                  ),
                ),

                pw.Text(
                  period,
                  style: const pw.TextStyle(
                    fontSize: 10,
                    color: PdfColors.grey700,
                  ),
                ),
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
              pw.SizedBox(height: 8),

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
