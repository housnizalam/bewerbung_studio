import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_dimensions.dart';
import '../../l10n/app_localizations.dart';
import '../navigation/app_destination.dart';
import 'language_switch.dart';

// ==================================================
// SECTION: Application Header
// ==================================================

class AppHeader extends StatelessWidget {
  final AppDestination destination;
  final Locale currentLocale;
  final ValueChanged<Locale> onLocaleChanged;

  const AppHeader({
    super.key,
    required this.destination,
    required this.currentLocale,
    required this.onLocaleChanged,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);

    return Container(
      height: AppDimensions.headerHeight,
      padding: const EdgeInsets.symmetric(horizontal: AppDimensions.spacingLg),
      decoration: const BoxDecoration(
        color: AppColors.surface,
        border: Border(bottom: BorderSide(color: AppColors.border)),
      ),
      child: Row(
        children: [
          // ==================================================
          // SECTION: Page Title
          // ==================================================

          Expanded(
            child: Text(
              destination.label(l10n),
              style: theme.textTheme.headlineMedium,
              overflow: TextOverflow.ellipsis,
            ),
          ),

          // ==================================================
          // SECTION: Language Selection
          // ==================================================
          LanguageSwitch(
            currentLocale: currentLocale,
            onLocaleChanged: onLocaleChanged,
          ),
        ],
      ),
    );
  }
}
