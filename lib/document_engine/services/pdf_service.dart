import '../components/cover_letter_document.dart';

import 'dart:typed_data';

import '../../features/personal_data/models/personal_data.dart';
import '../components/personal_information_block.dart';

import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../components/document_footer.dart';
import '../../features/work_experience/models/work_experience.dart';
import '../components/work_experience_block.dart';
import '../theme/document_theme.dart';
import '../components/profile_summary_block.dart';
import '../../features/skills/models/skill.dart';
import '../components/skills_block.dart';
import '../../features/languages/models/language.dart';
import '../components/languages_block.dart';
import '../../features/education/models/education_entry.dart';
import '../components/education_block.dart';
import '../../features/projects/models/project_entry.dart';
import '../components/projects_block.dart';
import '../../features/custom_sections/models/custom_section.dart';
import '../components/custom_sections_block.dart';

// ==================================================
// SECTION: PDF Generation Service
// ==================================================

class PdfService {
  // ==================================================
  // SECTION: Technical Prototype
  // ==================================================

  Future<Uint8List> generatePrototype({
    required PersonalData personalData,
    String coverLetter = '',
    void Function(int)? onLetterPages,
    String signatureName = '',
    Uint8List? signaturePng,
    required List<Skill> skills,
    List<Language> languages = const [],
    List<WorkExperience> experiences = const [],
    List<EducationEntry> educationEntries = const [],
    List<ProjectEntry> projects = const [],
    List<CustomSection> customSections = const [],
    String languageCode = 'de',
    Map<String, Uint8List> projectImages = const {},
    Uint8List? photoBytes,
  }) async {
    final theme = await DocumentTheme.create();

    // SECTION: Optional Profile Photo

    final photo = photoBytes == null ? null : pw.MemoryImage(photoBytes);

    final document = pw.Document();
    const margin = pw.EdgeInsets.all(2 * PdfPageFormat.cm);
    const footer = DocumentFooter.build;

    // SECTION: Letter precedes the professional document
    final letterPages = CoverLetterDocument.add(
      document,
      theme,
      text: coverLetter,
      name: signatureName,
      signature: signaturePng,
    );
    onLetterPages?.call(letterPages);
    document.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        theme: theme,

        margin: margin,

        // MultiPage counts consecutive pages occupied by a single widget.
        // Leave headroom for long user-entered paragraphs in debug builds.
        maxPages:
            30 +
            customSections.fold<int>(0, (limit, section) {
              final size = (section.title.length + section.text.length) ~/ 500;
              return section.isActive && size > limit ? size : limit;
            }),

        // ==================================================
        // SECTION: Page Footer
        // ==================================================
        footer: footer,

        // ==================================================
        // SECTION: Document Content
        // ==================================================
        build: (context) => [
          _buildTitle(),

          pw.SizedBox(height: 24),

          PersonalInformationBlock.build(data: personalData, photo: photo),

          pw.SizedBox(height: 24),

          // ==================================================
          // SECTION: Profile Summary
          // ==================================================
          ...ProfileSummaryBlock.build(summary: personalData.summary),

          // ==================================================
          // SECTION: Technical Skills
          // ==================================================
          ...SkillsBlock.build(skills: skills),

          // ==================================================
          // SECTION: Language Skills
          // ==================================================
          ...LanguagesBlock.build(languages: languages),

          // ==================================================
          // SECTION: Work Experience
          // ==================================================
          ...WorkExperienceBlock.build(experiences: experiences),

          // ==================================================
          // SECTION: Education & Training
          // ==================================================
          ...EducationBlock.build(entries: educationEntries),

          // ==================================================
          // SECTION: Projects
          // ==================================================
          ...ProjectsBlock.build(
            projects: projects,
            projectImages: projectImages,
          ),

          // SECTION: Custom Sections
          ...CustomSectionsBlock.build(
            sections: customSections,
            languageCode: languageCode,
            margin: margin,
            footer: footer,
          ),
        ],
      ),
    );

    return document.save();
  }

  // ==================================================
  // SECTION: Document Title
  // ==================================================

  pw.Widget _buildTitle() {
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Text(
          'Bewerbung',
          style: pw.TextStyle(
            fontSize: 32,
            fontWeight: pw.FontWeight.bold,
            color: PdfColors.blue800,
          ),
        ),

        pw.SizedBox(height: 12),

        pw.Divider(color: PdfColors.blue800),
      ],
    );
  }
}
