import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_dimensions.dart';

// ==================================================
// SECTION: Shared List Item
// ==================================================

class AppListItem extends StatelessWidget {
  final Widget? preview;
  final String title;
  final String? subtitle;
  final int? subtitleMaxLines;

  final bool isActive;
  final bool enabled;

  final int? reorderIndex;

  final VoidCallback? onToggle;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;

  final String toggleTooltip;
  final String editTooltip;
  final String deleteTooltip;

  const AppListItem({
    super.key,
    required this.title,
    this.subtitle,
    this.subtitleMaxLines,
    this.preview,
    this.isActive = true,
    this.enabled = true,
    this.reorderIndex,
    required this.onToggle,
    required this.onEdit,
    required this.onDelete,
    required this.toggleTooltip,
    required this.editTooltip,
    required this.deleteTooltip,
  });

  // ==================================================
  // SECTION: List Item Layout
  // ==================================================

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      margin: const EdgeInsets.only(bottom: AppDimensions.spacingSm),

      padding: const EdgeInsets.symmetric(
        horizontal: AppDimensions.spacingMd,
        vertical: AppDimensions.spacingSm,
      ),

      decoration: BoxDecoration(
        color: isActive ? AppColors.fieldSurface : AppColors.background,

        borderRadius: BorderRadius.circular(AppDimensions.radiusMd),

        border: Border.all(color: AppColors.border),
      ),

      child: Row(
        children: [
          // SECTION: Drag Handle

          if (reorderIndex != null) ...[
            _buildDragHandle(),

            const SizedBox(width: AppDimensions.spacingSm),
          ],

          // SECTION: Item Content
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,

              children: [
                Text(
                  title,
                  style: theme.textTheme.bodyLarge?.copyWith(
                    fontWeight: FontWeight.w600,
                    color: isActive
                        ? AppColors.textPrimary
                        : AppColors.textSecondary,
                  ),
                ),

                if (subtitle != null && subtitle!.trim().isNotEmpty) ...[
                  const SizedBox(height: AppDimensions.spacingXs),

                  Text(
                    subtitle!,
                    maxLines: subtitleMaxLines,
                    overflow: subtitleMaxLines == null
                        ? null
                        : TextOverflow.ellipsis,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ],
            ),
          ),

          const SizedBox(width: AppDimensions.spacingSm),

          // SECTION: Item Actions
          _buildActions(),
        ],
      ),
    );
  }

  // ==================================================
  // SECTION: Drag Handle
  // ==================================================

  Widget _buildDragHandle() {
    return MouseRegion(
      cursor: enabled ? SystemMouseCursors.click : SystemMouseCursors.basic,

      child: ReorderableDragStartListener(
        index: reorderIndex!,
        enabled: enabled,

        child: const Padding(
          padding: EdgeInsets.all(AppDimensions.spacingSm),

          child: Icon(
            Icons.drag_indicator,
            size: AppDimensions.iconSize,
            color: AppColors.fieldBorder,
          ),
        ),
      ),
    );
  }

  // ==================================================
  // SECTION: Item Actions
  // ==================================================

  Widget _buildActions() {
    return Row(
      mainAxisSize: MainAxisSize.min,

      children: [
        // SECTION: Active / Inactive Toggle

        ?preview,
        IconButton(
          tooltip: toggleTooltip,
          onPressed: enabled ? onToggle : null,
          iconSize: AppDimensions.spacingXl,
          color: isActive ? AppColors.success : AppColors.fieldBorder,

          icon: Icon(isActive ? Icons.toggle_on : Icons.toggle_off),
        ),

        // SECTION: Edit Action
        IconButton(
          tooltip: editTooltip,
          onPressed: enabled ? onEdit : null,
          iconSize: AppDimensions.iconSize,
          color: AppColors.primary,

          icon: const Icon(Icons.edit_outlined),
        ),

        // SECTION: Delete Action
        IconButton(
          tooltip: deleteTooltip,
          onPressed: enabled ? onDelete : null,
          iconSize: AppDimensions.iconSize,
          color: AppColors.error,

          icon: const Icon(Icons.delete_outline),
        ),
      ],
    );
  }
}
