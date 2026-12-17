import 'package:flutter/material.dart';

import '../../../../core/theme/app_dimensions.dart';
import '../../../../core/validation/app_validators.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/widgets/app_form_section.dart';
import '../../../../shared/widgets/app_text_field.dart';

import 'personal_form_controllers.dart';

// ==================================================
// SECTION: Online Profiles Section
// ==================================================

class OnlineProfilesSection extends StatelessWidget {
  final PersonalFormControllers controllers;

  const OnlineProfilesSection({super.key, required this.controllers});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    // SECTION: Shared URL Validator

    String? validateUrl(String? value) {
      return AppValidators.isValidUrl(value) ? null : l10n.invalidUrl;
    }

    return AppFormSection(
      title: l10n.onlineProfiles,
      icon: Icons.language,

      child: Column(
        children: [
          AppTextField(
            label: l10n.website,
            controller: controllers.website,
            prefixIcon: Icons.language,
            keyboardType: TextInputType.url,
            validator: validateUrl,
          ),

          const SizedBox(height: AppDimensions.spacingMd),

          AppTextField(
            label: l10n.linkedIn,
            controller: controllers.linkedIn,
            prefixIcon: Icons.business_outlined,
            keyboardType: TextInputType.url,
            validator: validateUrl,
          ),

          const SizedBox(height: AppDimensions.spacingMd),

          AppTextField(
            label: l10n.github,
            controller: controllers.github,
            prefixIcon: Icons.code,
            keyboardType: TextInputType.url,
            validator: validateUrl,
          ),
        ],
      ),
    );
  }
}
