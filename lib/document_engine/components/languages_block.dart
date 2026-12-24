import '../theme/document_style.dart';

import 'package:pdf/widgets.dart' as pw;

import '../../features/languages/models/language.dart';
import '../../features/languages/models/language_level.dart';

// ==================================================
// SECTION: Languages Document Block
// ==================================================

abstract final class LanguagesBlock {
  static List<pw.Widget> build({
    DocumentStyle style = const DocumentStyle(),
    required List<Language> languages,
  }) {
    final activeLanguages = languages
        .where((language) => language.isActive)
        .toList();

    if (activeLanguages.isEmpty) {
      return [];
    }

    return [
      // SECTION: Inseparable Languages Block

      pw.Inseparable(
        canSpan: false,

        child: pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,

          children: [
            pw.Text(
              style.label('Sprachkenntnisse', 'Languages'),

              style: style.heading,
            ),

            pw.SizedBox(height: DocumentStyle.headingGap),

            // SECTION: Language Entries
            ...activeLanguages.map((item) => _buildLanguageRow(item, style)),

            pw.SizedBox(height: DocumentStyle.sectionGap),
          ],
        ),
      ),
    ];
  }

  // ==================================================
  // SECTION: Language Row
  // ==================================================

  static pw.Widget _buildLanguageRow(Language language, DocumentStyle style) {
    return pw.Padding(
      padding: const pw.EdgeInsets.only(bottom: 6),

      child: pw.Row(
        mainAxisSize: pw.MainAxisSize.min,

        crossAxisAlignment: pw.CrossAxisAlignment.start,

        children: [
          pw.SizedBox(
            width: 110,

            child: pw.Text(
              language.name,

              style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
            ),
          ),

          pw.SizedBox(width: 12),

          pw.Text(
            _levelLabel(language.level, style),

            style: const pw.TextStyle(color: DocumentStyle.muted),
          ),
        ],
      ),
    );
  }

  // ==================================================
  // SECTION: German Document Level Labels
  // ==================================================

  static String _levelLabel(LanguageLevel level, DocumentStyle style) {
    return switch (level) {
      LanguageLevel.a1 => 'A1',
      LanguageLevel.a2 => 'A2',
      LanguageLevel.b1 => 'B1',
      LanguageLevel.b2 => 'B2',
      LanguageLevel.c1 => 'C1',
      LanguageLevel.c2 => 'C2',
      LanguageLevel.native => style.label('Muttersprache', 'Native'),
    };
  }
}
