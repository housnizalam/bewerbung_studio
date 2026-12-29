import '../theme/document_style.dart';

import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

// ==================================================
// SECTION: Document Footer
// ==================================================

abstract final class DocumentFooter {
  static String pageLabel(pw.Context context, DocumentStyle style) =>
      '${context.pageNumber + style.precedingPages} / '
      '${context.pagesCount + style.precedingPages + style.followingPages}';

  static pw.PageTheme numbered(
    pw.PageTheme theme,
    DocumentStyle style,
  ) => theme.copyWith(
    buildForeground: (context) => pw.FullPage(
      ignoreMargins: true,
      child: pw.Align(
        alignment: pw.Alignment.bottomRight,
        child: pw.Padding(
          padding: const pw.EdgeInsets.only(right: 15, bottom: 10),
          child: pw.Container(
            color: PdfColors.white,
            padding: const pw.EdgeInsets.symmetric(horizontal: 4, vertical: 2),
            child: pw.Text(
              pageLabel(context, style),
              style: DocumentStyle.caption.copyWith(color: DocumentStyle.ink),
            ),
          ),
        ),
      ),
    ),
  );

  static pw.Widget build(
    pw.Context context, {
    DocumentStyle style = const DocumentStyle(),
    PdfColor labelColor = DocumentStyle.muted,
    PdfColor? labelBackground,
  }) => content(
    style,
    pageLabel(context, style),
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
