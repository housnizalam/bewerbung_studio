import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../document_engine/models/document_data.dart';
import '../../../document_engine/services/certificate_document.dart';
import '../../cover_letter/models/cover_letter.dart';
import '../../cover_letter/providers/cover_letter_provider.dart';
import '../../certificates/providers/certificates_provider.dart';
import '../../personal_data/providers/personal_data_provider.dart';
import '../../skills/providers/skills_provider.dart';
import '../../languages/providers/languages_provider.dart';
import '../../work_experience/providers/work_experience_provider.dart';
import '../../education/providers/education_provider.dart';
import '../../projects/providers/projects_provider.dart';
import '../../custom_sections/providers/custom_sections_provider.dart';

// SECTION: Shared saved data for Design preview and final export
Future<DocumentData> loadSavedDocument(WidgetRef ref, String language) async {
  // SECTION: Load Saved Personal Data

  final personalData = await ref.read(personalDataProvider.future);

  if (!ref.context.mounted) {
    throw StateError('PDF export page was closed.');
  }

  // SECTION: Load Saved Profile Photo

  Uint8List? photoBytes;

  if (personalData.photoPath.isNotEmpty) {
    final photoService = ref.read(profilePhotoServiceProvider);

    final photoFile = photoService.resolvePhoto(personalData.photoPath);

    photoBytes = await photoFile.readAsBytes();
  }

  // SECTION: Load Saved Skills

  if (!ref.context.mounted) {
    throw StateError('PDF export page was closed.');
  }

  final skillsState = await ref.read(skillsProvider.future);

  final activeSkills = skillsState.activeSavedSkills;

  final skillCategories = skillsState.savedCategories;

  // SECTION: Load Saved Languages

  if (!ref.context.mounted) {
    throw StateError('PDF export page was closed.');
  }

  final languagesState = await ref.read(languagesProvider.future);

  final activeLanguages = languagesState.activeSavedLanguages;
  // SECTION: Load Saved Work Experience

  if (!ref.context.mounted) {
    throw StateError('PDF export page was closed.');
  }

  final workExperienceState = await ref.read(workExperienceProvider.future);

  if (!ref.context.mounted) {
    throw StateError('PDF export page was closed.');
  }

  final activeExperiences = workExperienceState.activeSavedExperiences;

  // SECTION: Load Saved Education

  if (!ref.context.mounted) {
    throw StateError('PDF export page was closed.');
  }

  final educationState = await ref.read(educationProvider.future);

  if (!ref.context.mounted) {
    throw StateError('PDF export page was closed.');
  }

  final activeEducation = educationState.activeSavedEntries;

  // SECTION: Load Saved Projects

  if (!ref.context.mounted) {
    throw StateError('PDF export page was closed.');
  }

  final projectsState = await ref.read(projectsProvider.future);

  if (!ref.context.mounted) {
    throw StateError('PDF export page was closed.');
  }

  final activeProjects = projectsState.activeSavedProjects;

  // SECTION: Load Project Images

  final projectImages = <String, Uint8List>{};

  for (final project in activeProjects) {
    if (!ref.context.mounted) {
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

  if (!ref.context.mounted) {
    throw StateError('PDF export page was closed.');
  }

  // SECTION: Generate Main Document
  final sections = await ref.read(customSectionsProvider.future);
  if (!ref.context.mounted) throw StateError('Export closed');
  final letter = (await ref.read(coverLetterProvider.future)).saved;
  if (!ref.context.mounted) throw StateError('Export closed');
  final signature = letter.trim().isEmpty
      ? null
      : await ref.read(signatureProvider.future);
  if (signature?.missing == true) throw const SignatureUnavailable();

  return DocumentData(
    coverLetter: letter,
    signatureName: signature?.name ?? '',
    signaturePng: signature?.png,
    personalData: personalData,

    skills: activeSkills,
    skillCategories: skillCategories,
    languages: activeLanguages,
    experiences: activeExperiences,
    educationEntries: activeEducation,

    projects: activeProjects,
    customSections: sections.activeSavedCustomSections,
    languageCode: language,
    projectImages: projectImages,

    photoBytes: photoBytes,
  );
}

Future<List<({Uint8List bytes, int pages})>> loadSavedCertificates(
  WidgetRef ref,
) async {
  final files = ref.read(certificateFilesProvider);
  final saved = await ref.read(certificatesProvider.future);
  final result = <({Uint8List bytes, int pages})>[];
  for (final item in saved.activeSavedCertificates) {
    try {
      result.add(
        await CertificateDocument.prepare(
          item.filename,
          await files.read(item),
        ),
      );
    } catch (_) {
      throw CertificateReadException(item.displayTitle);
    }
  }
  return result;
}
