import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_dimensions.dart';
import '../../../l10n/app_localizations.dart';
import '../../personal_data/models/personal_data.dart';
import '../../personal_data/providers/personal_data_provider.dart';
import '../providers/dashboard_preview_provider.dart';
import 'dashboard_panel.dart';

class DashboardProfile extends ConsumerWidget {
  final VoidCallback onEdit;

  const DashboardProfile({super.key, required this.onEdit});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final profile = ref.watch(personalDataProvider);
    return DashboardPanel(
      title: l10n.dashboardProfile,
      icon: Icons.person_outline,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          profile.when(
            data: (person) => _ProfileDetails(person: person),
            loading: () => const LinearProgressIndicator(),
            error: (_, _) => Text(l10n.dashboardProfileUnavailable),
          ),
          const SizedBox(height: AppDimensions.spacingSm),
          OutlinedButton.icon(
            onPressed: onEdit,
            icon: const Icon(Icons.edit_outlined),
            label: Text(l10n.dashboardEditProfile),
          ),
        ],
      ),
    );
  }
}

class _ProfileDetails extends ConsumerWidget {
  final PersonalData person;
  const _ProfileDetails({required this.person});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final location = [
      person.postalCode,
      person.city,
      person.country,
    ].map((value) => value.trim()).where((value) => value.isNotEmpty).join(' ');
    final contact = [
      (Icons.mail_outline, person.email.trim()),
      (Icons.phone_outlined, person.phone.trim()),
      (Icons.place_outlined, location),
      (Icons.language_outlined, person.website.trim()),
    ].where((item) => item.$2.isNotEmpty);
    final photo = person.photoPath.isEmpty
        ? null
        : ref.watch(dashboardPhotoProvider(person.photoPath)).asData?.value;
    final placeholder = const Center(
      child: Icon(
        Icons.person_outline,
        size: AppDimensions.spacingXl,
        color: AppColors.textSecondary,
      ),
    );
    final empty =
        person.fullName.isEmpty &&
        person.jobTitle.trim().isEmpty &&
        contact.isEmpty &&
        photo == null;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(AppDimensions.radiusMd),
          child: ColoredBox(
            color: AppColors.fieldSurface,
            child: SizedBox(
              width: AppDimensions.dashboardPhotoWidth,
              height: AppDimensions.dashboardPhotoHeight,
              child: photo == null
                  ? placeholder
                  : Image.memory(
                      photo,
                      key: const ValueKey('dashboard-photo'),
                      fit: BoxFit.cover,
                      errorBuilder: (_, _, _) => placeholder,
                    ),
            ),
          ),
        ),
        const SizedBox(width: AppDimensions.spacingMd),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (person.fullName.isNotEmpty)
                Text(person.fullName, style: theme.textTheme.headlineMedium),
              if (person.jobTitle.trim().isNotEmpty)
                Text(person.jobTitle.trim(), style: theme.textTheme.bodyMedium),
              if (empty)
                Text(
                  l10n.dashboardProfileEmpty,
                  style: theme.textTheme.bodyMedium,
                ),
              if (contact.isNotEmpty) ...[
                if (person.fullName.isNotEmpty ||
                    person.jobTitle.trim().isNotEmpty)
                  const SizedBox(height: AppDimensions.spacingSm),
                for (final (icon, value) in contact)
                  Padding(
                    padding: const EdgeInsets.only(
                      bottom: AppDimensions.spacingXs,
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(
                          icon,
                          size: AppDimensions.spacingMd,
                          color: AppColors.textSecondary,
                        ),
                        const SizedBox(width: AppDimensions.spacingSm),
                        Expanded(
                          child: Text(value, style: theme.textTheme.bodySmall),
                        ),
                      ],
                    ),
                  ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}
