import 'package:flutter/material.dart';

import '../core/theme/app_colors.dart';
import '../features/cover_letter/pages/cover_letter_page.dart';
import '../features/design/pages/design_page.dart';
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

  // ==================================================
  // SECTION: Navigation State
  // ==================================================

  void _selectDestination(AppDestination destination) {
    if (_selectedDestination == destination) {
      return;
    }

    setState(() {
      _selectedDestination = destination;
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
    if (_selectedDestination == AppDestination.exportPdf) {
      return const PdfExportPage();
    }

    if (_selectedDestination == AppDestination.design) {
      return const DesignPage();
    }
    if (_selectedDestination == AppDestination.application) {
      return const CoverLetterPage();
    }

    if (_selectedDestination == AppDestination.myData) {
      return const MyDataPage();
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
