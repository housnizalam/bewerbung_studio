import 'package:flutter/material.dart';

import '../../../../core/theme/app_dimensions.dart';
import '../../../../l10n/app_localizations.dart';

import '../../models/profile_photo_draft.dart';
import '../../services/profile_photo_service.dart';

// ==================================================
// SECTION: Profile Photo Section
// ==================================================

class ProfilePhotoSection extends StatelessWidget {
  final ProfilePhotoDraft draft;
  final ProfilePhotoService? photoService;

  final VoidCallback onSelectPhoto;
  final VoidCallback onRemovePhoto;

  const ProfilePhotoSection({
    super.key,
    required this.draft,
    required this.photoService,
    required this.onSelectPhoto,
    required this.onRemovePhoto,
  });

  // ==================================================
  // SECTION: Photo Layout
  // ==================================================

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: AppDimensions.profilePhotoWidth,
          height: AppDimensions.profilePhotoHeight,

          clipBehavior: Clip.antiAlias,

          decoration: BoxDecoration(
            color: theme.colorScheme.surfaceContainerLow,
            borderRadius: BorderRadius.circular(AppDimensions.radiusMd),
            border: Border.all(color: theme.colorScheme.outlineVariant),
          ),

          child: _buildPhoto(context),
        ),

        const SizedBox(height: AppDimensions.spacingSm),

        Text(l10n.profilePhoto, style: theme.textTheme.bodyMedium),

        const SizedBox(height: AppDimensions.spacingSm),

        // SECTION: Photo Actions
        Wrap(
          alignment: WrapAlignment.center,
          spacing: AppDimensions.spacingXs,

          children: [
            OutlinedButton.icon(
              onPressed: onSelectPhoto,

              icon: const Icon(Icons.image_outlined),

              label: Text(draft.hasPhoto ? l10n.changePhoto : l10n.selectPhoto),
            ),

            if (draft.hasPhoto)
              IconButton(
                tooltip: l10n.removePhoto,
                onPressed: onRemovePhoto,
                color: theme.colorScheme.error,
                icon: const Icon(Icons.delete_outline),
              ),
          ],
        ),
      ],
    );
  }

  // ==================================================
  // SECTION: Photo Preview
  // ==================================================

  Widget _buildPhoto(BuildContext context) {
    if (!draft.hasPhoto) {
      return _buildPlaceholder(context);
    }

    if (draft.newBytes != null) {
      return Image.memory(
        draft.newBytes!,
        fit: BoxFit.contain,

        errorBuilder: (context, error, stackTrace) {
          return _buildPhotoError(context);
        },
      );
    }

    try {
      final file = photoService!.resolvePhoto(draft.savedPath);

      return Image.file(
        file,
        fit: BoxFit.contain,

        errorBuilder: (context, error, stackTrace) {
          return _buildPhotoError(context);
        },
      );
    } catch (_) {
      return _buildPhotoError(context);
    }
  }

  // ==================================================
  // SECTION: Empty Photo Placeholder
  // ==================================================

  Widget _buildPlaceholder(BuildContext context) {
    return Icon(
      Icons.person_outline,
      size: AppDimensions.spacingXl * 2,
      color: Theme.of(context).colorScheme.onSurfaceVariant,
    );
  }

  // ==================================================
  // SECTION: Photo Error
  // ==================================================

  Widget _buildPhotoError(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Tooltip(
      message: l10n.photoLoadError,

      child: Icon(
        Icons.broken_image_outlined,
        color: Theme.of(context).colorScheme.error,
        size: AppDimensions.spacingXl,
      ),
    );
  }
}
