import 'package:flutter/material.dart';

import '../../../../l10n/app_localizations.dart';
import '../../../../shared/widgets/app_form_section.dart';
import '../../../../shared/widgets/app_text_field.dart';

// ==================================================
// SECTION: Profile Summary Section
// ==================================================

class ProfileSummarySection extends StatelessWidget {
  final TextEditingController controller;

  const ProfileSummarySection({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return AppFormSection(
      title: l10n.profileSummary,
      icon: Icons.description_outlined,

      child: AppTextField(
        label: l10n.profileSummary,
        controller: controller,
        keyboardType: TextInputType.multiline,
        maxLines: 5,
      ),
    );
  }
}
