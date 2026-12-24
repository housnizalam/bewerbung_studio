import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../../features/design/models/document_design.dart';
import '../models/document_data.dart';
import '../theme/document_style.dart';
import 'document_template.dart';
import '../components/personal_information_block.dart';
import '../components/document_footer.dart';
import '../components/work_experience_block.dart';
import '../components/profile_summary_block.dart';
import '../components/skills_block.dart';
import '../components/languages_block.dart';
import '../components/education_block.dart';
import '../components/projects_block.dart';
import '../components/custom_sections_block.dart';

// SECTION: Classic — single column with a recurring accent rule
class ClassicTemplate implements DocumentTemplate {
  const ClassicTemplate();
  @override
  String get id => DocumentDesign.classicId;
  @override
  String get name => 'Classic';
  @override
  int get defaultColor => DocumentDesign.classicColor;

  @override
  pw.PageTheme letterTheme(pw.ThemeData fonts, DocumentStyle style) =>
      pw.PageTheme(
        pageFormat: PdfPageFormat.a4,
        margin: DocumentStyle.margin,
        theme: fonts,
        buildBackground: (_) => pw.FullPage(
          ignoreMargins: true,
          child: pw.Container(
            color: PdfColors.white,
            alignment: pw.Alignment.topLeft,
            child: pw.Container(height: 9, color: style.primary),
          ),
        ),
      );

  @override
  pw.Page cover(DocumentData data, pw.ThemeData fonts, DocumentStyle style) {
    final person = data.personalData;
    final contacts = [
      person.email,
      person.phone,
      person.website,
    ].map((s) => s.trim()).where((s) => s.isNotEmpty);
    final location = [
      person.postalCode,
      person.city,
      person.country,
    ].map((s) => s.trim()).where((s) => s.isNotEmpty).join(' ');
    return pw.Page(
      pageFormat: PdfPageFormat.a4,
      theme: fonts,
      margin: pw.EdgeInsets.zero,
      build: (_) => pw.Container(
        color: PdfColors.white,
        child: pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.stretch,
          children: [
            pw.Container(
              color: style.primary,
              padding: const pw.EdgeInsets.symmetric(
                horizontal: 56,
                vertical: 48,
              ),
              child: pw.Text(
                style.label('BEWERBUNG', 'APPLICATION'),
                textAlign: pw.TextAlign.center,
                style: pw.TextStyle(
                  color: style.onPrimary,
                  fontWeight: pw.FontWeight.bold,
                  fontSize: 21,
                  letterSpacing: 4,
                ),
              ),
            ),
            pw.Expanded(
              child: pw.Center(
                child: pw.FittedBox(
                  fit: pw.BoxFit.scaleDown,
                  child: pw.SizedBox(
                    width: 470,
                    child: pw.Column(
                      mainAxisSize: pw.MainAxisSize.min,
                      children: [
                        if (data.photoBytes != null) ...[
                          pw.Container(
                            padding: const pw.EdgeInsets.all(6),
                            decoration: pw.BoxDecoration(
                              border: pw.Border.all(color: DocumentStyle.rule),
                            ),
                            child: pw.Image(
                              pw.MemoryImage(data.photoBytes!),
                              width: 170,
                              height: 218,
                              fit: pw.BoxFit.contain,
                            ),
                          ),
                          pw.SizedBox(height: 32),
                        ],
                        if (person.fullName.isNotEmpty)
                          pw.Text(
                            person.fullName,
                            textAlign: pw.TextAlign.center,
                            style: style.title(32),
                          ),
                        if (person.jobTitle.trim().isNotEmpty) ...[
                          pw.SizedBox(height: 12),
                          pw.Text(
                            person.jobTitle,
                            textAlign: pw.TextAlign.center,
                            style: const pw.TextStyle(
                              fontSize: 18,
                              color: DocumentStyle.muted,
                            ),
                          ),
                        ],
                        pw.SizedBox(height: 28),
                        pw.Container(
                          width: 64,
                          height: 3,
                          color: style.primary,
                        ),
                        if (location.isNotEmpty) ...[
                          pw.SizedBox(height: 20),
                          pw.Text(
                            location,
                            style: DocumentStyle.body,
                            textAlign: pw.TextAlign.center,
                          ),
                        ],
                        for (final value in contacts) ...[
                          pw.SizedBox(height: 8),
                          pw.Text(
                            value,
                            style: DocumentStyle.body,
                            textAlign: pw.TextAlign.center,
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
            ),
            pw.Container(height: 9, color: style.primary),
          ],
        ),
      ),
    );
  }

  @override
  pw.MultiPage resume(
    DocumentData data,
    pw.ThemeData fonts,
    DocumentStyle style,
  ) {
    final personal = data.personalData;
    final photo = data.photoBytes == null
        ? null
        : pw.MemoryImage(data.photoBytes!);
    pw.Widget footer(pw.Context context) =>
        DocumentFooter.build(context, style: style);
    return pw.MultiPage(
      pageTheme: letterTheme(fonts, style),
      footer: footer,
      maxPages:
          30 +
          data.customSections.fold<int>(0, (limit, item) {
            final size = (item.title.length + item.text.length) ~/ 500;
            return size > limit ? size : limit;
          }),
      build: (_) => [
        pw.Text(
          style.label('LEBENSLAUF', 'CURRICULUM VITAE'),
          style: style.title(12).copyWith(letterSpacing: 2),
        ),
        pw.SizedBox(height: DocumentStyle.headingGap),
        PersonalInformationBlock.build(
          data: personal,
          photo: photo,
          style: style,
        ),
        pw.SizedBox(height: DocumentStyle.headingGap),
        pw.Divider(color: style.primary, thickness: 1.2),
        pw.SizedBox(height: DocumentStyle.headingGap),
        ...ProfileSummaryBlock.build(summary: personal.summary, style: style),
        ...SkillsBlock.build(skills: data.skills, style: style),
        ...LanguagesBlock.build(languages: data.languages, style: style),
        ...WorkExperienceBlock.build(
          experiences: data.experiences,
          style: style,
        ),
        ...EducationBlock.build(entries: data.educationEntries, style: style),
        ...ProjectsBlock.build(
          projects: data.projects,
          projectImages: data.projectImages,
          style: style,
        ),
        ...CustomSectionsBlock.build(
          sections: data.customSections,
          languageCode: data.languageCode,
          margin: DocumentStyle.margin,
          footer: footer,
          style: style,
        ),
      ],
    );
  }
}
