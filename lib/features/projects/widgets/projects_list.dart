import 'package:flutter/material.dart';

import '../../../core/theme/app_dimensions.dart';
import '../../../l10n/app_localizations.dart';
import '../../../shared/widgets/app_list_item.dart';

import '../models/project_entry.dart';

// ==================================================
// SECTION: Projects List
// ==================================================

class ProjectsList extends StatelessWidget {
  final List<ProjectEntry> projects;

  final bool enabled;

  final ValueChanged<String> onToggle;
  final ValueChanged<ProjectEntry> onEdit;
  final ValueChanged<String> onDelete;

  final void Function(int oldIndex, int newIndex) onReorder;

  const ProjectsList({
    super.key,
    required this.projects,
    this.enabled = true,
    required this.onToggle,
    required this.onEdit,
    required this.onDelete,
    required this.onReorder,
  });

  // ==================================================
  // SECTION: List Layout
  // ==================================================

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    if (projects.isEmpty) {
      return _buildEmptyState(context);
    }

    return ReorderableListView.builder(
      shrinkWrap: true,

      physics: const NeverScrollableScrollPhysics(),

      buildDefaultDragHandles: false,

      itemCount: projects.length,

      // SECTION: Drag and Drop
      onReorderItem: (oldIndex, newIndex) {
        if (!enabled) return;

        final originalIndex = newIndex > oldIndex ? newIndex + 1 : newIndex;

        onReorder(oldIndex, originalIndex);
      },

      proxyDecorator: (child, index, animation) {
        return MouseRegion(
          cursor: SystemMouseCursors.grabbing,

          child: Material(type: MaterialType.transparency, child: child),
        );
      },

      // SECTION: Project Items
      itemBuilder: (context, index) {
        final project = projects[index];

        return AppListItem(
          key: ValueKey(project.id),

          title: project.title,

          subtitle: project.technologies,

          isActive: project.isActive,

          enabled: enabled,

          reorderIndex: index,

          onToggle: () => onToggle(project.id),

          onEdit: () => onEdit(project),

          onDelete: () => onDelete(project.id),

          toggleTooltip: project.isActive
              ? l10n.projectsDeactivate
              : l10n.projectsActivate,

          editTooltip: l10n.projectsEdit,

          deleteTooltip: l10n.projectsDelete,
        );
      },
    );
  }

  // ==================================================
  // SECTION: Empty State
  // ==================================================

  Widget _buildEmptyState(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;

    return Padding(
      padding: const EdgeInsets.all(AppDimensions.spacingLg),

      child: Center(
        child: Text(
          l10n.projectsEmpty,

          style: theme.textTheme.bodyMedium,

          textAlign: TextAlign.center,
        ),
      ),
    );
  }
}
