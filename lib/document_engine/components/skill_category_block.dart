import 'package:pdf/widgets.dart' as pw;

import '../theme/document_style.dart';

// ==================================================
// SECTION: Shared Skill Category Block
// ==================================================

/// Visual description of one skill category. Each template keeps its own
/// palette and decoration while the shared pagination code owns the block
/// layout, the two skill columns and the measured keep-together rules.
class SkillCategoryBlock {
  const SkillCategoryBlock({
    required this.header,
    required this.continuedLabel,
    this.headingGap = 6,
    this.blockGap = 14,
  });

  /// Builds the heading of one category. [first] marks the leading category of
  /// the section, [continued] a heading repeated after a page break.
  final pw.Widget Function(
    String title, {
    required bool first,
    required bool continued,
  })
  header;

  /// Localized suffix of a heading repeated after a page break.
  final String continuedLabel;

  /// Space between a category heading and its skills.
  final double headingGap;

  /// Space between two independent categories.
  final double blockGap;

  /// Applies the shared spacing and the localized continuation label. The
  /// skills section gap is already added between two categories, so only the
  /// remainder is padded. A continuation heading starts its page.
  pw.Widget build(
    String title, {
    required bool first,
    required bool continued,
  }) => pw.Padding(
    padding: pw.EdgeInsets.only(
      top: first || continued
          ? 0
          : (blockGap - DocumentStyle.skillGap).clamp(0, double.infinity),
      bottom: headingGap,
    ),
    child: header(
      continued ? '$title · $continuedLabel' : title,
      first: first,
      continued: continued,
    ),
  );

  /// Category names wrap at spaces and existing hyphens. The line is split
  /// into tokens that join without word spacing, so a remaining break only
  /// falls inside a single word that cannot fit.
  static pw.Widget text(String title, pw.TextStyle style) => pw.Text(
    title,
    style: style.copyWith(wordSpacing: 0),
    lineSplitter: tokens,
  );

  static List<String> tokens(String line) {
    final parts = <String>[];
    final token = StringBuffer();
    for (var index = 0; index < line.length; index++) {
      final char = line[index];
      token.write(char);
      final space = char.trim().isEmpty;
      final hyphen = char == '-' && index + 1 < line.length;
      // A lone separator stays with the word that follows it.
      final separator = space && token.toString().trim() == '·';
      if ((space && !separator) || hyphen) {
        parts.add(token.toString());
        token.clear();
      }
    }
    if (token.isNotEmpty) parts.add(token.toString());
    return parts;
  }
}
