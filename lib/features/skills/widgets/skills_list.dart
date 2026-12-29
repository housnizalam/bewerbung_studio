import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_dimensions.dart';
import '../../../l10n/app_localizations.dart';
import '../../../shared/widgets/app_list_item.dart';

import '../models/skill.dart';
import '../models/skill_category.dart';
import '../models/skill_group.dart';
import '../models/skills_state.dart';
import 'skills_statistics.dart';

// ==================================================
// SECTION: Skill Reorder Callback
// ==================================================

/// Reorders a skill inside its category group. A null [categoryId] targets the
/// uncategorized group.
typedef SkillReorderCallback = void Function(
  int oldIndex,
  int newIndex, {
  String? categoryId,
});

// ==================================================
// SECTION: Skills List
// ==================================================

class SkillsList extends StatelessWidget {
  final SkillsState state;

  final ValueChanged<String> onToggle;
  final SkillReorderCallback onReorder;

  final ValueChanged<SkillCategory>? onRenameCategory;
  final ValueChanged<SkillCategory>? onDeleteCategory;

  /// Moves a category one position up (negative [delta]) or down.
  final void Function(SkillCategory category, int delta)? onMoveCategory;

  final ValueChanged<Skill>? onEdit;
  final ValueChanged<Skill>? onDelete;

  /// Creates a new skill category. The action lives inside the scrollable list
  /// content so the page header keeps a single primary action.
  final VoidCallback? onAddCategory;

  const SkillsList({
    super.key,
    required this.state,
    required this.onToggle,
    required this.onReorder,
    this.onRenameCategory,
    this.onDeleteCategory,
    this.onMoveCategory,
    this.onEdit,
    this.onDelete,
    this.onAddCategory,
  });

  // ==================================================
  // SECTION: Skills List Layout
  // ==================================================

  @override
  Widget build(BuildContext context) {
    // SECTION: Uncategorized List Layout
    // Profiles without categories keep the flat list layout.

    if (!state.hasCategories) {
      return _buildFlatList(context);
    }

    return _buildGroupedList(context);
  }

  // ==================================================
  // SECTION: Flat Skills List
  // ==================================================

  Widget _buildFlatList(BuildContext context) {
    // SECTION: Empty List Layout

    if (state.draftSkills.isEmpty) {
      return ListView(
        padding: const EdgeInsets.all(AppDimensions.spacingLg),

        children: [
          _buildListHeader(context),

          const SizedBox(height: AppDimensions.spacingLg),

          _buildEmptyState(context),
        ],
      );
    }

    return ReorderableListView.builder(
      buildDefaultDragHandles: false,

      proxyDecorator: _proxyDecorator,

      // SECTION: Scrollable Statistics Header
      header: Padding(
        padding: const EdgeInsets.only(bottom: AppDimensions.spacingLg),

        child: _buildListHeader(context),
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
        return _buildSkillItem(context, state.draftSkills[index], index);
      },
    );
  }

  // ==================================================
  // SECTION: Skill List Item
  // ==================================================

  // ==================================================
  // SECTION: Grouped Skills List
  // ==================================================

  Widget _buildGroupedList(BuildContext context) {
    final groups = [
      for (final group in state.draftGroups)
        if (!(group.isUncategorized && group.isEmpty)) group,
    ];

    return ListView(
      padding: const EdgeInsets.all(AppDimensions.spacingLg),

      children: [
        _buildListHeader(context),

        const SizedBox(height: AppDimensions.spacingLg),

        if (state.draftSkills.isEmpty) _buildEmptyState(context),

        for (final group in groups)
          _buildGroup(context, group, _categoryIndex(group)),
      ],
    );
  }

  // ==================================================
  // SECTION: Scrollable List Header
  // ==================================================

  Widget _buildListHeader(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,

      children: [
        SkillsStatistics(state: state),

        if (onAddCategory != null) ...[
          const SizedBox(height: AppDimensions.spacingMd),

          _buildAddCategoryButton(context),
        ],
      ],
    );
  }

  // ==================================================
  // SECTION: Add Category Action
  // ==================================================

  Widget _buildAddCategoryButton(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return TextButton.icon(
      onPressed: state.isSaving ? null : onAddCategory,

      icon: const Icon(Icons.category_outlined, size: AppDimensions.iconSize),

      label: Text(l10n.skillCategoryAdd),
    );
  }

  // ==================================================
  // SECTION: Category Position
  // ==================================================

  int? _categoryIndex(SkillGroup group) {
    final category = group.category;

    if (category == null) return null;

    final index = state.draftCategories.indexWhere(
      (entry) => entry.id == category.id,
    );

    return index == -1 ? null : index;
  }

  // ==================================================
  // SECTION: Skill Group
  // ==================================================

  Widget _buildGroup(
    BuildContext context,
    SkillGroup group,
    int? categoryIndex,
  ) {
    return Column(
      key: ValueKey(group.category?.id ?? 'skills-uncategorized'),

      crossAxisAlignment: CrossAxisAlignment.stretch,

      children: [
        _buildCategoryHeader(context, group, categoryIndex),

        const SizedBox(height: AppDimensions.spacingSm),

        if (group.isEmpty)
          _buildEmptyCategory(context)
        else
          _buildGroupSkills(context, group),

        const SizedBox(height: AppDimensions.spacingLg),
      ],
    );
  }

  // ==================================================
  // SECTION: Group Skills
  // ==================================================

  Widget _buildGroupSkills(BuildContext context, SkillGroup group) {
    return ReorderableListView.builder(
      shrinkWrap: true,
      primary: false,
      physics: const NeverScrollableScrollPhysics(),

      buildDefaultDragHandles: false,

      proxyDecorator: _proxyDecorator,

      itemCount: group.skills.length,

      // SECTION: Group Reorder Index Compatibility
      onReorderItem: (oldIndex, newIndex) {
        if (state.isSaving) return;

        final originalIndex = newIndex > oldIndex ? newIndex + 1 : newIndex;

        onReorder(oldIndex, originalIndex, categoryId: group.category?.id);
      },

      itemBuilder: (context, index) {
        return _buildSkillItem(context, group.skills[index], index);
      },
    );
  }

  // ==================================================
  // SECTION: Dragging Mouse Cursor
  // ==================================================

  Widget _proxyDecorator(Widget child, int index, Animation<double> animation) {
    return MouseRegion(
      cursor: SystemMouseCursors.grabbing,

      child: Material(color: Colors.transparent, elevation: 6, child: child),
    );
  }

  // ==================================================
  // SECTION: Skill List Item
  // ==================================================

  Widget _buildSkillItem(BuildContext context, Skill skill, int index) {
    final l10n = AppLocalizations.of(context)!;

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
  }

  // ==================================================
  // SECTION: Category Header
  // ==================================================

  Widget _buildCategoryHeader(
    BuildContext context,
    SkillGroup group,
    int? categoryIndex,
  ) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);

    final category = group.category;
    final isSaving = state.isSaving;
    final isLastCategory = categoryIndex == state.draftCategories.length - 1;

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppDimensions.spacingMd,
        vertical: AppDimensions.spacingSm,
      ),

      decoration: BoxDecoration(
        color: AppColors.formBackground,

        borderRadius: BorderRadius.circular(AppDimensions.radiusMd),

        border: Border.all(color: AppColors.border),
      ),

      child: Row(
        children: [
          Expanded(
            child: Text(
              category?.name ?? l10n.skillCategoryNone,

              overflow: TextOverflow.ellipsis,

              style: theme.textTheme.bodyLarge?.copyWith(
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
            ),
          ),

          const SizedBox(width: AppDimensions.spacingSm),

          _buildCountBadge(context, group.skills.length),

          // SECTION: Category Actions
          if (category != null && categoryIndex != null) ...[
            if (onMoveCategory != null) ...[
              const SizedBox(width: AppDimensions.spacingSm),

              _buildIconButton(
                tooltip: l10n.skillCategoryMoveUp,
                icon: Icons.arrow_upward,
                color: AppColors.secondary,
                onPressed: !isSaving && categoryIndex != 0
                    ? () => onMoveCategory!(category, -1)
                    : null,
              ),

              _buildIconButton(
                tooltip: l10n.skillCategoryMoveDown,
                icon: Icons.arrow_downward,
                color: AppColors.secondary,
                onPressed: !isSaving && !isLastCategory
                    ? () => onMoveCategory!(category, 1)
                    : null,
              ),
            ],

            if (onRenameCategory != null)
              _buildIconButton(
                tooltip: l10n.skillCategoryEdit,
                icon: Icons.edit_outlined,
                color: AppColors.primary,
                onPressed: isSaving ? null : () => onRenameCategory!(category),
              ),

            if (onDeleteCategory != null)
              _buildIconButton(
                tooltip: l10n.skillCategoryDelete,
                icon: Icons.delete_outline,
                color: AppColors.error,
                onPressed: isSaving ? null : () => onDeleteCategory!(category),
              ),
          ],
        ],
      ),
    );
  }

  // ==================================================
  // SECTION: Category Header Elements
  // ==================================================

  Widget _buildCountBadge(BuildContext context, int count) {
    final theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppDimensions.spacingSm,
        vertical: AppDimensions.spacingXs / 2,
      ),

      decoration: BoxDecoration(
        color: AppColors.surface,

        borderRadius: BorderRadius.circular(AppDimensions.radiusSm),

        border: Border.all(color: AppColors.border),
      ),

      child: Text(
        '$count',

        style: theme.textTheme.bodySmall?.copyWith(
          color: AppColors.textSecondary,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  Widget _buildIconButton({
    required String tooltip,
    required IconData icon,
    required Color color,
    required VoidCallback? onPressed,
  }) {
    return IconButton(
      tooltip: tooltip,
      onPressed: onPressed,
      iconSize: AppDimensions.iconSize,
      color: color,

      padding: const EdgeInsets.all(AppDimensions.spacingSm),
      constraints: const BoxConstraints.tightFor(width: 36, height: 36),
      visualDensity: VisualDensity.compact,

      icon: Icon(icon),
    );
  }

  // ==================================================
  // SECTION: Empty Category
  // ==================================================

  Widget _buildEmptyCategory(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppDimensions.spacingSm),

      child: Text(
        l10n.skillCategoryEmpty,

        style: theme.textTheme.bodySmall?.copyWith(
          color: AppColors.textSecondary,
        ),
      ),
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
