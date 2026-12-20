import 'package:flutter/material.dart';

import '../../../core/theme/app_dimensions.dart';
import '../../../l10n/app_localizations.dart';
import '../../../shared/widgets/app_list_item.dart';
import '../../../shared/widgets/app_list_statistics.dart';

import '../localization/language_level_labels.dart';
import '../models/language.dart';
import '../models/languages_state.dart';

// ==================================================
// SECTION: Languages List
// ==================================================

class LanguagesList extends StatelessWidget {
  final LanguagesState state;

  final ValueChanged<String> onToggle;
  final ReorderCallback onReorder;

  final ValueChanged<Language>? onEdit;
  final ValueChanged<Language>? onDelete;

  const LanguagesList({
    super.key,
    required this.state,
    required this.onToggle,
    required this.onReorder,
    this.onEdit,
    this.onDelete,
  });

  // ==================================================
  // SECTION: Languages List Layout
  // ==================================================

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    final statistics = AppListStatistics(
      totalCount: state.totalCount,
      activeCount: state.activeCount,
      inactiveCount: state.inactiveCount,

      totalLabel: l10n.languagesTotal,
      activeLabel: l10n.languagesActive,
      inactiveLabel: l10n.languagesInactive,
    );

    // SECTION: Empty List Layout

    if (state.draftLanguages.isEmpty) {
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

      itemCount: state.draftLanguages.length,

      padding: const EdgeInsets.all(AppDimensions.spacingLg),

      // SECTION: Reorder Index Compatibility
      onReorderItem: (oldIndex, newIndex) {
        if (state.isSaving) return;

        final originalIndex = newIndex > oldIndex ? newIndex + 1 : newIndex;

        onReorder(oldIndex, originalIndex);
      },

      // SECTION: Language List Items
      itemBuilder: (context, index) {
        final language = state.draftLanguages[index];

        return AppListItem(
          key: ValueKey(language.id),

          title: language.name,

          subtitle: language.level.label(l10n),

          isActive: language.isActive,
          enabled: !state.isSaving,

          reorderIndex: index,

          toggleTooltip: language.isActive
              ? l10n.languagesDeactivate
              : l10n.languagesActivate,

          editTooltip: l10n.edit,

          deleteTooltip: l10n.languagesDelete,

          onToggle: () => onToggle(language.id),

          onEdit: onEdit == null ? null : () => onEdit!(language),

          onDelete: onDelete == null ? null : () => onDelete!(language),
        );
      },
    );
  }

  // ==================================================
  // SECTION: Empty Languages State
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
            Icons.translate,
            size: AppDimensions.spacingXl * 2,
            color: theme.colorScheme.primary,
          ),

          const SizedBox(height: AppDimensions.spacingMd),

          Text(
            l10n.languagesEmpty,
            style: theme.textTheme.bodyLarge,
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
