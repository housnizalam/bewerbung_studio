import 'package:flutter/material.dart';

import '../../../../core/theme/app_dimensions.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/widgets/app_form_row.dart';
import '../../../../shared/widgets/app_form_section.dart';
import '../../../../shared/widgets/app_text_field.dart';

import 'personal_form_controllers.dart';
import 'profile_photo_section.dart';

// ==================================================
// SECTION: Personal Information Section
// ==================================================

class PersonalInformationSection extends StatelessWidget {
  final PersonalFormControllers controllers;
  final VoidCallback onSelectBirthDate;
  final VoidCallback onClearBirthDate;

  const PersonalInformationSection({
    super.key,
    required this.controllers,
    required this.onSelectBirthDate,
    required this.onClearBirthDate,
  });

  // ==================================================
  // SECTION: Responsive Section Layout
  // ==================================================

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return AppFormSection(
      title: l10n.personalInformation,
      icon: Icons.person_outline,

      child: LayoutBuilder(
        builder: (context, constraints) {
          final isWide =
              constraints.maxWidth >= AppDimensions.profilePhotoBreakpoint;

          if (isWide) {
            return Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(child: _buildFields(context)),

                const SizedBox(width: AppDimensions.spacingLg),

                const ProfilePhotoSection(),
              ],
            );
          }

          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const ProfilePhotoSection(),

              const SizedBox(height: AppDimensions.spacingLg),

              _buildFields(context),
            ],
          );
        },
      ),
    );
  }

  // ==================================================
  // SECTION: Personal Information Fields
  // ==================================================

  Widget _buildFields(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,

      children: [
        AppFormRow(
          firstFlex: 2,
          secondFlex: 1,
          first: AppTextField(
            label: l10n.firstName,
            controller: controllers.firstName,
          ),

          second: AppTextField(
            label: l10n.lastName,
            controller: controllers.lastName,
          ),
        ),

        const SizedBox(height: AppDimensions.spacingMd),

        AppFormRow(
          first: AppTextField(
            label: l10n.jobTitle,
            controller: controllers.jobTitle,
            prefixIcon: Icons.work_outline,
          ),

          // SECTION: Birth Date Field
          second: TextFormField(
            controller: controllers.birthDate,
            readOnly: true,
            onTap: onSelectBirthDate,

            decoration: InputDecoration(
              labelText: l10n.birthDate,

              prefixIcon: IconButton(
                tooltip: l10n.selectDate,
                onPressed: onSelectBirthDate,
                icon: const Icon(Icons.calendar_today_outlined),
              ),

              suffixIcon: IconButton(
                tooltip: l10n.clearDate,
                onPressed: onClearBirthDate,
                icon: const Icon(Icons.clear),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
