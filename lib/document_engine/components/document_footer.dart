import '../theme/document_style.dart';

import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

// ==================================================
// SECTION: Document Footer
// ==================================================

abstract final class DocumentFooter {
  static pw.Widget build(
    pw.Context context, {
    DocumentStyle style = const DocumentStyle(),
    PdfColor labelColor = DocumentStyle.muted,
    PdfColor? labelBackground,
  }) => content(
    style,
    '${context.pageNumber + style.precedingPages} / '
    '${context.pagesCount + style.precedingPages}',
    labelColor: labelColor,
    labelBackground: labelBackground,
  );

  static pw.Widget content(
    DocumentStyle style,
    String pageLabel, {
    PdfColor labelColor = DocumentStyle.muted,
    PdfColor? labelBackground,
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
              style: style.bodyStyle(
                DocumentStyle.caption.copyWith(color: labelColor),
                background: labelBackground,
              ),
            ),

            pw.Text(pageLabel, style: style.footnote),
          ],
        ),
      ],
    );
  }
}
