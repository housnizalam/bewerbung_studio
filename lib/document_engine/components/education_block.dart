import 'package:pdf/widgets.dart' as pw;

import '../../features/education/models/education_entry.dart';
import '../../shared/formatters/year_month_formatter.dart';

import 'experience_entry.dart';

// ==================================================
// SECTION: Education Block
// ==================================================

abstract final class EducationBlock {
  static List<pw.Widget> build({required List<EducationEntry> entries}) {
    final activeEntries = entries.where((entry) => entry.isActive).toList();

    if (activeEntries.isEmpty) {
      return [];
    }

    return [
      // ==================================================
      // SECTION: Heading & First Education Entry
      // ==================================================

      pw.Inseparable(
        canSpan: false,

        child: pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,

          children: [
            pw.Text(
              'Ausbildung & Weiterbildung',

              style: pw.TextStyle(fontSize: 18, fontWeight: pw.FontWeight.bold),
            ),

            pw.SizedBox(height: 12),

            _buildEntry(activeEntries.first),
          ],
        ),
      ),

      // ==================================================
      // SECTION: Remaining Education Entries
      // ==================================================
      ...activeEntries.skip(1).map(_buildEntry),
    ];
  }

  // ==================================================
  // SECTION: Education Entry Mapping
  // ==================================================

  static pw.Widget _buildEntry(EducationEntry entry) {
    final institution = [
      entry.institution,
      if (entry.location.trim().isNotEmpty) entry.location,
    ].join(' · ');

    final start = entry.startDate.toDisplayString();

    final end = entry.endDate?.toDisplayString() ?? 'Heute';

    final period = '$start – $end';

    return ExperienceEntry.build(
      title: entry.title,
      company: institution,
      period: period,
      description: entry.description,
    );
  }
}
