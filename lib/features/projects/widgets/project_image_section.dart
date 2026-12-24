import 'dart:typed_data';

import 'package:flutter/material.dart';

import '../../../core/theme/app_dimensions.dart';
import '../../../l10n/app_localizations.dart';

// ==================================================
// SECTION: Project Image Section
// ==================================================

class ProjectImageSection extends StatelessWidget {
  final Uint8List? imageBytes;

  final bool hasImage;
  final bool isPicking;

  final VoidCallback onSelect;
  final VoidCallback onRemove;

  const ProjectImageSection({
    super.key,
    required this.imageBytes,
    required this.hasImage,
    required this.isPicking,
    required this.onSelect,
    required this.onRemove,
  });

  // ==================================================
  // SECTION: Section Layout
  // ==================================================

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,

      children: [
        Text(l10n.projectImage, style: theme.textTheme.titleMedium),

        const SizedBox(height: AppDimensions.spacingSm),

        _buildPreview(context),

        const SizedBox(height: AppDimensions.spacingSm),

        // SECTION: Image Actions
        Wrap(
          spacing: AppDimensions.spacingSm,
          runSpacing: AppDimensions.spacingSm,

          children: [
            OutlinedButton.icon(
              onPressed: isPicking ? null : onSelect,

              icon: const Icon(Icons.folder_open),

              label: Text(
                hasImage ? l10n.projectImageReplace : l10n.projectImageChoose,
              ),
            ),

            if (hasImage)
              TextButton.icon(
                onPressed: isPicking ? null : onRemove,

                icon: const Icon(Icons.delete_outline),

                label: Text(l10n.projectImageRemove),

                style: TextButton.styleFrom(
                  foregroundColor: theme.colorScheme.error,
                ),
              ),
          ],
        ),
      ],
    );
  }

  // ==================================================
  // SECTION: Image Preview
  // ==================================================

  Widget _buildPreview(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;

    return Container(
      height: AppDimensions.projectDialogImagePreviewHeight,

      padding: const EdgeInsets.all(AppDimensions.spacingSm),

      decoration: BoxDecoration(
        color: theme.scaffoldBackgroundColor,

        borderRadius: BorderRadius.circular(AppDimensions.radiusMd),

        border: Border.all(color: theme.colorScheme.outline),
      ),

      child: Center(
        child: imageBytes == null
            ? Column(
                mainAxisSize: MainAxisSize.min,

                children: [
                  Icon(
                    Icons.image_outlined,
                    size: AppDimensions.spacingXl,
                    color: theme.colorScheme.outline,
                  ),

                  const SizedBox(height: AppDimensions.spacingSm),

                  Text(
                    hasImage
                        ? l10n.projectImageUnavailable
                        : l10n.projectImageEmpty,

                    textAlign: TextAlign.center,

                    style: theme.textTheme.bodySmall,
                  ),
                ],
              )
            : Image.memory(
                imageBytes!,
                fit: BoxFit.contain,

                errorBuilder: (context, error, stackTrace) {
                  return Text(
                    l10n.projectImageUnavailable,
                    textAlign: TextAlign.center,
                  );
                },
              ),
      ),
    );
  }
}
