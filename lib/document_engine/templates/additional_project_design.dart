import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../components/document_links.dart';
import '../components/project_layout.dart';
import '../theme/document_style.dart';
import 'reference_cover.dart' show mix, polygon;

enum AdditionalProjectDesign {
  classic,
  creative,
  technical,
  elegant,
  corporate,
  academic,
  bold;

  bool get _soft => this == creative || this == elegant;
  bool get _formal => this == classic || this == academic || this == elegant;
  bool get _angled => this == technical || this == corporate || this == bold;

  ProjectPageStyle appearance(
    DocumentStyle style, {
    required PdfColor primaryInk,
    required PdfColor panel,
    required PdfColor accent,
    required pw.TextStyle type,
  }) {
    final paper = style.paper;
    final badgeInk = style.headingText;
    final badgeBase = this == creative ? accent : primaryInk;
    final badge = badgeInk != null && badgeInk.luminance < .25
        ? mix(badgeBase, paper, .89)
        : badgeBase;
    final linkInk = style.bodyColor(primaryInk, background: paper);
    return ProjectPageStyle(
      document: style,
      title: type.copyWith(
        fontSize: 24,
        color: style.headingColor(
          this == bold ? panel : primaryInk,
          background: paper,
        ),
      ),
      body: style.prose.copyWith(font: type.font),
      topSpace: this == classic ? 12 : 32,
      bottomSpace: 13,
      label: () => pw.Row(
        children: [
          _labelBox(
            badge,
            pw.Text(
              style.label('PROJEKT', 'PROJECT'),
              style: type.copyWith(
                fontSize: 11,
                letterSpacing: _formal ? 1.65 : 1,
                color: style.headingColor(
                  badge.luminance > .18 ? primaryInk : PdfColors.white,
                  background: badge,
                ),
              ),
            ),
          ),
          pw.SizedBox(width: 12),
          pw.Expanded(
            child: pw.Container(height: _formal ? .65 : 1.25, color: accent),
          ),
          if (this == technical) ...[
            pw.SizedBox(width: 4),
            for (var index = 0; index < 3; index++)
              pw.CustomPaint(
                size: const PdfPoint(6, 8),
                painter: (canvas, size) => polygon(canvas, size, accent, [
                  (0, 1),
                  (.65, 0),
                  (1, 0),
                  (.35, 1),
                ]),
              ),
          ],
        ],
      ),
      frame: (image) => pw.Container(
        decoration: pw.BoxDecoration(
          borderRadius: _soft ? pw.BorderRadius.circular(3) : null,
          border: pw.Border.all(
            color: this == creative || this == technical ? accent : primaryInk,
            width: this == corporate || this == bold ? 1.6 : .8,
          ),
        ),
        padding: const pw.EdgeInsets.all(1),
        child: image,
      ),
      link: (label, annotation) {
        final textStyle = type.copyWith(
          fontSize: 11,
          color: linkInk,
          decoration: this == classic || this == academic
              ? pw.TextDecoration.underline
              : null,
        );
        if (this == classic || this == academic) {
          return DocumentLinks.text(label, textStyle, link: annotation);
        }
        final fill = switch (this) {
          bold => panel,
          technical || creative => accent,
          _ => primaryInk,
        };
        final effectiveFill = (style.bodyText?.luminance ?? 1) < .25
            ? mix(fill, paper, .89)
            : fill;
        return pw.UrlLink(
          destination: annotation.destination,
          child: _labelBox(
            effectiveFill,
            pw.Text(
              label,
              style: textStyle.copyWith(
                color: style.bodyColor(
                  effectiveFill.luminance > .18
                      ? DocumentStyle.ink
                      : PdfColors.white,
                  background: effectiveFill,
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  pw.Widget _labelBox(PdfColor fill, pw.Widget child) {
    final content = pw.Padding(
      padding: pw.EdgeInsets.fromLTRB(12, 6, _angled ? 21 : 12, 6),
      child: child,
    );
    return _angled
        ? pw.CustomPaint(
            painter: (canvas, size) =>
                polygon(canvas, size, fill, [(0, 0), (1, 0), (.89, 1), (0, 1)]),
            child: content,
          )
        : pw.Container(
            decoration: pw.BoxDecoration(
              color: fill,
              borderRadius: _soft ? pw.BorderRadius.circular(8) : null,
            ),
            child: content,
          );
  }

  void paint(
    PdfGraphics canvas,
    PdfPoint size,
    DocumentStyle style, {
    required PdfColor primaryInk,
    required PdfColor panel,
    required PdfColor accent,
  }) {
    void shape(PdfColor color, List<(double, double)> points) =>
        polygon(canvas, size, color, points);
    void rect(PdfColor color, double x, double y, double w, double h) =>
        shape(color, [(x, y), (x + w, y), (x + w, y + h), (x, y + h)]);
    void frame(double inset, {double radius = 0}) {
      canvas
        ..setStrokeColor(primaryInk)
        ..setLineWidth(.8);
      final w = size.x - inset * 2;
      final h = size.y - inset * 2;
      if (radius == 0) {
        canvas.drawRect(inset, inset, w, h);
      } else {
        canvas.drawRRect(inset, inset, w, h, radius, radius);
      }
      canvas.strokePath();
    }

    // Curves remain at the corners, clear of the image and content boxes.
    void curve(PdfColor color, {required bool bottom, required double depth}) {
      final edge = bottom ? 0.0 : size.y;
      final innerY = bottom ? depth * size.y : size.y * (1 - depth);
      final x = bottom ? 0.0 : size.x;
      final farX = bottom ? size.x * .64 : size.x * .53;
      canvas
        ..setFillColor(color)
        ..moveTo(x, edge)
        ..lineTo(x, innerY)
        ..curveTo(size.x * .3, innerY, size.x * .72, edge, farX, edge)
        ..closePath()
        ..fillPath();
    }

    rect(style.paper, 0, 0, 1, 1);
    switch (this) {
      case classic:
        frame(10);
        rect(primaryInk, .017, .012, .966, .021);
      case creative:
        curve(primaryInk, bottom: false, depth: .058);
        curve(accent, bottom: true, depth: .023);
        shape(primaryInk, [(0, 1), (0, .982), (.31, 1)]);
      case technical:
        frame(6);
        shape(panel, [
          (0, 0),
          (1, 0),
          (1, .028),
          (.48, .028),
          (.40, .058),
          (0, .058),
        ]);
        shape(accent, [(.78, 0), (.86, 0), (.79, .035), (.71, .035)]);
        shape(panel, [(.52, 1), (.60, .983), (1, .983), (1, 1)]);
        final grid = mix(panel, PdfColors.white, .58);
        for (var index = 1; index <= 8; index++) {
          rect(grid, index * .032, 0, .0009, .057);
        }
        rect(grid, 0, .019, .38, .00065);
        rect(grid, 0, .038, .36, .00065);
      case elegant:
        curve(mix(primaryInk, style.paper, .65), bottom: false, depth: .058);
        curve(mix(primaryInk, style.paper, .80), bottom: true, depth: .025);
        curve(mix(primaryInk, style.paper, .54), bottom: false, depth: .036);
        frame(10, radius: 11);
      case corporate:
        shape(primaryInk, [(0, 0), (.86, 0), (.81, .052), (0, .052)]);
        shape(accent, [(.88, 0), (1, 0), (1, .052), (.83, .052)]);
        shape(primaryInk, [(0, 1), (0, .986), (.78, .986), (.75, 1)]);
        shape(accent, [(.77, 1), (.80, .986), (1, .986), (1, 1)]);
      case academic:
        frame(9);
        rect(primaryInk, .034, .020, .932, .030);
        canvas
          ..setStrokeColor(primaryInk)
          ..setLineWidth(.7)
          ..drawRect(size.x * .052, size.y * .943, size.x * .896, size.y * .017)
          ..strokePath();
      case bold:
        shape(accent, [(.91, 0), (1, 0), (1, .064), (.83, .064)]);
        shape(panel, [(0, 0), (.47, 0), (.39, .037), (0, .037)]);
        shape(accent, [(.84, 1), (1, .980), (1, 1)]);
        shape(panel, [(0, 1), (0, .988), (.57, 1)]);
    }
  }
}
