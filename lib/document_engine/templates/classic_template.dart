import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../components/cover_contacts.dart';

import '../../features/design/models/document_design.dart';
import '../models/document_data.dart';
import '../theme/document_style.dart';
import 'document_template.dart';
import 'additional_project_design.dart';
import '../components/contact_information_block.dart';
import '../components/document_pagination.dart';
import '../components/experience_entry.dart';
import '../components/resume_flow.dart';
import '../components/skill_category_block.dart';
import '../components/document_footer.dart';
import '../components/work_experience_block.dart';
import '../components/languages_block.dart';
import '../components/personal_information_block.dart';
import '../components/education_block.dart';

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
    return pw.Page(
      pageTheme: pw.PageTheme(
        pageFormat: PdfPageFormat.a4,
        theme: fonts,
        margin: pw.EdgeInsets.zero,
      ),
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
                  color: style.coverColor(
                    style.onPrimary,
                    background: style.primary,
                  ),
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
                              width: 194,
                              height: 248,
                              fit: pw.BoxFit.contain,
                            ),
                          ),
                          pw.SizedBox(height: 32),
                        ],
                        if (person.fullName.isNotEmpty)
                          pw.Text(
                            person.fullName,
                            textAlign: pw.TextAlign.center,
                            style: pw.TextStyle(
                              fontSize: 32,
                              fontWeight: pw.FontWeight.bold,
                              color: style.coverColor(
                                style.accent,
                                background: PdfColors.white,
                              ),
                            ),
                          ),
                        if (person.jobTitle.trim().isNotEmpty) ...[
                          pw.SizedBox(height: 12),
                          pw.Text(
                            person.jobTitle,
                            textAlign: pw.TextAlign.center,
                            style: pw.TextStyle(
                              fontSize: 18,
                              color: style.coverColor(
                                DocumentStyle.muted,
                                background: PdfColors.white,
                              ),
                            ),
                          ),
                        ],
                        pw.SizedBox(height: 28),
                        pw.Container(
                          width: 64,
                          height: 3,
                          color: style.primary,
                        ),
                        pw.SizedBox(height: 17),
                        coverContacts(
                          person,
                          documentStyle: style,
                          style: style.coverStyle(
                            DocumentStyle.body,
                            background: PdfColors.white,
                          ),
                          centered: true,
                        ),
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
    final person = data.personalData;
    final contacts = ContactInformationBlock.fields(person, style).toList();
    final photo = data.photoBytes == null
        ? null
        : pw.MemoryImage(data.photoBytes!);
    final compactIdentity =
        person.fullName.length < 130 &&
        person.jobTitle.length < 130 &&
        contacts.every((item) => item.$2.length < 220);
    Iterable<ResumeGroup> section(
      String title,
      Iterable<List<ResumePart>> entries,
    ) sync* {
      var first = true;
      for (final entry in entries) {
        yield ResumeGroup(
          [
            if (first)
              ResumePart.text(title, style.heading, keepWithNext: true),
            if (first) ResumePart(pw.SizedBox(height: 8), keepWithNext: true),
            ...entry,
          ],
          gap: first
              ? DocumentStyle.sectionGap
              : title ==
                        style.label(
                          'Technische Kenntnisse',
                          'Technical Skills',
                        ) ||
                    title == style.label('Sprachkenntnisse', 'Languages')
              ? DocumentStyle.skillGap
              : DocumentStyle.entryGap,
          sectionTitle: title,
        );
        first = false;
      }
    }

    List<ResumePart> experience(ExperienceDetails entry) => [
      ResumePart.text(
        entry.title,
        style.title(13),
        keepWithNext: true,
        rule: style.primary,
      ),
      ResumePart.text(
        entry.period,
        style.metadata,
        gap: DocumentStyle.entryDetailGap,
        keepWithNext: true,
        rule: style.primary,
      ),
      if (entry.company.trim().isNotEmpty)
        ResumePart.text(
          entry.company,
          style.prose,
          gap: DocumentStyle.entryDetailGap,
          keepWithNext: entry.description.trim().isNotEmpty,
          rule: style.primary,
        ),
      if (entry.description.trim().isNotEmpty)
        ...ResumePart.paragraphs(
          entry.description,
          style.prose,
          gap: DocumentStyle.entryDetailGap,
          rule: style.primary,
        ),
    ];

    final main = [
      ResumeGroup([
        ResumePart.text(
          style.label('LEBENSLAUF', 'CURRICULUM VITAE'),
          style.title(12).copyWith(letterSpacing: 2),
          keepWithNext: true,
        ),
        if (compactIdentity)
          ResumePart(
            PersonalInformationBlock.build(
              data: person,
              photo: photo,
              style: style,
            ),
            gap: 12,
          )
        else if (person.fullName.isNotEmpty)
          ResumePart.text(
            person.fullName,
            style.title(24),
            gap: 12,
            keepWithNext: true,
          ),
        if (!compactIdentity && person.jobTitle.trim().isNotEmpty)
          ResumePart.text(
            person.jobTitle,
            style.prose.copyWith(fontSize: 16),
            gap: 7,
          ),
      ]),
      if (!compactIdentity && photo != null)
        ResumeGroup([
          ResumePart(
            pw.Align(
              alignment: pw.Alignment.centerRight,
              child: pw.Image(
                photo,
                width: 110,
                height: 140,
                fit: pw.BoxFit.contain,
              ),
            ),
          ),
        ], gap: 8),
      if (!compactIdentity)
        for (final (label, value, link) in contacts)
          ResumeGroup([
            ResumePart.text('$label · $value', style.prose, link: link),
          ], gap: 5),
      ResumeGroup([
        ResumePart(pw.Divider(color: style.primary, thickness: 1.2)),
      ], gap: 12),
      if (person.summary.trim().isNotEmpty)
        ...section(style.label('Kurzprofil', 'Profile'), [
          ResumePart.paragraphs(person.summary, style.prose),
        ]),
      ...section(
        style.label('Berufserfahrung', 'Work Experience'),
        data.experiences.map(
          (item) => experience(WorkExperienceBlock.details(item, style)),
        ),
      ),
    ];
    final capabilities = [
      ...section(
        style.label('Technische Kenntnisse', 'Technical Skills'),
        DocumentPagination.skillGroups(
          data.skillGroups,
          style.prose,
          block: _categoryBlock(style),
          bullets: true,
        ),
      ),
      ...section(
        style.label('Sprachkenntnisse', 'Languages'),
        data.languages.map(
          (item) => [
            ResumePart.text(
              '${item.name} · ${LanguagesBlock.levelLabel(item.level, style)}',
              style.prose,
            ),
          ],
        ),
      ),
    ];
    final education = [
      ...section(
        style.label('Ausbildung & Weiterbildung', 'Education & Training'),
        data.educationEntries.map(
          (item) => experience(EducationBlock.details(item, style)),
        ),
      ),
      if (data.educationEntries.isNotEmpty) ...capabilities,
    ];
    final pagination = DocumentPagination();
    const projectDesign = AdditionalProjectDesign.classic;
    final resumeTheme = letterTheme(fonts, style);
    return pw.MultiPage(
      pageTheme: resumeTheme.copyWith(
        buildBackground: (context) => pagination.isPortfolio(context)
            ? pw.FullPage(
                ignoreMargins: true,
                child: pw.CustomPaint(
                  size: PdfPoint(
                    PdfPageFormat.a4.width,
                    PdfPageFormat.a4.height,
                  ),
                  painter: (canvas, size) => projectDesign.paint(
                    canvas,
                    size,
                    style,
                    primaryInk: style.accent,
                    panel: style.accent,
                    accent: style.primary,
                  ),
                ),
              )
            : resumeTheme.buildBackground!(context),
      ),
      footer: (context) => DocumentFooter.build(context, style: style),
      build: (context) => pagination.build(
        context,
        style: style,
        margin: DocumentStyle.margin,
        resume: data.educationEntries.isEmpty
            ? [...main, ...capabilities]
            : main,
        education: education,
        additional: DocumentPagination.additional(
          data,
          style,
          style.subheading,
          style.prose,
          section,
        ),
        projects: DocumentPagination.projects(
          data,
          style,
          style.subheading,
          style.prose,
          DocumentPagination.separated(section),
          appearance: projectDesign.appearance(
            style,
            primaryInk: style.accent,
            panel: style.accent,
            accent: style.primary,
            type: style.heading,
          ),
        ),
      ),
    );
  }

  // SECTION: Skill category headings keep the plain Classic separators.
  SkillCategoryBlock _categoryBlock(DocumentStyle style) => SkillCategoryBlock(
    continuedLabel: style.label('Fortsetzung', 'Continued'),
    headingGap: 6,
    header: (title, {required first, required continued}) => pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        if (!first) ...[
          pw.Container(height: .6, color: DocumentStyle.rule),
          pw.SizedBox(height: 6),
        ],
        SkillCategoryBlock.text(
          title,
          style.title(12).copyWith(letterSpacing: .2),
        ),
      ],
    ),
  );
}
