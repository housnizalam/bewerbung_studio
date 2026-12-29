import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

// SECTION: PDF styling is independent of the application theme.
class DocumentStyle {
  final PdfColor primary;
  final PdfColor? secondary, coverText, headingText, bodyText;
  final PdfColor paper;
  final bool customPalette;
  final void Function()? onLowContrast;
  final String language;
  final int precedingPages;
  final int followingPages;
  const DocumentStyle({
    this.primary = PdfColors.blue800,
    this.secondary,
    this.coverText,
    this.headingText,
    this.bodyText,
    this.paper = PdfColors.white,
    this.customPalette = false,
    this.onLowContrast,
    this.language = 'de',
    this.precedingPages = 0,
    this.followingPages = 0,
  });
  String label(String de, String en) => language == 'en' ? en : de;
  static const margin = pw.EdgeInsets.all(2 * PdfPageFormat.cm);
  static const sectionGap = 24.0, headingGap = 12.0, bodyGap = 8.0;
  static const entryGap = 16.0, entryDetailGap = 5.0, skillGap = 5.0;
  static double dateColumn(double entryWidth) =>
      (entryWidth * .15).clamp(50, 86).toDouble();
  static const ink = PdfColor.fromInt(0xff202e39);
  static const muted = PdfColor.fromInt(0xff52616d);
  static const rule = PdfColor.fromInt(0xffcad3d9);
  static const body = pw.TextStyle(fontSize: 11, lineSpacing: 3, color: ink);
  static const detail = pw.TextStyle(fontSize: 10, color: muted);
  static const caption = pw.TextStyle(fontSize: 9, color: muted);
  static const sidebarBody = pw.TextStyle(
    fontSize: 10.5,
    lineSpacing: 2.5,
    color: ink,
  );
  static const sidebarLabelSize = 10.5;
  static const sidebarHeadingSize = 15.0;
  static const sidebarFieldGap = 9.0;
  static const sidebarSectionGap = 19.0;
  static const champagneDefault = 0xffc7a576;
  static const coralDefault = 0xffaf4736;
  static const graphiteDefault = 0xff17242c;
  static const charcoalDefault = 0xff191b20;

  PdfColor _foreground(
    PdfColor fallback,
    PdfColor background,
    PdfColor? override,
  ) {
    final chosen = override ?? fallback;
    final light = chosen.luminance;
    final surface = background.luminance;
    final ratio = light > surface
        ? (light + .05) / (surface + .05)
        : (surface + .05) / (light + .05);
    if (ratio >= 4.5) return chosen;
    if (override != null) {
      onLowContrast?.call();
      return override;
    }
    if (!customPalette) return fallback;
    return surface > .179 ? PdfColors.black : PdfColors.white;
  }

  PdfColor coverColor(PdfColor fallback, {PdfColor? background}) =>
      _foreground(fallback, background ?? paper, coverText);
  PdfColor headingColor(PdfColor fallback, {PdfColor? background}) =>
      _foreground(fallback, background ?? paper, headingText);
  PdfColor bodyColor(PdfColor fallback, {PdfColor? background}) =>
      _foreground(fallback, background ?? paper, bodyText);

  pw.TextStyle coverStyle(pw.TextStyle base, {PdfColor? background}) => base
      .copyWith(color: coverColor(base.color ?? ink, background: background));
  pw.TextStyle bodyStyle(pw.TextStyle base, {PdfColor? background}) => base
      .copyWith(color: bodyColor(base.color ?? ink, background: background));
  pw.TextStyle get prose => bodyStyle(body);
  pw.TextStyle get metadata => bodyStyle(detail);
  pw.TextStyle get footnote => bodyStyle(caption);
  PdfColor get onPrimary =>
      primary.luminance > 0.179 ? PdfColors.black : PdfColors.white;
  PdfColor get accent => primary.luminance <= 0.18
      ? primary
      : PdfColor(primary.red * .44, primary.green * .44, primary.blue * .44);
  pw.TextStyle title(double size, {PdfColor? fallback, PdfColor? background}) =>
      pw.TextStyle(
        fontSize: size,
        fontWeight: pw.FontWeight.bold,
        color: headingColor(fallback ?? accent, background: background),
      );
  pw.TextStyle get heading => title(18);
  pw.TextStyle get subheading => title(14);
  pw.TextStyle get link => pw.TextStyle(fontSize: 10, color: bodyColor(accent));
}
