import '../../cover_letter/models/cover_letter.dart';
import '../../cover_letter/providers/cover_letter_provider.dart';

import 'dart:math' as math;
import 'dart:typed_data';

import 'package:flutter/material.dart';

import '../../../document_engine/services/certificate_document.dart';
import '../../certificates/providers/certificates_provider.dart';

import 'package:pdf/pdf.dart';
import 'package:printing/printing.dart';

import '../../../core/theme/app_dimensions.dart';
import '../../../document_engine/services/pdf_service.dart';
import '../../../document_engine/services/pdf_merge_service.dart';
import '../../../document_engine/services/pdf_export_service.dart';
import '../../../l10n/app_localizations.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../personal_data/providers/personal_data_provider.dart';
import '../../skills/providers/skills_provider.dart';
import '../../languages/providers/languages_provider.dart';
import '../../work_experience/providers/work_experience_provider.dart';
import '../../education/providers/education_provider.dart';
import '../../projects/providers/projects_provider.dart';
import '../../custom_sections/providers/custom_sections_provider.dart';

// ==================================================
// SECTION: PDF Export Page
// ==================================================

class PdfExportPage extends ConsumerStatefulWidget {
  const PdfExportPage({super.key});

  @override
  ConsumerState<PdfExportPage> createState() => _PdfExportPageState();
}

class _PdfExportPageState extends ConsumerState<PdfExportPage> {
  final _exportService = PdfExportService();

  late Future<({Uint8List bytes, bool multiple})> _documentFuture;
  String? _pdfLanguage;

  bool _isSaving = false;

  // ==================================================
  // SECTION: Lifecycle
  // ==================================================

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final language = Localizations.localeOf(context).languageCode;
    if (_pdfLanguage != language) {
      _pdfLanguage = language;
      _documentFuture = _generateMergedPrototype(language);
    }
  }

  // ==================================================
  // SECTION: Merged PDF Prototype
  // ==================================================

  Future<({Uint8List bytes, bool multiple})> _generateMergedPrototype(
    String language,
  ) async {
    final pdfService = PdfService();
    final mergeService = PdfMergeService();

    // ==================================================
    // SECTION: Load Saved Personal Data
    // ==================================================

    final personalData = await ref.read(personalDataProvider.future);

    if (!mounted) {
      throw StateError('PDF export page was closed.');
    }

    // ==================================================
    // SECTION: Load Saved Profile Photo
    // ==================================================

    Uint8List? photoBytes;

    if (personalData.photoPath.isNotEmpty) {
      final photoService = ref.read(profilePhotoServiceProvider);

      final photoFile = photoService.resolvePhoto(personalData.photoPath);

      photoBytes = await photoFile.readAsBytes();
    }

    // ==================================================
    // SECTION: Load Saved Skills
    // ==================================================

    if (!mounted) {
      throw StateError('PDF export page was closed.');
    }

    final skillsState = await ref.read(skillsProvider.future);

    final activeSkills = skillsState.activeSavedSkills;

    // ==================================================
    // SECTION: Load Saved Languages
    // ==================================================

    if (!mounted) {
      throw StateError('PDF export page was closed.');
    }

    final languagesState = await ref.read(languagesProvider.future);

    final activeLanguages = languagesState.activeSavedLanguages;
    // ==================================================
    // SECTION: Load Saved Work Experience
    // ==================================================

    if (!mounted) {
      throw StateError('PDF export page was closed.');
    }

    final workExperienceState = await ref.read(workExperienceProvider.future);

    if (!mounted) {
      throw StateError('PDF export page was closed.');
    }

    final activeExperiences = workExperienceState.activeSavedExperiences;

    // ==================================================
    // SECTION: Load Saved Education
    // ==================================================

    if (!mounted) {
      throw StateError('PDF export page was closed.');
    }

    final educationState = await ref.read(educationProvider.future);

    if (!mounted) {
      throw StateError('PDF export page was closed.');
    }

    final activeEducation = educationState.activeSavedEntries;

    // ==================================================
    // SECTION: Load Saved Projects
    // ==================================================

    if (!mounted) {
      throw StateError('PDF export page was closed.');
    }

    final projectsState = await ref.read(projectsProvider.future);

    if (!mounted) {
      throw StateError('PDF export page was closed.');
    }

    final activeProjects = projectsState.activeSavedProjects;

    // ==================================================
    // SECTION: Load Project Images
    // ==================================================

    final projectImages = <String, Uint8List>{};

    for (final project in activeProjects) {
      if (!mounted) {
        throw StateError('PDF export page was closed.');
      }

      if (!project.hasImage) {
        continue;
      }

      try {
        final imageService = ref.read(projectImageServiceProvider);

        final bytes = await imageService.readImage(project.imagePath);

        projectImages[project.id] = bytes;
      } catch (error) {
        debugPrint('Project image loading failed: $error');
      }
    }

    if (!mounted) {
      throw StateError('PDF export page was closed.');
    }

    // ==================================================
    // SECTION: Generate Main Document
    // ==================================================
    final sections = await ref.read(customSectionsProvider.future);
    if (!mounted) throw StateError('Export closed');
    final letter = (await ref.read(coverLetterProvider.future)).saved;
    if (!mounted) throw StateError('Export closed');
    final signature = letter.trim().isEmpty
        ? null
        : await ref.read(signatureProvider.future);
    if (signature?.missing == true) throw const SignatureUnavailable();
    var multiple = false;
    final mainDocument = await pdfService.generatePrototype(
      onLetterPages: (pages) => multiple = pages > 1,
      coverLetter: letter,
      signatureName: signature?.name ?? '',
      signaturePng: signature?.png,
      personalData: personalData,

      skills: activeSkills,
      languages: activeLanguages,
      experiences: activeExperiences,
      educationEntries: activeEducation,

      projects: activeProjects,
      customSections: sections.activeSavedCustomSections,
      languageCode: language,
      projectImages: projectImages,

      photoBytes: photoBytes,
    );

    // ==================================================
    // SECTION: Saved certificate attachments
    if (!mounted) throw StateError('Export closed');
    final files = ref.read(certificateFilesProvider);
    final saved = await ref.read(certificatesProvider.future);
    final attachments = <Uint8List>[];
    var expected = 0;
    for (final item in saved.activeSavedCertificates) {
      try {
        final document = await CertificateDocument.prepare(
          item.filename,
          await files.read(item),
        );
        attachments.add(document.bytes);
        expected += document.pages;
      } catch (_) {
        throw CertificateReadException(item.displayTitle);
      }
    }
    if (attachments.isEmpty) return (bytes: mainDocument, multiple: multiple);
    expected += await CertificateDocument.pageCount(mainDocument);
    final merged = await mergeService.merge(
      mainDocument: mainDocument,
      attachments: attachments,
    );
    if (await CertificateDocument.pageCount(merged) != expected) {
      throw StateError('Incomplete PDF');
    }
    return (bytes: merged, multiple: multiple);
  }

  // ==================================================
  // SECTION: Save PDF
  // ==================================================

  Future<void> _savePdf(Uint8List bytes) async {
    if (_isSaving) return;

    setState(() {
      _isSaving = true;
    });

    try {
      final filePath = await _exportService.savePdf(
        bytes: bytes,
        suggestedName: 'Bewerbung.pdf',
      );

      if (!mounted || filePath == null) return;

      final l10n = AppLocalizations.of(context)!;

      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(l10n.pdfSaved)));
    } catch (error) {
      debugPrint('PDF export failed: $error');

      if (!mounted) return;

      final l10n = AppLocalizations.of(context)!;

      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(l10n.pdfSaveError)));
    } finally {
      if (mounted) {
        setState(() {
          _isSaving = false;
        });
      }
    }
  }

  // ==================================================
  // SECTION: Page Content
  // ==================================================

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return FutureBuilder<({Uint8List bytes, bool multiple})>(
      key: ValueKey(_pdfLanguage),
      future: _documentFuture,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          final error = snapshot.error;
          if (error is SignatureUnavailable) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(AppDimensions.spacingLg),
                child: Text(l10n.signatureMissing, textAlign: TextAlign.center),
              ),
            );
          }
          return Center(
            child: Text(
              error is CertificateReadException
                  ? '${error.title}\n${l10n.certificateError}'
                  : l10n.pdfLoadError,
            ),
          );
        }

        if (!snapshot.hasData) {
          return Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const CircularProgressIndicator(),
                const SizedBox(height: AppDimensions.spacingMd),
                Text(l10n.pdfLoading),
              ],
            ),
          );
        }

        final bytes = snapshot.requireData.bytes;

        return Column(
          children: [
            if (snapshot.requireData.multiple)
              Padding(
                padding: const EdgeInsets.all(AppDimensions.spacingSm),
                child: Text(l10n.letterOverflow, textAlign: TextAlign.center),
              ),
            Expanded(child: _buildPreview(bytes)),

            _buildExportToolbar(context, bytes),
          ],
        );
      },
    );
  }

  // ==================================================
  // SECTION: Export Toolbar
  // ==================================================

  Widget _buildExportToolbar(BuildContext context, Uint8List bytes) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);

    return Container(
      color: theme.colorScheme.surface,
      padding: const EdgeInsets.all(AppDimensions.spacingMd),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          ElevatedButton.icon(
            onPressed: _isSaving ? null : () => _savePdf(bytes),

            icon: const Icon(Icons.save_outlined),

            label: Text(l10n.savePdf),
          ),
        ],
      ),
    );
  }

  // ==================================================
  // SECTION: Responsive PDF Preview
  // ==================================================

  Widget _buildPreview(Uint8List bytes) {
    const pageFormat = PdfPageFormat.a4;
    const spacing = AppDimensions.spacingMd;

    return LayoutBuilder(
      builder: (context, constraints) {
        final availableHeight = constraints.maxHeight - (spacing * 2);

        final availableWidth = constraints.maxWidth - (spacing * 2);

        final aspectRatio = pageFormat.width / pageFormat.height;

        final maxPageWidth = math.max(
          1.0,
          math.min(availableWidth, availableHeight * aspectRatio),
        );

        return PdfPreview(
          build: (format) async => bytes,

          initialPageFormat: pageFormat,

          // ==================================================
          // SECTION: Fit Page Layout
          // ==================================================
          maxPageWidth: maxPageWidth,
          dpi: 200,

          padding: EdgeInsets.zero,

          previewPageMargin: const EdgeInsets.all(spacing),

          useActions: false,
          canChangePageFormat: false,
          canChangeOrientation: false,
          canDebug: false,

          allowPrinting: false,
          allowSharing: false,
        );
      },
    );
  }
}
