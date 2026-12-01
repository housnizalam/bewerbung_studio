import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_dimensions.dart';
import '../../l10n/app_localizations.dart';
import '../navigation/app_destination.dart';

// ==================================================
// SECTION: Application Sidebar
// ==================================================

class AppSidebar extends StatelessWidget {
  final AppDestination selectedDestination;
  final ValueChanged<AppDestination> onDestinationSelected;

  const AppSidebar({
    super.key,
    required this.selectedDestination,
    required this.onDestinationSelected,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Container(
      width: AppDimensions.sidebarWidth,
      color: AppColors.sidebar,
      child: Column(
        children: [
          _buildBrand(context),

          const Divider(color: AppColors.secondary),

          // ==================================================
          // SECTION: Navigation Items
          // ==================================================
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(AppDimensions.spacingSm),
              children: AppDestination.values.map((destination) {
                return _buildNavigationItem(destination, l10n);
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }

  // ==================================================
  // SECTION: Application Branding
  // ==================================================

  Widget _buildBrand(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Padding(
      padding: const EdgeInsets.all(AppDimensions.spacingMd),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(AppDimensions.spacingSm),
            decoration: BoxDecoration(
              color: AppColors.primary,
              borderRadius: BorderRadius.circular(AppDimensions.radiusMd),
            ),
            child: const Icon(Icons.description_outlined, color: Colors.white),
          ),
          const SizedBox(width: AppDimensions.spacingSm),
          Expanded(
            child: Text(
              l10n.appTitle,
              style: Theme.of(context).textTheme.titleLarge
                  ?.copyWith(color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }

  // ==================================================
  // SECTION: Navigation Item
  // ==================================================

  Widget _buildNavigationItem(
    AppDestination destination,
    AppLocalizations l10n,
  ) {
    final isSelected = destination == selectedDestination;

    return Padding(
      padding: const EdgeInsets.only(bottom: AppDimensions.spacingXs),
      child: Material(
        color: isSelected ? AppColors.primary : Colors.transparent,
        borderRadius: BorderRadius.circular(AppDimensions.radiusMd),
        clipBehavior: Clip.antiAlias,
        child: ListTile(
          selected: isSelected,
          leading: Icon(
            destination.icon,
            size: AppDimensions.iconSize,
            color: isSelected ? Colors.white : AppColors.textOnDark,
          ),
          title: Text(
            destination.label(l10n),
            style: TextStyle(
              color: isSelected ? Colors.white : AppColors.textOnDark,
              fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
            ),
          ),
          onTap: () => onDestinationSelected(destination),
        ),
      ),
    );
  }
}
