import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_dimensions.dart';
import '../../../l10n/app_localizations.dart';

import '../../../shared/widgets/app_list_header.dart';
import '../../../shared/widgets/app_save_toolbar.dart';

import '../models/certificates_state.dart';
import '../providers/certificates_provider.dart';
import '../widgets/certificates_list.dart';
import '../../../shared/widgets/app_delete_dialog.dart';

import '../models/certificate.dart';
import '../widgets/certificate_dialog.dart';

// SECTION: Certificates Page

class CertificatesPage extends ConsumerWidget {
  const CertificatesPage({super.key});

  // SECTION: Certificates State

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final certificates = ref.watch(certificatesProvider);

    return certificates.when(
      loading: () => const Center(child: CircularProgressIndicator()),

      error: (error, stackTrace) {
        return _buildErrorState(context, ref);
      },

      data: (state) {
        return _buildPageContent(context, ref, state);
      },
    );
  }

  // SECTION: Certificates Page Content

  Widget _buildPageContent(
    BuildContext context,
    WidgetRef ref,
    CertificatesState state,
  ) {
    final l10n = AppLocalizations.of(context)!;

    final notifier = ref.read(certificatesProvider.notifier);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,

      children: [
        Expanded(
          child: Card(
            margin: EdgeInsets.zero,
            clipBehavior: Clip.antiAlias,

            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,

              children: [
                // SECTION: Certificates Header

                AppListHeader(
                  title: l10n.certificatesPageTitle,

                  icon: Icons.workspace_premium_outlined,

                  action: ElevatedButton.icon(
                    onPressed: state.isSaving
                        ? null
                        : () => _editCertificate(context, ref),

                    icon: const Icon(Icons.add),

                    label: Text(l10n.certificatesAdd),
                  ),
                ),

                // SECTION: Certificates List
                Expanded(
                  child: CertificatesList(
                    state: state,

                    onPreview: (item) =>
                        showCertificatePreview(context, ref, item),
                    onToggle: notifier.toggleCertificate,

                    onReorder: notifier.reorderCertificates,

                    onEdit: (certificate) {
                      _editCertificate(context, ref, certificate);
                    },

                    onDelete: (certificate) {
                      _deleteCertificate(context, ref, certificate);
                    },
                  ),
                ),
              ],
            ),
          ),
        ),

        const SizedBox(height: AppDimensions.spacingMd),

        // SECTION: Save Toolbar
        AppSaveToolbar(
          hasUnsavedChanges: state.hasUnsavedChanges,

          isSaving: state.isSaving,

          unsavedChangesLabel: l10n.certificatesUnsavedChanges,

          onSave: () => _saveCertificates(context, ref),

          onDiscard: () => _discardChanges(context, ref),
        ),
      ],
    );
  }

  // SECTION: Add or edit certificate

  Future<void> _editCertificate(
    BuildContext context,
    WidgetRef ref, [
    Certificate? certificate,
  ]) async {
    final result = await showDialog<Certificate>(
      context: context,
      builder: (_) => CertificateDialog(certificate: certificate),
    );
    if (context.mounted && result != null) {
      ref.read(certificatesProvider.notifier).apply(result);
    }
  }

  // SECTION: Delete Certificate
  Future<void> _deleteCertificate(
    BuildContext context,
    WidgetRef ref,
    Certificate certificate,
  ) async {
    final l10n = AppLocalizations.of(context)!;

    final confirmed = await showDialog<bool>(
      context: context,

      builder: (context) {
        return AppDeleteDialog(
          title: l10n.certificatesDeleteTitle,

          message: l10n.certificatesDeleteMessage(certificate.displayTitle),
        );
      },
    );

    if (!context.mounted || confirmed != true) {
      return;
    }

    ref.read(certificatesProvider.notifier).deleteCertificate(certificate.id);
  }

  // SECTION: Save Certificates

  Future<void> _saveCertificates(BuildContext context, WidgetRef ref) async {
    try {
      await ref.read(certificatesProvider.notifier).save();

      if (!context.mounted) return;

      final l10n = AppLocalizations.of(context)!;

      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(l10n.certificatesSaved)));
    } catch (error) {
      debugPrint('Certificates save failed: $error');

      if (!context.mounted) return;

      final l10n = AppLocalizations.of(context)!;

      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(l10n.certificatesSaveError)));
    }
  }

  // SECTION: Discard Unsaved Changes

  Future<void> _discardChanges(BuildContext context, WidgetRef ref) async {
    final l10n = AppLocalizations.of(context)!;

    final confirmed = await showDialog<bool>(
      context: context,

      builder: (context) {
        return AppDeleteDialog(
          title: l10n.discardChangesTitle,
          message: l10n.discardChangesMessage,

          confirmLabel: l10n.discardChanges,
          confirmationIcon: Icons.undo,
        );
      },
    );

    if (!context.mounted || confirmed != true) {
      return;
    }

    ref.read(certificatesProvider.notifier).discardChanges();
  }

  // SECTION: Certificates Load Error

  Widget _buildErrorState(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;

    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,

        children: [
          Text(l10n.certificatesLoadError, textAlign: TextAlign.center),

          const SizedBox(height: AppDimensions.spacingMd),

          OutlinedButton.icon(
            onPressed: () {
              ref.invalidate(certificatesProvider);
            },

            icon: const Icon(Icons.refresh),

            label: Text(l10n.retry),
          ),
        ],
      ),
    );
  }
}
