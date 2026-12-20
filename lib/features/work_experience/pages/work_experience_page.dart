import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_dimensions.dart';
import '../../../l10n/app_localizations.dart';

import '../../../shared/widgets/app_delete_dialog.dart';
import '../../../shared/widgets/app_list_header.dart';
import '../../../shared/widgets/app_save_toolbar.dart';

import '../models/work_experience.dart';
import '../models/work_experience_state.dart';
import '../providers/work_experience_provider.dart';
import '../widgets/work_experience_dialog.dart';
import '../widgets/work_experience_list.dart';

// ==================================================
// SECTION: Work Experience Page
// ==================================================

class WorkExperiencePage extends ConsumerWidget {
  const WorkExperiencePage({super.key});

  // ==================================================
  // SECTION: Work Experience State
  // ==================================================

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final experiences = ref.watch(workExperienceProvider);

    return experiences.when(
      loading: () => const Center(child: CircularProgressIndicator()),

      error: (error, stackTrace) {
        return _buildErrorState(context, ref);
      },

      data: (state) {
        return _buildPageContent(context, ref, state);
      },
    );
  }

  // ==================================================
  // SECTION: Work Experience Page Content
  // ==================================================

  Widget _buildPageContent(
    BuildContext context,
    WidgetRef ref,
    WorkExperienceState state,
  ) {
    final l10n = AppLocalizations.of(context)!;

    final notifier = ref.read(workExperienceProvider.notifier);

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
                // SECTION: Work Experience Header

                AppListHeader(
                  title: l10n.workExperience,

                  icon: Icons.work_outline,

                  action: ElevatedButton.icon(
                    onPressed: state.isSaving
                        ? null
                        : () => _openExperienceDialog(context, ref),

                    icon: const Icon(Icons.add),

                    label: Text(l10n.add),
                  ),
                ),

                // SECTION: Work Experience List
                Expanded(
                  child: WorkExperienceList(
                    state: state,

                    onToggle: notifier.toggleExperience,

                    onReorder: notifier.reorderExperiences,

                    onEdit: (experience) {
                      _openExperienceDialog(
                        context,
                        ref,
                        experience: experience,
                      );
                    },

                    onDelete: (experience) {
                      _deleteExperience(context, ref, experience);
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

          unsavedChangesLabel: l10n.workExperienceUnsavedChanges,

          onSave: () => _saveExperiences(context, ref),

          onDiscard: () => _discardChanges(context, ref),
        ),
      ],
    );
  }

  // ==================================================
  // SECTION: Add or Edit Work Experience
  // ==================================================

  Future<void> _openExperienceDialog(
    BuildContext context,
    WidgetRef ref, {
    WorkExperience? experience,
  }) async {
    final result = await showDialog<WorkExperienceDialogResult>(
      context: context,

      builder: (context) {
        return WorkExperienceDialog(experience: experience);
      },
    );

    if (!context.mounted || result == null) return;

    final notifier = ref.read(workExperienceProvider.notifier);

    if (experience == null) {
      notifier.addExperience(
        jobTitle: result.jobTitle,
        company: result.company,
        location: result.location,

        startDate: result.startDate,
        endDate: result.endDate,

        description: result.description,
      );
    } else {
      notifier.updateExperience(
        id: experience.id,

        jobTitle: result.jobTitle,
        company: result.company,
        location: result.location,

        startDate: result.startDate,
        endDate: result.endDate,

        description: result.description,
      );
    }
  }

  // ==================================================
  // SECTION: Delete Work Experience
  // ==================================================

  Future<void> _deleteExperience(
    BuildContext context,
    WidgetRef ref,
    WorkExperience experience,
  ) async {
    final l10n = AppLocalizations.of(context)!;

    final confirmed = await showDialog<bool>(
      context: context,

      builder: (context) {
        return AppDeleteDialog(
          title: l10n.workExperienceDeleteTitle,

          message: l10n.workExperienceDeleteMessage(experience.jobTitle),
        );
      },
    );

    if (!context.mounted || confirmed != true) return;

    ref.read(workExperienceProvider.notifier).deleteExperience(experience.id);
  }

  // ==================================================
  // SECTION: Save Work Experience
  // ==================================================

  Future<void> _saveExperiences(BuildContext context, WidgetRef ref) async {
    try {
      await ref.read(workExperienceProvider.notifier).save();

      if (!context.mounted) return;

      final l10n = AppLocalizations.of(context)!;

      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(l10n.workExperienceSaved)));
    } catch (error) {
      debugPrint('Work experience save failed: $error');

      if (!context.mounted) return;

      final l10n = AppLocalizations.of(context)!;

      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(l10n.workExperienceSaveError)));
    }
  }

  // ==================================================
  // SECTION: Discard Unsaved Changes
  // ==================================================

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

    if (!context.mounted || confirmed != true) return;

    ref.read(workExperienceProvider.notifier).discardChanges();
  }

  // ==================================================
  // SECTION: Work Experience Load Error
  // ==================================================

  Widget _buildErrorState(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;

    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,

        children: [
          Text(l10n.workExperienceLoadError, textAlign: TextAlign.center),

          const SizedBox(height: AppDimensions.spacingMd),

          OutlinedButton.icon(
            onPressed: () {
              ref.invalidate(workExperienceProvider);
            },

            icon: const Icon(Icons.refresh),

            label: Text(l10n.retry),
          ),
        ],
      ),
    );
  }
}
