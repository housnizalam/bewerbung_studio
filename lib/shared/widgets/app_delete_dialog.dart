import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../l10n/app_localizations.dart';

// ==================================================
// SECTION: Shared Delete Confirmation Dialog
// ==================================================

class AppDeleteDialog extends StatelessWidget {
  final String title;
  final String message;
  final String? confirmLabel;
  final IconData confirmationIcon;

  const AppDeleteDialog({
    super.key,
    required this.title,
    required this.message,
    this.confirmLabel,
    this.confirmationIcon = Icons.delete_outline,
  });

  // ==================================================
  // SECTION: Dialog Layout
  // ==================================================

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return AlertDialog(
      icon: Icon(confirmationIcon, color: AppColors.error),

      title: Text(title),

      content: Text(message),

      // SECTION: Confirmation Actions
      actions: [
        TextButton(
          onPressed: () {
            Navigator.of(context).pop(false);
          },

          child: Text(l10n.dialogCancel),
        ),

        ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.error,
            foregroundColor: AppColors.surface,
          ),

          onPressed: () {
            Navigator.of(context).pop(true);
          },

          child: Text(confirmLabel ?? l10n.dialogDelete),
        ),
      ],
    );
  }
}
