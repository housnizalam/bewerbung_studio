import 'package:flutter/material.dart';

import '../../../core/theme/app_dimensions.dart';
import '../../../l10n/app_localizations.dart';
import '../../../shared/widgets/app_list_item.dart';

import '../models/skill.dart';
import '../models/skills_state.dart';
import 'skills_statistics.dart';

// ==================================================
// SECTION: Skills List
// ==================================================

class SkillsList extends StatelessWidget {
  final SkillsState state;

  final ValueChanged<String> onToggle;
  final ReorderCallback onReorder;

  final ValueChanged<Skill>? onEdit;
  final ValueChanged<Skill>? onDelete;

  const SkillsList({
    super.key,
    required this.state,
    required this.onToggle,
    required this.onReorder,
    this.onEdit,
    this.onDelete,
  });

  // ==================================================
  // SECTION: Skills List Layout
  // ==================================================

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    // SECTION: Empty List Layout

    if (state.draftSkills.isEmpty) {
      return ListView(
        padding: const EdgeInsets.all(AppDimensions.spacingLg),

        children: [
          SkillsStatistics(state: state),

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

        child: SkillsStatistics(state: state),
      ),

      itemCount: state.draftSkills.length,

      padding: const EdgeInsets.all(AppDimensions.spacingLg),

      // SECTION: Reorder Index Compatibility
      onReorderItem: (oldIndex, newIndex) {
        if (state.isSaving) return;

        final originalIndex = newIndex > oldIndex ? newIndex + 1 : newIndex;

        onReorder(oldIndex, originalIndex);
      },

      // SECTION: Skill List Items
      itemBuilder: (context, index) {
        final skill = state.draftSkills[index];

        return AppListItem(
          key: ValueKey(skill.id),

          title: skill.name,
          isActive: skill.isActive,
          enabled: !state.isSaving,

          reorderIndex: index,

          toggleTooltip: skill.isActive
              ? l10n.skillsDeactivate
              : l10n.skillsActivate,

          editTooltip: l10n.skillsEdit,
          deleteTooltip: l10n.skillsDelete,

          onToggle: () => onToggle(skill.id),

          onEdit: onEdit == null ? null : () => onEdit!(skill),

          onDelete: onDelete == null ? null : () => onDelete!(skill),
        );
      },
    );
  }

  // ==================================================
  // SECTION: Empty Skills State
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
            Icons.psychology_outlined,
            size: AppDimensions.spacingXl * 2,
            color: theme.colorScheme.primary,
          ),

          const SizedBox(height: AppDimensions.spacingMd),

          Text(
            l10n.skillsEmpty,
            style: theme.textTheme.bodyLarge,
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
