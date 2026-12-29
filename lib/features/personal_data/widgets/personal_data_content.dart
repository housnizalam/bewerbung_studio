import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_dimensions.dart';
import '../../../l10n/app_localizations.dart';
import '../providers/personal_data_provider.dart';
import 'personal_form/personal_data_form.dart';

// ==================================================
// SECTION: Personal Data Content
// ==================================================

class PersonalDataContent extends ConsumerWidget {
  final GlobalKey? formKey;
  const PersonalDataContent({super.key, this.formKey});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;

    final personalData = ref.watch(personalDataProvider);

    return personalData.when(
      // SECTION: Loading State

      loading: () => const Center(child: CircularProgressIndicator()),

      // SECTION: Error State
      error: (error, stackTrace) => Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(l10n.personalDataLoadError, textAlign: TextAlign.center),

            const SizedBox(height: AppDimensions.spacingMd),

            OutlinedButton.icon(
              onPressed: () {
                ref.invalidate(personalDataProvider);
              },
              icon: const Icon(Icons.refresh),
              label: Text(l10n.retry),
            ),
          ],
        ),
      ),

      // SECTION: Loaded Data
      data: (data) => PersonalDataForm(key: formKey, initialData: data),
    );
  }
}
