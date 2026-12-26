import '../theme/document_style.dart';

import 'package:pdf/widgets.dart' as pw;

import '../../features/work_experience/models/work_experience.dart';
import '../../shared/formatters/year_month_formatter.dart';

import 'experience_entry.dart';

// ==================================================
// SECTION: Work Experience Document Block
// ==================================================

abstract final class WorkExperienceBlock {
  static List<pw.Widget> build({
    DocumentStyle style = const DocumentStyle(),
    required List<WorkExperience> experiences,
  }) {
    final activeExperiences = experiences
        .where((experience) => experience.isActive)
        .toList();

    if (activeExperiences.isEmpty) {
      return [];
    }

    return [
      // SECTION: Section Title and First Experience

      pw.Inseparable(
        canSpan: false,

        child: pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,

          children: [
            pw.Text(
              style.label('Berufserfahrung', 'Work Experience'),

              style: style.heading,
            ),

            pw.SizedBox(height: DocumentStyle.headingGap),

            _buildExperience(activeExperiences.first, style),
          ],
        ),
      ),

      // SECTION: Remaining Work Experiences
      ...activeExperiences.skip(1).map((item) => _buildExperience(item, style)),
    ];
  }

  // ==================================================
  // SECTION: Build Work Experience
  // ==================================================

  static pw.Widget _buildExperience(
    WorkExperience experience,
    DocumentStyle style,
  ) {
    final entry = details(experience, style);
    return ExperienceEntry.build(
      style: style,
      title: entry.title,
      company: entry.company,
      period: entry.period,
      description: entry.description,
    );
  }

  static ExperienceDetails details(
    WorkExperience experience,
    DocumentStyle style,
  ) {
    final companyLine = experience.location.trim().isEmpty
        ? experience.company
        : '${experience.company} · ${experience.location}';

    final start = experience.startDate.toDisplayString();

    final end =
        experience.endDate?.toDisplayString() ??
        style.label('Heute', 'Present');

    final period = '$start – $end';

    return (
      title: experience.jobTitle,

      company: companyLine,

      period: period,

      description: experience.description,
    );
  }
}
