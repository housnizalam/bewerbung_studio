import '../theme/document_style.dart';

import 'package:pdf/widgets.dart' as pw;

import '../../features/education/models/education_entry.dart';
import '../../shared/formatters/year_month_formatter.dart';

import 'experience_entry.dart';

// ==================================================
// SECTION: Education Block
// ==================================================

abstract final class EducationBlock {
  static List<pw.Widget> build({
    DocumentStyle style = const DocumentStyle(),
    required List<EducationEntry> entries,
  }) {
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
              style.label('Ausbildung & Weiterbildung', 'Education & Training'),

              style: style.heading,
            ),

            pw.SizedBox(height: DocumentStyle.headingGap),

            _buildEntry(activeEntries.first, style),
          ],
        ),
      ),

      // ==================================================
      // SECTION: Remaining Education Entries
      // ==================================================
      ...activeEntries.skip(1).map((item) => _buildEntry(item, style)),
    ];
  }

  // ==================================================
  // SECTION: Education Entry Mapping
  // ==================================================

  static pw.Widget _buildEntry(EducationEntry entry, DocumentStyle style) {
    final details = EducationBlock.details(entry, style);
    return ExperienceEntry.build(
      style: style,
      title: details.title,
      company: details.company,
      period: details.period,
      description: details.description,
    );
  }

  static ExperienceDetails details(EducationEntry entry, DocumentStyle style) {
    final institution = [
      entry.institution,
      if (entry.location.trim().isNotEmpty) entry.location,
    ].join(' · ');

    final start = entry.startDate.toDisplayString();

    final end =
        entry.endDate?.toDisplayString() ?? style.label('Heute', 'Present');

    final period = '$start – $end';

    return (
      title: entry.title,
      company: institution,
      period: period,
      description: entry.description,
    );
  }
}
