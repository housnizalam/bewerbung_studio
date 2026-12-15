import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_dimensions.dart';

// ==================================================
// SECTION: Shared Form Section
// ==================================================

class AppFormSection extends StatelessWidget {
  final String title;
  final IconData? icon;
  final Widget child;

  const AppFormSection({
    super.key,
    required this.title,
    required this.child,
    this.icon,
  });

  // ==================================================
  // SECTION: Section Layout
  // ==================================================

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,

      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,

        children: [
          // ==================================================
          // SECTION: Section Header
          // ==================================================

          Container(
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
              ],
            ),
          ),

          // ==================================================
          // SECTION: Section Content
          // ==================================================
          Padding(
            padding: const EdgeInsets.all(AppDimensions.spacingLg),
            child: child,
          ),
        ],
      ),
    );
  }
}
