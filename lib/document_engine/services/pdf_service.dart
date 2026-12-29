import 'dart:typed_data';

import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../../features/design/models/document_design.dart';
import '../../features/personal_data/models/personal_data.dart';
import '../../features/work_experience/models/work_experience.dart';
import '../../features/skills/models/skill.dart';
import '../../features/languages/models/language.dart';
import '../../features/education/models/education_entry.dart';
import '../../features/projects/models/project_entry.dart';
import '../../features/custom_sections/models/custom_section.dart';
import '../components/cover_letter_document.dart';
import '../components/document_footer.dart';
import '../models/document_data.dart';
import '../templates/template_registry.dart';
import '../theme/document_style.dart';
import '../theme/document_theme.dart';
import 'certificate_document.dart';
import 'custom_cover_document.dart';
import 'pdf_merge_service.dart';

// SECTION: Template-independent ordering and PDF assembly
typedef GeneratedPdf = ({Uint8List bytes, bool multiple, bool lowContrast});

class PdfService {
  Future<GeneratedPdf> generate(
    DocumentData data,
    DocumentDesign design, {
    Uint8List? customPage,
    List<({Uint8List bytes, int pages})> certificates = const [],
    void Function(int)? onLetterPages,
  }) async {
    final template = TemplateRegistry.resolve(design.templateId);
    final fonts = await DocumentTheme.create();
    PdfColor? override(DocumentColorRole role) {
      final value = design.colorOverride(role);
      return value == null ? null : PdfColor.fromInt(value);
    }

    final secondary =
        TemplateRegistry.palette(template.id)
            .containsKey(DocumentColorRole.secondary)
        ? override(DocumentColorRole.secondary)
        : null;
    var lowContrast = false;
    final style = DocumentStyle(
      primary: PdfColor.fromInt(design.primary),
      secondary: secondary,
      customPalette:
          design.primary != template.defaultColor || secondary != null,
      coverText: override(DocumentColorRole.coverText),
      headingText: override(DocumentColorRole.headingText),
      bodyText: override(DocumentColorRole.bodyText),
      paper: switch (template.id) {
        'executive' => const PdfColor.fromInt(0xfff8f4eb),
        'creative' || 'elegant' => const PdfColor.fromInt(0xfffaf5eb),
        _ => PdfColors.white,
      },
      onLowContrast: () => lowContrast = true,
      language: data.languageCode,
      precedingPages: design.mode == CoverMode.custom ? 1 : 0,
      followingPages: certificates.fold(0, (total, item) => total + item.pages),
    );
    final document = pw.Document();
    final custom = design.mode == CoverMode.custom;
    if (custom && customPage == null) throw CoverError.unreadable;
    if (design.mode == CoverMode.template) {
      document.addPage(template.cover(data, fonts, style));
    }
    final letterPages = CoverLetterDocument.add(
      document,
      fonts,
      pageTheme: DocumentFooter.numbered(
        template.letterTheme(fonts, style),
        style,
      ),
      text: data.coverLetter,
      name: data.signatureName,
      signature: data.signaturePng,
      textColor: style.bodyText != null && data.coverLetter.trim().isNotEmpty
          ? style.bodyColor(PdfColors.black)
          : null,
    );
    onLetterPages?.call(letterPages);
    document.addPage(template.resume(data, fonts, style));
    final generated = await document.save();
    if (!custom && certificates.isEmpty) {
      return (
        bytes: generated,
        multiple: letterPages > 1,
        lowContrast: lowContrast,
      );
    }

    final expected =
        document.document.pdfPageList.pages.length +
        (custom ? 1 : 0) +
        certificates.fold<int>(0, (n, item) => n + item.pages);
    final bytes = await PdfMergeService().merge(
      mainDocument: custom ? customPage! : generated,
      attachments: [
        if (custom) generated,
        for (final attachment in certificates) attachment.bytes,
      ],
    );
    if (await CertificateDocument.pageCount(bytes) != expected) {
      throw StateError('Incomplete PDF');
    }
    return (bytes: bytes, multiple: letterPages > 1, lowContrast: lowContrast);
  }

  // SECTION: Compatibility entry point for callers without design preferences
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
    return (await generate(
      DocumentData(
        personalData: personalData,
        coverLetter: coverLetter,
        signatureName: signatureName,
        signaturePng: signaturePng,
        skills: skills,
        languages: languages,
        experiences: experiences,
        educationEntries: educationEntries,
        projects: projects,
        customSections: customSections,
        languageCode: languageCode,
        projectImages: projectImages,
        photoBytes: photoBytes,
      ),
      const DocumentDesign(),
      onLetterPages: onLetterPages,
    )).bytes;
  }
}
