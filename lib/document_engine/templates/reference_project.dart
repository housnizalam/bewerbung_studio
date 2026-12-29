import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../components/document_links.dart';
import '../components/project_layout.dart';
import '../theme/document_style.dart';
import 'reference_cover.dart';

enum ReferenceProjectDesign {
  modern,
  minimal,
  executive;

  static final _serif = pw.Font.times();
  static final _serifBold = pw.Font.timesBold();

  ProjectPageStyle appearance(DocumentStyle style) {
    final modern = this == ReferenceProjectDesign.modern;
    final executive = this == ReferenceProjectDesign.executive;
    final accent = executive ? champagne(style) : style.accent;
    final surface = executive ? ivory : PdfColors.white;
    final baseBadge = executive ? deepAccent(style) : style.accent;
    final badge = (style.headingText?.luminance ?? 1) < .25
        ? mix(baseBadge, surface, .88)
        : baseBadge;
    return ProjectPageStyle(
      document: style,
      title: style
          .title(
            24,
            fallback: executive ? deepAccent(style) : DocumentStyle.ink,
            background: surface,
          )
          .copyWith(font: modern ? null : _serifBold),
      body: style.prose.copyWith(font: modern ? null : _serif),
      topSpace: this == ReferenceProjectDesign.minimal ? 12 : 37,
      bottomSpace: modern ? 20 : 10,
      label: () {
        final caption = pw.Text(
          style.label('PROJEKT', 'PROJECT'),
          style: style
              .title(
                11,
                fallback: this == ReferenceProjectDesign.minimal
                    ? DocumentStyle.ink
                    : PdfColors.white,
                background: this == ReferenceProjectDesign.minimal
                    ? surface
                    : badge,
              )
              .copyWith(letterSpacing: 1.5),
        );
        return pw.Row(
          children: [
            if (this == ReferenceProjectDesign.minimal)
              caption
            else
              pw.CustomPaint(
                painter: (canvas, size) => polygon(canvas, size, badge, [
                  (0, 0),
                  (1, 0),
                  (modern ? .89 : 1, 1),
                  (0, 1),
                ]),
                child: pw.Padding(
                  padding: pw.EdgeInsets.fromLTRB(11, 6, modern ? 19 : 11, 6),
                  child: caption,
                ),
              ),
            pw.SizedBox(width: 12),
            pw.Expanded(
              child: pw.Container(height: executive ? 1 : .65, color: accent),
            ),
          ],
        );
      },
      frame: (image) => pw.Container(
        decoration: pw.BoxDecoration(
          border: pw.Border.all(
            color: executive ? accent : DocumentStyle.rule,
            width: .75,
          ),
        ),
        padding: const pw.EdgeInsets.all(.75),
        child: image,
      ),
      link: (label, annotation) => this == ReferenceProjectDesign.minimal
          ? DocumentLinks.text(
              label,
              style.link.copyWith(
                fontSize: 11,
                decoration: pw.TextDecoration.underline,
              ),
              link: annotation,
            )
          : pw.UrlLink(
              destination: annotation.destination,
              child: pw.Container(
                padding: const pw.EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 7,
                ),
                decoration: pw.BoxDecoration(
                  color: surface,
                  border: pw.Border.all(color: accent, width: 1),
                  borderRadius: pw.BorderRadius.circular(4),
                ),
                child: pw.Text(
                  label,
                  style: style.bodyStyle(
                    DocumentStyle.detail.copyWith(
                      fontSize: 11,
                      color: executive ? deepAccent(style) : accent,
                      fontWeight: pw.FontWeight.bold,
                    ),
                    background: surface,
                  ),
                ),
              ),
            ),
    );
  }

  void paint(PdfGraphics canvas, PdfPoint size, DocumentStyle style) {
    switch (this) {
      case ReferenceProjectDesign.modern:
        final navy = deepAccent(style);
        polygon(canvas, size, navy, [(0, 0), (.76, 0), (.43, .047), (0, .084)]);
        polygon(canvas, size, style.primary, [
          (.79, 0),
          (1, 0),
          (1, .018),
          (.47, .049),
        ]);
        polygon(canvas, size, navy, [(0, 1), (.59, .98), (.39, 1)]);
        polygon(canvas, size, style.primary, [(.44, 1), (1, .982), (1, 1)]);
      case ReferenceProjectDesign.minimal:
        // The layout's heading rule and image frame provide the decoration.
        break;
      case ReferenceProjectDesign.executive:
        polygon(canvas, size, ivory, [(0, 0), (1, 0), (1, 1), (0, 1)]);
        polygon(canvas, size, deepAccent(style), [
          (0, 0),
          (1, 0),
          (1, .014),
          (0, .071),
        ]);
        polygon(canvas, size, champagne(style), [
          (0, .071),
          (1, .014),
          (1, .016),
          (0, .073),
        ]);
        canvas
          ..setStrokeColor(champagne(style))
          ..setLineWidth(.9)
          ..drawRect(12, 12, size.x - 24, size.y - 24)
          ..strokePath();
    }
  }
}
