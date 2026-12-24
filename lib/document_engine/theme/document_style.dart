import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

// SECTION: PDF styling is independent of the application theme.
class DocumentStyle {
  final PdfColor primary;
  final String language;
  final int precedingPages;
  const DocumentStyle({
    this.primary = PdfColors.blue800,
    this.language = 'de',
    this.precedingPages = 0,
  });
  String label(String de, String en) => language == 'en' ? en : de;
  static const margin = pw.EdgeInsets.all(2 * PdfPageFormat.cm);
  static const sectionGap = 24.0, headingGap = 12.0, bodyGap = 8.0;
  static const ink = PdfColor.fromInt(0xff202e39);
  static const muted = PdfColor.fromInt(0xff52616d);
  static const rule = PdfColor.fromInt(0xffcad3d9);
  static const body = pw.TextStyle(fontSize: 11, lineSpacing: 3, color: ink);
  static const detail = pw.TextStyle(fontSize: 10, color: muted);
  static const caption = pw.TextStyle(fontSize: 9, color: muted);
  PdfColor get onPrimary =>
      primary.luminance > 0.179 ? PdfColors.black : PdfColors.white;
  PdfColor get accent => primary.luminance <= 0.18
      ? primary
      : PdfColor(primary.red * .44, primary.green * .44, primary.blue * .44);
  pw.TextStyle title(double size) => pw.TextStyle(
    fontSize: size,
    fontWeight: pw.FontWeight.bold,
    color: accent,
  );
  pw.TextStyle get heading => title(18);
  pw.TextStyle get subheading => title(14);
  pw.TextStyle get link => pw.TextStyle(fontSize: 10, color: accent);
}
