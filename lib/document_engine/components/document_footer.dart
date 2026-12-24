import '../theme/document_style.dart';

import 'package:pdf/widgets.dart' as pw;

// ==================================================
// SECTION: Document Footer
// ==================================================

abstract final class DocumentFooter {
  static pw.Widget build(
    pw.Context context, {
    DocumentStyle style = const DocumentStyle(),
  }) {
    return pw.Column(
      children: [
        pw.Divider(color: DocumentStyle.rule, thickness: 0.5),

        pw.SizedBox(height: 6),

        pw.Row(
          mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
          children: [
            pw.Text(
              style.label('Bewerbung', 'Application'),
              style: DocumentStyle.caption,
            ),

            pw.Text(
              '${context.pageNumber + style.precedingPages} / '
              '${context.pagesCount + style.precedingPages}',
              style: DocumentStyle.caption,
            ),
          ],
        ),
      ],
    );
  }
}
