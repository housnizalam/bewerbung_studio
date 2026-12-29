import 'package:flutter/services.dart';
import 'package:pdf/widgets.dart' as pw;

// ==================================================
// SECTION: Document Theme
// ==================================================

abstract final class DocumentTheme {
  static const double letterMinFont = 10;
  static const double letterDefaultFont = 11;
  static const double letterMaxFont = 13;
  static const double letterTargetOccupancy = 0.75;
  static const double letterFontStep = 0.25;
  // ==================================================
  // SECTION: Font Assets
  // ==================================================

  static const String regularFontPath = 'assets/fonts/Roboto-Regular.ttf';

  static const String boldFontPath = 'assets/fonts/Roboto-Bold.ttf';

  // ==================================================
  // SECTION: PDF Theme Creation
  // ==================================================

  static Future<pw.ThemeData> create() async {
    final regularFont = pw.Font.ttf(await rootBundle.load(regularFontPath));

    final boldFont = pw.Font.ttf(await rootBundle.load(boldFontPath));

    return pw.ThemeData.withFont(base: regularFont, bold: boldFont);
  }
}
