import 'package:flutter/material.dart';

import '../../../l10n/app_localizations.dart';

// ==================================================
// SECTION: Personal Data Navigation Sections
// ==================================================

enum PersonalDataSection {
  personal,
  experience,
  education,
  skills,
  languages,
  projects,
  certificates,
  customSections;

  // ==================================================
  // SECTION: Section Icons
  // ==================================================

  IconData get icon {
    return switch (this) {
      personal => Icons.person_outline,
      experience => Icons.work_outline,
      education => Icons.school_outlined,
      skills => Icons.psychology_outlined,
      languages => Icons.language,
      projects => Icons.folder_outlined,
      certificates => Icons.workspace_premium_outlined,
      customSections => Icons.dashboard_customize_outlined,
    };
  }

  // ==================================================
  // SECTION: Localized Section Labels
  // ==================================================

  String label(AppLocalizations l10n) {
    return switch (this) {
      personal => l10n.personalDetails,
      experience => l10n.workExperience,
      education => l10n.education,
      skills => l10n.skills,
      languages => l10n.languages,
      projects => l10n.projects,
      certificates => l10n.certificates,
      customSections => l10n.customSections,
    };
  }
}
