import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../certificates/providers/certificates_provider.dart';
import '../../cover_letter/providers/cover_letter_provider.dart';
import '../../custom_sections/providers/custom_sections_provider.dart';
import '../../design/providers/design_provider.dart';
import '../../education/providers/education_provider.dart';
import '../../languages/providers/languages_provider.dart';
import '../../projects/providers/projects_provider.dart';
import '../../skills/providers/skills_provider.dart';
import '../../work_experience/providers/work_experience_provider.dart';

bool hasPendingEditorChanges(WidgetRef ref, {bool includeDrafts = true}) {
  bool check<T>(
    AsyncNotifierProvider<AsyncNotifier<T>, T> provider,
    bool Function(T) pending,
  ) {
    if (!ref.read(provider.exists)) return false;
    final value = ref.read(provider).value;
    return value != null && pending(value);
  }

  return check(
        skillsProvider,
        (s) => s.isSaving || (includeDrafts && s.hasUnsavedChanges),
      ) ||
      check(
        languagesProvider,
        (s) => s.isSaving || (includeDrafts && s.hasUnsavedChanges),
      ) ||
      check(
        workExperienceProvider,
        (s) => s.isSaving || (includeDrafts && s.hasUnsavedChanges),
      ) ||
      check(
        educationProvider,
        (s) => s.isSaving || (includeDrafts && s.hasUnsavedChanges),
      ) ||
      check(
        projectsProvider,
        (s) => s.isSaving || (includeDrafts && s.hasUnsavedChanges),
      ) ||
      check(
        certificatesProvider,
        (s) => s.isSaving || (includeDrafts && s.hasUnsavedChanges),
      ) ||
      check(
        customSectionsProvider,
        (s) => s.isSaving || (includeDrafts && s.hasUnsavedChanges),
      ) ||
      check(designProvider, (s) => s.saving || (includeDrafts && s.dirty)) ||
      check(
        coverLetterProvider,
        (s) => s.saving || (includeDrafts && s.dirty),
      ) ||
      (ref.read(signatureProvider.exists) &&
          ref.read(signatureProvider.notifier).isSaving);
}
