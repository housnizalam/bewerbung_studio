import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_dimensions.dart';
import '../../../l10n/app_localizations.dart';

import '../../../shared/widgets/app_list_header.dart';
import '../../../shared/widgets/app_save_toolbar.dart';
import '../../../shared/widgets/app_delete_dialog.dart';

import '../models/education_entry.dart';
import '../models/education_state.dart';
import '../providers/education_provider.dart';
import '../widgets/education_dialog.dart';
import '../widgets/education_list.dart';

// ==================================================
// SECTION: Education Page
// ==================================================

class EducationPage extends ConsumerWidget {
  const EducationPage({super.key});

  // ==================================================
  // SECTION: Page State
  // ==================================================

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final education = ref.watch(educationProvider);

    return education.when(
      loading: () {
        return const Center(child: CircularProgressIndicator());
      },

      error: (error, stackTrace) {
        return _buildError(context, ref);
      },

      data: (state) {
        return _buildContent(context, ref, state);
      },
    );
  }

  // ==================================================
  // SECTION: Page Content
  // ==================================================

  Widget _buildContent(
    BuildContext context,
    WidgetRef ref,
    EducationState state,
  ) {
    final l10n = AppLocalizations.of(context)!;
    final notifier = ref.read(educationProvider.notifier);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,

      children: [
        // SECTION: Education Header

        AppListHeader(
          title: l10n.educationPageTitle,
          icon: Icons.school_outlined,

          action: ElevatedButton.icon(
            onPressed: state.isSaving
                ? null
                : () => _openEducationDialog(context, ref),

            icon: const Icon(Icons.add),

            label: Text(l10n.add),
          ),
        ),

        const SizedBox(height: AppDimensions.spacingLg),

        // SECTION: Education List
        Expanded(
          child: EducationList(
            state: state,

            onToggle: notifier.toggleEntry,

            onEdit: (entry) {
              _openEducationDialog(context, ref, entry: entry);
            },

            onDelete: (id) {
              final entry = state.draftEntries.firstWhere(
                (entry) => entry.id == id,
              );

              _deleteEntry(context, ref, entry);
            },

            onReorder: notifier.reorder,
          ),
        ),

        const SizedBox(height: AppDimensions.spacingMd),

        // SECTION: Save Toolbar
        AppSaveToolbar(
          hasUnsavedChanges: state.hasUnsavedChanges,
          isSaving: state.isSaving,

          unsavedChangesLabel: l10n.educationUnsavedChanges,

          onSave: () => _save(context, ref),

          onDiscard: () => _discardChanges(context, ref),
        ),
      ],
    );
  }

  // ==================================================
  // SECTION: Add & Edit Education
  // ==================================================

  Future<void> _openEducationDialog(
    BuildContext context,
    WidgetRef ref, {
    EducationEntry? entry,
  }) async {
    final result = await showDialog<EducationDialogResult>(
      context: context,

      builder: (context) {
        return EducationDialog(entry: entry);
      },
    );

    if (!context.mounted || result == null) {
      return;
    }

    final current = ref.read(educationProvider).asData?.value;

    if (current == null || current.isSaving) {
      return;
    }

    final notifier = ref.read(educationProvider.notifier);

    if (entry == null) {
      notifier.addEntry(
        title: result.title,
        institution: result.institution,
        location: result.location,
        startDate: result.startDate,
        endDate: result.endDate,
        description: result.description,
      );
    } else {
      notifier.updateEntry(
        id: entry.id,
        title: result.title,
        institution: result.institution,
        location: result.location,
        startDate: result.startDate,
        endDate: result.endDate,
        description: result.description,
      );
    }
  }

  // ==================================================
  // SECTION: Delete Confirmation
  // ==================================================

  Future<void> _deleteEntry(
    BuildContext context,
    WidgetRef ref,
    EducationEntry entry,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,

      builder: (context) {
        final l10n = AppLocalizations.of(context)!;

        return AppDeleteDialog(
          title: l10n.educationDeleteTitle,
          message: l10n.educationDeleteMessage(entry.title),
        );
      },
    );

    if (!context.mounted || confirmed != true) {
      return;
    }

    final current = ref.read(educationProvider).asData?.value;

    if (current == null || current.isSaving) {
      return;
    }

    ref.read(educationProvider.notifier).deleteEntry(entry.id);
  }

  // ==================================================
  // SECTION: Save Education
  // ==================================================

  Future<void> _save(BuildContext context, WidgetRef ref) async {
    try {
      await ref.read(educationProvider.notifier).save();

      if (!context.mounted) return;

      final l10n = AppLocalizations.of(context)!;

      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(l10n.educationSaved)));
    } catch (error) {
      debugPrint('Education save failed: $error');

      if (!context.mounted) return;

      final l10n = AppLocalizations.of(context)!;

      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(l10n.educationSaveError)));
    }
  }

  // ==================================================
  // SECTION: Discard Confirmation
  // ==================================================

  Future<void> _discardChanges(BuildContext context, WidgetRef ref) async {
    final confirmed = await showDialog<bool>(
      context: context,

      builder: (context) {
        final l10n = AppLocalizations.of(context)!;

        return AppDeleteDialog(
          title: l10n.educationDiscardTitle,
          message: l10n.discardChangesMessage,
          confirmLabel: l10n.educationDiscardConfirm,
          confirmationIcon: Icons.undo,
        );
      },
    );

    if (!context.mounted || confirmed != true) {
      return;
    }

    final current = ref.read(educationProvider).asData?.value;

    if (current == null || current.isSaving) {
      return;
    }

    ref.read(educationProvider.notifier).discardChanges();
  }

  // ==================================================
  // SECTION: Loading Error
  // ==================================================

  Widget _buildError(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);

    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,

        children: [
          Icon(
            Icons.error_outline,
            size: AppDimensions.spacingXl * 1.5,
            color: theme.colorScheme.error,
          ),

          const SizedBox(height: AppDimensions.spacingMd),

          Text(l10n.educationLoadError, textAlign: TextAlign.center),

          const SizedBox(height: AppDimensions.spacingMd),

          ElevatedButton.icon(
            onPressed: () {
              ref.invalidate(educationProvider);
            },

            icon: const Icon(Icons.refresh),

            label: Text(l10n.educationRetry),
          ),
        ],
      ),
    );
  }
}
