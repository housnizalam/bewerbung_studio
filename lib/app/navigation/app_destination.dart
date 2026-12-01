import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';

// ==================================================
// SECTION: Navigation Destinations
// ==================================================

enum AppDestination {
  dashboard,
  myData,
  application,
  design,
  exportPdf,
  settings;

  // ==================================================
  // SECTION: Destination Icons
  // ==================================================

  IconData get icon => switch (this) {
    dashboard => Icons.dashboard_outlined,
    myData => Icons.person_outline,
    application => Icons.description_outlined,
    design => Icons.palette_outlined,
    exportPdf => Icons.picture_as_pdf_outlined,
    settings => Icons.settings_outlined,
  };

  // ==================================================
  // SECTION: Localized Labels
  // ==================================================

  String label(AppLocalizations l10n) => switch (this) {
    dashboard => l10n.dashboard,
    myData => l10n.myData,
    application => l10n.application,
    design => l10n.design,
    exportPdf => l10n.exportPdf,
    settings => l10n.settings,
  };
}
