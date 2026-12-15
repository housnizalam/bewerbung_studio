import 'package:flutter/material.dart';

import '../../../core/theme/app_dimensions.dart';
import '../../../l10n/app_localizations.dart';
import '../navigation/personal_data_section.dart';
import '../../../core/theme/app_colors.dart';

// ==================================================
// SECTION: Personal Data Navigation
// ==================================================

class PersonalDataNavigation extends StatelessWidget {
  final PersonalDataSection selectedSection;

  final ValueChanged<PersonalDataSection> onSectionChanged;

  const PersonalDataNavigation({
    super.key,
    required this.selectedSection,
    required this.onSectionChanged,
  });

  // ==================================================
  // SECTION: Navigation Layout
  // ==================================================

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: EdgeInsets.zero,
      color: AppColors.sectionHeader,
      child: Padding(
        padding: const EdgeInsets.all(AppDimensions.spacingSm),
        child: Wrap(
          spacing: AppDimensions.spacingSm,
          runSpacing: AppDimensions.spacingSm,
          children: [
            for (final section in PersonalDataSection.values)
              _buildNavigationItem(context, section),
          ],
        ),
      ),
    );
  }

  // ==================================================
  // SECTION: Navigation Item
  // ==================================================

  Widget _buildNavigationItem(
    BuildContext context,
    PersonalDataSection section,
  ) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final l10n = AppLocalizations.of(context)!;

    final isSelected = selectedSection == section;

    final foregroundColor = isSelected
        ? colors.onPrimary
        : AppColors.textOnDark;

    return Material(
      color: isSelected ? colors.primary : AppColors.navigationSurface,
      borderRadius: BorderRadius.circular(AppDimensions.radiusMd),
      child: InkWell(
        borderRadius: BorderRadius.circular(AppDimensions.radiusMd),
        onTap: () => onSectionChanged(section),
        child: Semantics(
          selected: isSelected,
          button: true,
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppDimensions.spacingMd,
              vertical: AppDimensions.spacingSm,
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  section.icon,
                  size: AppDimensions.iconSize,
                  color: foregroundColor,
                ),
                const SizedBox(width: AppDimensions.spacingSm),
                Text(
                  section.label(l10n),
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: foregroundColor,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
