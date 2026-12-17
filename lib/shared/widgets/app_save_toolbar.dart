import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_dimensions.dart';
import '../../l10n/app_localizations.dart';

// ==================================================
// SECTION: Shared Save Toolbar
// ==================================================

class AppSaveToolbar extends StatelessWidget {
  final bool hasUnsavedChanges;
  final bool isSaving;

  final String unsavedChangesLabel;

  final VoidCallback? onSave;
  final VoidCallback? onDiscard;

  const AppSaveToolbar({
    super.key,
    required this.hasUnsavedChanges,
    required this.isSaving,
    required this.unsavedChangesLabel,
    required this.onSave,
    this.onDiscard,
  });

  // ==================================================
  // SECTION: Toolbar Layout
  // ==================================================

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);

    return Card(
      margin: EdgeInsets.zero,

      child: Padding(
        padding: const EdgeInsets.all(AppDimensions.spacingMd),

        child: Row(
          children: [
            // SECTION: Unsaved Changes Indicator

            if (hasUnsavedChanges) ...[
              const Icon(
                Icons.info_outline,
                size: AppDimensions.iconSize,
                color: AppColors.warning,
              ),

              const SizedBox(width: AppDimensions.spacingSm),
            ],

            Expanded(
              child: hasUnsavedChanges
                  ? Text(
                      unsavedChangesLabel,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: AppColors.warning,
                      ),
                    )
                  : const SizedBox.shrink(),
            ),

            const SizedBox(width: AppDimensions.spacingMd),

            // ==================================================
            // SECTION: Discard Changes Button
            // ==================================================
            if (onDiscard != null) ...[
              OutlinedButton.icon(
                onPressed: isSaving || !hasUnsavedChanges ? null : onDiscard,

                icon: const Icon(Icons.undo),

                label: Text(l10n.discardChanges),
              ),

              const SizedBox(width: AppDimensions.spacingSm),
            ],

            // SECTION: Save Button
            ElevatedButton.icon(
              onPressed: isSaving || !hasUnsavedChanges ? null : onSave,

              icon: isSaving
                  ? const SizedBox(
                      width: AppDimensions.iconSize,
                      height: AppDimensions.iconSize,

                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.save_outlined),

              label: Text(isSaving ? l10n.saving : l10n.save),
            ),
          ],
        ),
      ),
    );
  }
}
