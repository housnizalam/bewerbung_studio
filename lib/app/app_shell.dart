import 'package:flutter/material.dart';

import '../core/theme/app_colors.dart';
import '../features/cover_letter/pages/cover_letter_page.dart';
import '../features/design/pages/design_page.dart';
import '../features/dashboard/pages/dashboard_page.dart';
import '../features/personal_data/navigation/personal_data_section.dart';
import '../core/theme/app_dimensions.dart';
import '../l10n/app_localizations.dart';
import 'navigation/app_destination.dart';
import 'widgets/app_header.dart';
import 'widgets/app_sidebar.dart';
import '../features/pdf_export/pages/pdf_export_page.dart';
import '../features/personal_data/pages/my_data_page.dart';

// ==================================================
// SECTION: Application Shell
// ==================================================

class AppShell extends StatefulWidget {
  final Locale currentLocale;
  final ValueChanged<Locale> onLocaleChanged;

  const AppShell({
    super.key,
    required this.currentLocale,
    required this.onLocaleChanged,
  });

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  AppDestination _selectedDestination = AppDestination.dashboard;
  PersonalDataSection _initialDataSection = PersonalDataSection.personal;
  bool _savePdfOnOpen = false;

  // ==================================================
  // SECTION: Navigation State
  // ==================================================

  void _selectDestination(AppDestination destination) {
    if (_selectedDestination == destination) {
      return;
    }

    setState(() {
      _selectedDestination = destination;
      _initialDataSection = PersonalDataSection.personal;
      _savePdfOnOpen = false;
    });
  }

  void _openDataSection(PersonalDataSection section) {
    setState(() {
      _initialDataSection = section;
      _selectedDestination = AppDestination.myData;
    });
  }

  void _exportFromDashboard() {
    setState(() {
      _savePdfOnOpen = true;
      _selectedDestination = AppDestination.exportPdf;
    });
  }

  // ==================================================
  // SECTION: Main Layout
  // ==================================================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Row(
        children: [
          AppSidebar(
            selectedDestination: _selectedDestination,
            onDestinationSelected: _selectDestination,
          ),

          Expanded(
            child: Column(
              children: [
                AppHeader(
                  destination: _selectedDestination,
                  currentLocale: widget.currentLocale,
                  onLocaleChanged: widget.onLocaleChanged,
                ),

                Expanded(child: _buildPageContent(context)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ==================================================
  // SECTION: Page Content
  // ==================================================

  Widget _buildPageContent(BuildContext context) {
    if (_selectedDestination == AppDestination.dashboard) {
      return DashboardPage(
        openDataSection: _openDataSection,
        openLetter: () => _selectDestination(AppDestination.application),
        openDesign: () => _selectDestination(AppDestination.design),
        openPreview: () => _selectDestination(AppDestination.exportPdf),
        exportPdf: _exportFromDashboard,
      );
    }

    if (_selectedDestination == AppDestination.exportPdf) {
      return PdfExportPage(saveOnOpen: _savePdfOnOpen);
    }

    if (_selectedDestination == AppDestination.design) {
      return const DesignPage();
    }
    if (_selectedDestination == AppDestination.application) {
      return const CoverLetterPage();
    }

    if (_selectedDestination == AppDestination.myData) {
      return MyDataPage(initialSection: _initialDataSection);
    }

    final l10n = AppLocalizations.of(context)!;

    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            _selectedDestination.icon,
            size: AppDimensions.spacingXl * 2,
            color: AppColors.textSecondary,
          ),
          const SizedBox(height: AppDimensions.spacingMd),
          Text(
            _selectedDestination.label(l10n),
            style: Theme.of(context).textTheme.headlineLarge,
          ),
        ],
      ),
    );
  }
}
