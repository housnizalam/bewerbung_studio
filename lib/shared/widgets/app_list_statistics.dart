import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_dimensions.dart';

// ==================================================
// SECTION: Shared List Statistics
// ==================================================

class AppListStatistics extends StatelessWidget {
  final int totalCount;
  final int activeCount;
  final int inactiveCount;

  final String totalLabel;
  final String activeLabel;
  final String inactiveLabel;

  const AppListStatistics({
    super.key,
    required this.totalCount,
    required this.activeCount,
    required this.inactiveCount,
    required this.totalLabel,
    required this.activeLabel,
    required this.inactiveLabel,
  });

  // ==================================================
  // SECTION: Statistics Layout
  // ==================================================

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _buildStatistic(
            context,
            label: totalLabel,
            value: totalCount,
            color: AppColors.textPrimary,
          ),
        ),

        const SizedBox(width: AppDimensions.spacingSm),

        Expanded(
          child: _buildStatistic(
            context,
            label: activeLabel,
            value: activeCount,
            color: AppColors.success,
          ),
        ),

        const SizedBox(width: AppDimensions.spacingSm),

        Expanded(
          child: _buildStatistic(
            context,
            label: inactiveLabel,
            value: inactiveCount,
            color: AppColors.textSecondary,
          ),
        ),
      ],
    );
  }

  // ==================================================
  // SECTION: Statistic Item
  // ==================================================

  Widget _buildStatistic(
    BuildContext context, {
    required String label,
    required int value,
    required Color color,
  }) {
    final theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.all(AppDimensions.spacingMd),

      decoration: BoxDecoration(
        color: AppColors.fieldSurface,

        borderRadius: BorderRadius.circular(AppDimensions.radiusMd),

        border: Border.all(color: AppColors.border),
      ),

      child: Column(
        children: [
          Text(
            value.toString(),

            style: theme.textTheme.headlineSmall?.copyWith(
              color: color,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: AppDimensions.spacingXs),

          Text(
            label,
            style: theme.textTheme.bodySmall,
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
