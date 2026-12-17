import 'package:flutter/material.dart';

import '../../../../core/theme/app_dimensions.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/widgets/app_form_row.dart';
import '../../../../shared/widgets/app_form_section.dart';
import '../../../../shared/widgets/app_text_field.dart';
import 'personal_form_controllers.dart';
import '../../../../core/validation/app_validators.dart';

// ==================================================
// SECTION: Contact Details Section
// ==================================================

class ContactDetailsSection extends StatelessWidget {
  final PersonalFormControllers controllers;

  const ContactDetailsSection({super.key, required this.controllers});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return AppFormSection(
      title: l10n.contactDetails,
      icon: Icons.contact_mail_outlined,

      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,

        children: [
          // SECTION: Email and Phone

          AppFormRow(
            first: AppTextField(
              label: l10n.email,
              controller: controllers.email,
              prefixIcon: Icons.email_outlined,
              keyboardType: TextInputType.emailAddress,

              validator: (value) {
                return AppValidators.isValidEmail(value)
                    ? null
                    : l10n.invalidEmail;
              },
            ),

            second: AppTextField(
              label: l10n.phone,
              controller: controllers.phone,
              prefixIcon: Icons.phone_outlined,
              keyboardType: TextInputType.phone,

              validator: (value) {
                return AppValidators.isValidPhone(value)
                    ? null
                    : l10n.invalidPhone;
              },
            ),
          ),
          const SizedBox(height: AppDimensions.spacingMd),

          // SECTION: Street and Postal Code
          AppFormRow(
            firstFlex: 3,
            secondFlex: 1,
            first: AppTextField(
              label: l10n.street,
              controller: controllers.street,
              prefixIcon: Icons.home_outlined,
            ),

            second: AppTextField(
              label: l10n.postalCode,
              controller: controllers.postalCode,
            ),
          ),

          const SizedBox(height: AppDimensions.spacingMd),

          // SECTION: City and Country
          AppFormRow(
            first: AppTextField(label: l10n.city, controller: controllers.city),

            second: AppTextField(
              label: l10n.country,
              controller: controllers.country,
              prefixIcon: Icons.public,
            ),
          ),
        ],
      ),
    );
  }
}
