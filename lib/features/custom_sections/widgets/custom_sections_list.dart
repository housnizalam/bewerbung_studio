import 'package:flutter/material.dart';

import '../../../core/theme/app_dimensions.dart';
import '../../../l10n/app_localizations.dart';
import '../../../shared/widgets/app_list_item.dart';

import '../models/custom_section.dart';
import '../models/custom_sections_state.dart';
import 'custom_sections_statistics.dart';

// SECTION: Custom Sections List

class CustomSectionsList extends StatelessWidget {
  final CustomSectionsState state;

  final ValueChanged<String> onToggle;
  final ReorderCallback onReorder;

  final ValueChanged<CustomSection>? onEdit;
  final ValueChanged<CustomSection>? onDelete;

  const CustomSectionsList({
    super.key,
    required this.state,
    required this.onToggle,
    required this.onReorder,
    this.onEdit,
    this.onDelete,
  });

  // SECTION: Custom Sections List Layout

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    // SECTION: Empty List Layout

    if (state.draftCustomSections.isEmpty) {
      return ListView(
        padding: const EdgeInsets.all(AppDimensions.spacingLg),

        children: [
          CustomSectionsStatistics(state: state),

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

        child: CustomSectionsStatistics(state: state),
      ),

      itemCount: state.draftCustomSections.length,

      padding: const EdgeInsets.all(AppDimensions.spacingLg),

      // SECTION: Reorder Index Compatibility
      onReorderItem: (oldIndex, newIndex) {
        if (state.isSaving) return;

        final originalIndex = newIndex > oldIndex ? newIndex + 1 : newIndex;

        onReorder(oldIndex, originalIndex);
      },

      // SECTION: Custom Section List Items
      itemBuilder: (context, index) {
        final customSection = state.draftCustomSections[index];

        return AppListItem(
          key: ValueKey(customSection.id),

          title: customSection.title,
          subtitle: customSection.text.trim(),
          subtitleMaxLines: 2,
          isActive: customSection.isActive,
          enabled: !state.isSaving,

          reorderIndex: index,

          toggleTooltip: customSection.isActive
              ? l10n.customSectionsDeactivate
              : l10n.customSectionsActivate,

          editTooltip: l10n.customSectionsEdit,
          deleteTooltip: l10n.customSectionsDelete,

          onToggle: () => onToggle(customSection.id),

          onEdit: onEdit == null ? null : () => onEdit!(customSection),

          onDelete: onDelete == null ? null : () => onDelete!(customSection),
        );
      },
    );
  }

  // SECTION: Empty Custom Sections State

  Widget _buildEmptyState(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppDimensions.spacingXl),

      child: Column(
        mainAxisSize: MainAxisSize.min,

        children: [
          Icon(
            Icons.dashboard_customize_outlined,
            size: AppDimensions.spacingXl * 2,
            color: theme.colorScheme.primary,
          ),

          const SizedBox(height: AppDimensions.spacingMd),

          Text(
            l10n.customSectionsEmpty,
            style: theme.textTheme.bodyLarge,
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
