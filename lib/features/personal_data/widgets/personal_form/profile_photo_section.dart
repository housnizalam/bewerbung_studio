import 'package:flutter/material.dart';

import '../../../../core/theme/app_dimensions.dart';
import '../../../../l10n/app_localizations.dart';

// ==================================================
// SECTION: Profile Photo Section
// ==================================================

class ProfilePhotoSection extends StatelessWidget {
  const ProfilePhotoSection({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // SECTION: Photo Placeholder

        Container(
          width: AppDimensions.profilePhotoWidth,
          height: AppDimensions.profilePhotoHeight,
          decoration: BoxDecoration(
            color: theme.colorScheme.surfaceContainerLow,
            borderRadius: BorderRadius.circular(AppDimensions.radiusMd),
            border: Border.all(color: theme.colorScheme.outlineVariant),
          ),
          child: Icon(
            Icons.person_outline,
            size: AppDimensions.spacingXl * 2,
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),

        const SizedBox(height: AppDimensions.spacingSm),

        Text(l10n.profilePhoto, style: theme.textTheme.bodyMedium),

        const SizedBox(height: AppDimensions.spacingSm),

        // SECTION: Photo Selection Button
        OutlinedButton.icon(
          onPressed: null,
          icon: const Icon(Icons.image_outlined),
          label: Text(l10n.selectPhoto),
        ),
      ],
    );
  }
}
