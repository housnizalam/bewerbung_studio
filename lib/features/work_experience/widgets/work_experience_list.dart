import 'package:flutter/material.dart';

import '../../../core/theme/app_dimensions.dart';
import '../../../l10n/app_localizations.dart';

import '../../../shared/formatters/year_month_formatter.dart';
import '../../../shared/widgets/app_list_item.dart';
import '../../../shared/widgets/app_list_statistics.dart';

import '../models/work_experience.dart';
import '../models/work_experience_state.dart';

// ==================================================
// SECTION: Work Experience List
// ==================================================

class WorkExperienceList extends StatelessWidget {
  final WorkExperienceState state;

  final ValueChanged<String> onToggle;
  final ReorderCallback onReorder;

  final ValueChanged<WorkExperience>? onEdit;
  final ValueChanged<WorkExperience>? onDelete;

  const WorkExperienceList({
    super.key,
    required this.state,
    required this.onToggle,
    required this.onReorder,
    this.onEdit,
    this.onDelete,
  });

  // ==================================================
  // SECTION: Work Experience List Layout
  // ==================================================

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    final statistics = AppListStatistics(
      totalCount: state.totalCount,
      activeCount: state.activeCount,
      inactiveCount: state.inactiveCount,

      totalLabel: l10n.workExperienceTotal,
      activeLabel: l10n.workExperienceActive,
      inactiveLabel: l10n.workExperienceInactive,
    );

    // SECTION: Empty List Layout

    if (state.draftExperiences.isEmpty) {
      return ListView(
        padding: const EdgeInsets.all(AppDimensions.spacingLg),

        children: [
          statistics,

          const SizedBox(height: AppDimensions.spacingLg),

          _buildEmptyState(context),
        ],
      );
    }

    return ReorderableListView.builder(
      buildDefaultDragHandles: false,

      // SECTION: Dragging Mouse Cursor
      proxyDecorator: (child, index, animation) {
        return MouseRegion(
          cursor: SystemMouseCursors.grabbing,

          child: Material(
            color: Colors.transparent,
            elevation: 6,
            child: child,
          ),
        );
      },

      // SECTION: Scrollable Statistics Header
      header: Padding(
        padding: const EdgeInsets.only(bottom: AppDimensions.spacingLg),

        child: statistics,
      ),

      itemCount: state.draftExperiences.length,

      padding: const EdgeInsets.all(AppDimensions.spacingLg),

      // SECTION: Reorder Index Compatibility
      onReorderItem: (oldIndex, newIndex) {
        if (state.isSaving) return;

        final originalIndex = newIndex > oldIndex ? newIndex + 1 : newIndex;

        onReorder(oldIndex, originalIndex);
      },

      // SECTION: Work Experience List Items
      itemBuilder: (context, index) {
        final experience = state.draftExperiences[index];

        return AppListItem(
          key: ValueKey(experience.id),

          title: experience.jobTitle,

          subtitle: _buildSubtitle(experience, l10n),

          isActive: experience.isActive,

          enabled: !state.isSaving,

          reorderIndex: index,

          toggleTooltip: experience.isActive
              ? l10n.workExperienceDeactivate
              : l10n.workExperienceActivate,

          editTooltip: l10n.edit,

          deleteTooltip: l10n.workExperienceDelete,

          onToggle: () => onToggle(experience.id),

          onEdit: onEdit == null ? null : () => onEdit!(experience),

          onDelete: onDelete == null ? null : () => onDelete!(experience),
        );
      },
    );
  }

  // ==================================================
  // SECTION: Experience Subtitle
  // ==================================================

  String _buildSubtitle(WorkExperience experience, AppLocalizations l10n) {
    final companyLine = experience.location.trim().isEmpty
        ? experience.company
        : '${experience.company} · ${experience.location}';

    final start = experience.startDate.toDisplayString();

    final end =
        experience.endDate?.toDisplayString() ?? l10n.workExperiencePresent;

    final period = '$start – $end';

    return '$companyLine\n$period';
  }

  // ==================================================
  // SECTION: Empty Work Experience State
  // ==================================================

  Widget _buildEmptyState(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppDimensions.spacingXl),

      child: Column(
        mainAxisSize: MainAxisSize.min,

        children: [
          Icon(
            Icons.work_outline,
            size: AppDimensions.spacingXl * 2,
            color: theme.colorScheme.primary,
          ),

          const SizedBox(height: AppDimensions.spacingMd),

          Text(
            l10n.workExperienceEmpty,
            style: theme.textTheme.bodyLarge,
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
