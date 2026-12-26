import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../components/cover_contacts.dart';

import '../models/document_data.dart';
import '../theme/document_style.dart';
import 'styled_template.dart';

const ivory = PdfColor.fromInt(0xfff8f4eb);
PdfColor champagne(DocumentStyle style) =>
    style.secondary ?? const PdfColor.fromInt(DocumentStyle.champagneDefault);

PdfColor mix(PdfColor a, PdfColor b, double amount) => PdfColor(
  a.red + (b.red - a.red) * amount,
  a.green + (b.green - a.green) * amount,
  a.blue + (b.blue - a.blue) * amount,
);

PdfColor deepAccent(DocumentStyle style) =>
    mix(const PdfColor.fromInt(0xff071626), style.primary, .24);

void polygon(
  PdfGraphics canvas,
  PdfPoint size,
  PdfColor color,
  List<(double, double)> points,
) {
  canvas.setFillColor(color);
  final (x, y) = points.first;
  canvas.moveTo(x * size.x, (1 - y) * size.y);
  for (final (x, y) in points.skip(1)) {
    canvas.lineTo(x * size.x, (1 - y) * size.y);
  }
  canvas.closePath();
  canvas.fillPath();
}

pw.Widget referenceCover(
  StyledTemplate template,
  DocumentData data,
  DocumentStyle style,
  pw.ThemeData fonts,
) {
  final modern = template == StyledTemplate.modern;
  final formal = template == StyledTemplate.executive;
  final person = data.personalData;
  final size = PdfPageFormat.a4;
  final pale = mix(style.primary, PdfColors.white, .74);
  final dark = deepAccent(style);
  final panel = style.accent;
  final paper = formal ? ivory : const PdfColor.fromInt(0xfffcfbfa);
  final line = formal ? champagne(style) : style.primary;
  final photo = data.photoBytes == null
      ? null
      : pw.MemoryImage(data.photoBytes!);
  final serif = pw.Font.timesBold();
  final fallback = [fonts.defaultTextStyle.font!];

  pw.Widget artwork(pw.CustomPainter painter) => pw.Positioned.fill(
    child: pw.CustomPaint(
      size: PdfPoint(size.width, size.height),
      painter: painter,
    ),
  );
  pw.Widget area(
    double left,
    double top,
    double width,
    double height,
    pw.Widget child,
  ) => pw.Positioned(
    left: size.width * left,
    top: size.height * top,
    child: pw.SizedBox(
      width: size.width * width,
      height: size.height * height,
      child: child,
    ),
  );
  pw.Widget fit(double width, List<pw.Widget> children) => pw.FittedBox(
    alignment: pw.Alignment.topLeft,
    fit: pw.BoxFit.scaleDown,
    child: pw.SizedBox(
      width: size.width * width,
      child: pw.Column(
        mainAxisSize: pw.MainAxisSize.min,
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: children,
      ),
    ),
  );
  pw.Widget title(
    String value,
    double points,
    PdfColor color, {
    PdfColor? background,
  }) => pw.Text(
    value,
    style: pw.TextStyle(
      font: modern ? null : serif,
      fontWeight: modern ? pw.FontWeight.bold : null,
      fontFallback: fallback,
      fontSize: points,
      color: style.coverColor(color, background: background ?? paper),
    ),
  );
  pw.Widget rule(double width, PdfColor color) =>
      pw.Container(width: width, height: 2, color: color);
  pw.Widget role(PdfColor color, double points, {PdfColor? background}) =>
      pw.Text(
        person.jobTitle.trim(),
        style: pw.TextStyle(
          color: style.coverColor(color, background: background ?? paper),
          fontSize: points,
          lineSpacing: 2,
        ),
      );
  final city = [
    person.postalCode,
    person.city,
    person.country,
  ].where((value) => value.trim().isNotEmpty).join(' ');
  final contacts = [
    city,
    person.email,
    person.phone,
    person.website,
  ].where((value) => value.trim().isNotEmpty).toList();
  final coverTitle = style.label('Bewerbung', 'Application');
  final hasRole = person.jobTitle.trim().isNotEmpty;
  final identityTop = photo != null
      ? (modern ? .535 : .695)
      : (modern ? .51 : .49);

  return pw.Stack(
    children: [
      artwork((canvas, s) {
        polygon(canvas, s, paper, [(0, 0), (1, 0), (1, 1), (0, 1)]);
        if (modern) {
          polygon(canvas, s, dark, [(0, 0), (1, 0), (1, .84), (0, .84)]);
        }
        if (formal) {
          polygon(canvas, s, dark, [
            (0, 0),
            (1, 0),
            (1, photo == null ? .29 : .43),
            (0, photo == null ? .43 : .65),
          ]);
          polygon(canvas, s, champagne(style), [(1, .775), (1, 1), (.61, 1)]);
          polygon(canvas, s, dark, [(1, .797), (1, 1), (.61, 1)]);
        }
        if (!modern && !formal && photo != null) {
          polygon(canvas, s, pale, [
            (.64, .35),
            (.915, .35),
            (.915, .69),
            (.64, .69),
          ]);
        }
      }),
      if (photo != null)
        if (modern)
          area(0, 0, 1, .74, pw.Image(photo, fit: pw.BoxFit.cover))
        else
          area(
            .105,
            .225,
            formal ? .79 : .66,
            .45,
            pw.Container(
              color: line,
              padding: pw.EdgeInsets.all(formal ? 2 : 0),
              child: pw.Image(photo, fit: pw.BoxFit.cover),
            ),
          ),
      if (modern)
        artwork((canvas, s) {
          polygon(canvas, s, pale, [(0, 0), (.38, 0), (0, .26)]);
          polygon(canvas, s, panel, [(0, 0), (.30, 0), (0, .19)]);
          polygon(canvas, s, pale, [(0, .30), (1, .745), (0, .86)]);
          polygon(canvas, s, panel, [(0, .37), (1, .75), (0, .875)]);
          polygon(canvas, s, dark, [(1, .69), (1, .81), (.49, .875)]);
        }),
      if (!modern)
        area(
          .09,
          .04,
          .83,
          .175,
          fit(.83, [
            title(
              coverTitle,
              formal ? 70 : 93,
              formal ? ivory : style.accent,
              background: formal ? dark : paper,
            ),
            pw.SizedBox(height: 8),
            rule(formal ? 290 : 490, line),
            if (formal && hasRole) ...[
              pw.SizedBox(height: 7),
              role(ivory, 22, background: dark),
            ],
          ]),
        ),
      if (modern || person.fullName.isNotEmpty || hasRole)
        area(
          .055 + (modern ? 0 : .035),
          identityTop,
          modern ? .72 : .81,
          photo == null
              ? .29
              : modern
              ? .23
              : .16,
          fit(modern ? .72 : .81, [
            if (modern) ...[
              title(coverTitle, 39, PdfColors.white, background: panel),
              pw.SizedBox(height: 9),
              rule(75, pale),
              pw.SizedBox(height: 13),
            ],
            if (person.fullName.isNotEmpty)
              title(
                person.fullName,
                modern ? 53 : 59,
                modern ? PdfColors.white : style.accent,
                background: modern ? panel : paper,
              ),
            if (hasRole) ...[
              pw.SizedBox(height: 6),
              role(
                modern ? PdfColors.white : DocumentStyle.ink,
                23,
                background: modern ? panel : paper,
              ),
            ],
          ]),
        ),
      if (contacts.isNotEmpty)
        area(
          .09,
          modern ? .90 : .865,
          modern ? .84 : .70,
          modern ? .083 : .115,
          fit(modern ? .84 : .70, [
            if (!modern) rule(formal ? 315 : 480, line),
            if (!modern) pw.SizedBox(height: 8),
            pw.Container(
              color: formal && person.email.length > 65 ? ivory : null,
              child: coverContacts(
                person,
                style: style.coverStyle(
                  DocumentStyle.body.copyWith(fontSize: 13),
                  background: paper,
                ),
                inline: modern,
                centered: modern,
              ),
            ),
          ]),
        ),
    ],
  );
}
