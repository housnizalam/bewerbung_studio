import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

// ==================================================
// SECTION: Document Footer
// ==================================================

abstract final class DocumentFooter {
  static pw.Widget build(pw.Context context) {
    return pw.Column(
      children: [
        pw.Divider(color: PdfColors.grey400, thickness: 0.5),

        pw.SizedBox(height: 6),

        pw.Row(
          mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
          children: [
            pw.Text(
              'Bewerbung',
              style: const pw.TextStyle(fontSize: 9, color: PdfColors.grey700),
            ),

            pw.Text(
              '${context.pageNumber} / '
              '${context.pagesCount}',
              style: const pw.TextStyle(fontSize: 9, color: PdfColors.grey700),
            ),
          ],
        ),
      ],
    );
  }
}
