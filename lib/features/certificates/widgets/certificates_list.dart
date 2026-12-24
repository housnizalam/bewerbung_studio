import 'package:flutter/material.dart';

import '../../../core/theme/app_dimensions.dart';
import '../../../l10n/app_localizations.dart';
import '../../../shared/widgets/app_list_item.dart';

import '../models/certificate.dart';
import '../models/certificates_state.dart';
import 'certificates_statistics.dart';

// SECTION: Certificates List

class CertificatesList extends StatelessWidget {
  final CertificatesState state;

  final ValueChanged<String> onToggle;
  final ReorderCallback onReorder;

  final ValueChanged<Certificate> onPreview;
  final ValueChanged<Certificate>? onEdit;
  final ValueChanged<Certificate>? onDelete;

  const CertificatesList({
    super.key,
    required this.state,
    required this.onToggle,
    required this.onReorder,
    required this.onPreview,
    this.onEdit,
    this.onDelete,
  });

  // SECTION: Certificates List Layout

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    // SECTION: Empty List Layout

    if (state.draftCertificates.isEmpty) {
      return ListView(
        padding: const EdgeInsets.all(AppDimensions.spacingLg),

        children: [
          CertificatesStatistics(state: state),

          const SizedBox(height: AppDimensions.spacingLg),

          _buildEmptyState(context),
        ],
      );
    }

    return ReorderableListView.builder(
      buildDefaultDragHandles: false,

      // SECTION: Dragging Mouse Cursor
      proxyDecorator: (child, index, animation) {
        return MouseRegion(
          cursor: SystemMouseCursors.grabbing,

          child: Material(
            color: Colors.transparent,
            elevation: 6,
            child: child,
          ),
        );
      },

      // SECTION: Scrollable Statistics Header
      header: Padding(
        padding: const EdgeInsets.only(bottom: AppDimensions.spacingLg),

        child: CertificatesStatistics(state: state),
      ),

      itemCount: state.draftCertificates.length,

      padding: const EdgeInsets.all(AppDimensions.spacingLg),

      // SECTION: Reorder Index Compatibility
      onReorderItem: (oldIndex, newIndex) {
        if (state.isSaving) return;

        final originalIndex = newIndex > oldIndex ? newIndex + 1 : newIndex;

        onReorder(oldIndex, originalIndex);
      },

      // SECTION: Certificate List Items
      itemBuilder: (context, index) {
        final certificate = state.draftCertificates[index];

        return AppListItem(
          key: ValueKey(certificate.id),

          title: certificate.displayTitle,
          subtitle: [
            if (certificate.title.isNotEmpty) certificate.filename,
            if (certificate.issuer.isNotEmpty) certificate.issuer,
            if (certificate.issueDate != null)
              MaterialLocalizations.of(context)
                  .formatMediumDate(certificate.issueDate!),
          ].join(' · '),
          preview: IconButton(
            tooltip: l10n.certificatePreview,
            onPressed: state.isSaving ? null : () => onPreview(certificate),
            icon: const Icon(Icons.visibility_outlined),
          ),
          isActive: certificate.isActive,
          enabled: !state.isSaving,

          reorderIndex: index,

          toggleTooltip: certificate.isActive
              ? l10n.certificatesDeactivate
              : l10n.certificatesActivate,

          editTooltip: l10n.certificatesEdit,
          deleteTooltip: l10n.certificatesDelete,

          onToggle: () => onToggle(certificate.id),

          onEdit: onEdit == null ? null : () => onEdit!(certificate),

          onDelete: onDelete == null ? null : () => onDelete!(certificate),
        );
      },
    );
  }

  // SECTION: Empty Certificates State

  Widget _buildEmptyState(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppDimensions.spacingXl),

      child: Column(
        mainAxisSize: MainAxisSize.min,

        children: [
          Icon(
            Icons.workspace_premium_outlined,
            size: AppDimensions.spacingXl * 2,
            color: theme.colorScheme.primary,
          ),

          const SizedBox(height: AppDimensions.spacingMd),

          Text(
            l10n.certificatesEmpty,
            style: theme.textTheme.bodyLarge,
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
