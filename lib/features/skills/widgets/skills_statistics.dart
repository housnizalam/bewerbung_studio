import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_dimensions.dart';
import '../../../l10n/app_localizations.dart';

import '../models/skills_state.dart';

// ==================================================
// SECTION: Skills Statistics
// ==================================================

class SkillsStatistics extends StatelessWidget {
  final SkillsState state;

  const SkillsStatistics({super.key, required this.state});

  // ==================================================
  // SECTION: Statistics Layout
  // ==================================================

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Row(
      children: [
        Expanded(
          child: _buildStatistic(
            context,
            label: l10n.skillsTotal,
            value: state.totalCount,
            color: AppColors.textPrimary,
          ),
        ),

        const SizedBox(width: AppDimensions.spacingSm),

        Expanded(
          child: _buildStatistic(
            context,
            label: l10n.skillsActive,
            value: state.activeCount,
            color: AppColors.success,
          ),
        ),

        const SizedBox(width: AppDimensions.spacingSm),

        Expanded(
          child: _buildStatistic(
            context,
            label: l10n.skillsInactive,
            value: state.inactiveCount,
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
