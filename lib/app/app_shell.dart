import 'package:flutter/material.dart';

import '../features/settings/models/app_settings.dart';
import '../features/settings/pages/settings_page.dart';
import '../features/cover_letter/pages/cover_letter_page.dart';
import '../features/design/pages/design_page.dart';
import '../features/dashboard/pages/dashboard_page.dart';
import '../features/personal_data/navigation/personal_data_section.dart';
import '../features/personal_data/widgets/personal_form/personal_data_form.dart';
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
  final AppSettings settings;
  final Future<void> Function(AppSettings)? saveSettings;
  final Future<void> Function()? flushSettings;
  final ValueChanged<AppSettings>? onRestored;

  const AppShell({
    super.key,
    required this.currentLocale,
    required this.onLocaleChanged,
    this.settings = const AppSettings(),
    this.saveSettings,
    this.flushSettings,
    this.onRestored,
  });

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  AppDestination _selectedDestination = AppDestination.dashboard;
  PersonalDataSection _initialDataSection = PersonalDataSection.personal;
  bool _savePdfOnOpen = false;
  bool _settingsBusy = false;
  final _personalFormKey = GlobalKey<PersonalDataFormState>();

  // ==================================================
  // SECTION: Navigation State
  // ==================================================

  Future<void> _selectDestination(AppDestination destination) async {
    if (_settingsBusy || _selectedDestination == destination) {
      return;
    }

    final personalForm = _personalFormKey.currentState;
    if (destination == AppDestination.settings && personalForm != null) {
      final l10n = AppLocalizations.of(context)!;
      if (personalForm.isBusy) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(l10n.settingsPendingChanges)));
        return;
      }
      if (personalForm.hasPendingChanges) {
        final discard = await showDialog<bool>(
          context: context,
          builder: (context) => AlertDialog(
            title: Text(l10n.discardChangesTitle),
            content: Text(l10n.settingsPersonalDraft),
            actions: [
              TextButton(
                autofocus: true,
                onPressed: () => Navigator.pop(context, false),
                child: Text(l10n.cancel),
              ),
              FilledButton(
                onPressed: () => Navigator.pop(context, true),
                child: Text(l10n.discardChanges),
              ),
            ],
          ),
        );
        if (!mounted || discard != true) return;
      }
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
                  onLocaleChanged: (locale) {
                    if (!_settingsBusy) widget.onLocaleChanged(locale);
                  },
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
      return PdfExportPage(
        saveOnOpen: _savePdfOnOpen,
        initialDirectory: widget.settings.pdfExportDirectory,
      );
    }

    if (_selectedDestination == AppDestination.design) {
      return const DesignPage();
    }
    if (_selectedDestination == AppDestination.application) {
      return const CoverLetterPage();
    }

    if (_selectedDestination == AppDestination.myData) {
      return MyDataPage(
        initialSection: _initialDataSection,
        personalFormKey: _personalFormKey,
      );
    }

    return SettingsPage(
      settings: widget.settings,
      onLocaleChanged: widget.onLocaleChanged,
      saveSettings:
          widget.saveSettings ??
          (_) async {
            throw StateError('Settings storage is unavailable.');
          },
      flushSettings: widget.flushSettings ?? () async {},
      onRestored: widget.onRestored ?? (_) {},
      onBusyChanged: (busy) => _settingsBusy = busy,
    );
  }
}
