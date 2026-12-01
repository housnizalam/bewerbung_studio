import 'package:flutter/material.dart';

import '../core/theme/app_colors.dart';
import '../core/theme/app_dimensions.dart';
import '../l10n/app_localizations.dart';
import 'navigation/app_destination.dart';
import 'widgets/app_sidebar.dart';

// ==================================================
// SECTION: Application Shell
// ==================================================

class AppShell extends StatefulWidget {
  const AppShell({super.key});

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
                _buildHeader(context),

                Expanded(child: _buildPageContent(context)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ==================================================
  // SECTION: Temporary Page Header
  // ==================================================

  Widget _buildHeader(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Container(
      height: AppDimensions.headerHeight,
      width: double.infinity,
      color: AppColors.surface,
      alignment: Alignment.centerLeft,
      padding: const EdgeInsets.symmetric(horizontal: AppDimensions.spacingLg),
      child: Text(
        _selectedDestination.label(l10n),
        style: Theme.of(context).textTheme.headlineMedium,
      ),
    );
  }

  // ==================================================
  // SECTION: Page Content Placeholder
  // ==================================================

  Widget _buildPageContent(BuildContext context) {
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
