import 'package:pdf/widgets.dart' as pw;

import '../../features/skills/models/skill.dart';

// ==================================================
// SECTION: PDF Skills Block
// ==================================================

abstract final class SkillsBlock {
  // ==================================================
  // SECTION: Skills Layout
  // ==================================================

  static List<pw.Widget> build({required List<Skill> skills}) {
    if (skills.isEmpty) {
      return [];
    }

    return [
      // SECTION: Skills Header

      pw.Inseparable(
        canSpan: false,

        child: pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,

          children: [
            pw.Text(
              'Technische Kenntnisse',

              style: pw.TextStyle(fontSize: 18, fontWeight: pw.FontWeight.bold),
            ),

            pw.SizedBox(height: 12),

            pw.Bullet(text: skills.first.name),
          ],
        ),
      ),

      // SECTION: Remaining Skills
      for (final skill in skills.skip(1)) pw.Bullet(text: skill.name),

      pw.SizedBox(height: 24),
    ];
  }
}
