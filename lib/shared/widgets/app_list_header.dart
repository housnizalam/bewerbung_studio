import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_dimensions.dart';

// ==================================================
// SECTION: Shared List Header
// ==================================================

class AppListHeader extends StatelessWidget {
  final String title;
  final IconData? icon;
  final Widget? action;

  const AppListHeader({super.key, required this.title, this.icon, this.action});

  // ==================================================
  // SECTION: Header Layout
  // ==================================================

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      color: AppColors.sectionHeader,

      padding: const EdgeInsets.symmetric(
        horizontal: AppDimensions.spacingLg,
        vertical: AppDimensions.spacingMd,
      ),

      child: Row(
        children: [
          if (icon != null) ...[
            Icon(
              icon,
              size: AppDimensions.iconSize,
              color: AppColors.sectionIcon,
            ),

            const SizedBox(width: AppDimensions.spacingSm),
          ],

          Expanded(
            child: Text(
              title,
              style: theme.textTheme.titleMedium?.copyWith(
                color: AppColors.surface,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),

          // SECTION: Optional Header Action
          if (action != null) ...[
            const SizedBox(width: AppDimensions.spacingMd),

            action!,
          ],
        ],
      ),
    );
  }
}
