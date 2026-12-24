import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_dimensions.dart';
import '../../../l10n/app_localizations.dart';

import '../../../shared/widgets/app_list_header.dart';
import '../../../shared/widgets/app_list_statistics.dart';
import '../../../shared/widgets/app_save_toolbar.dart';
import '../../../shared/widgets/app_delete_dialog.dart';

import '../models/project_entry.dart';
import '../models/projects_state.dart';
import '../providers/projects_provider.dart';

import '../services/project_image_picker.dart';
import '../services/project_image_processor.dart';

import '../widgets/project_dialog.dart';
import '../widgets/projects_list.dart';

// ==================================================
// SECTION: Projects Page
// ==================================================

class ProjectsPage extends ConsumerWidget {
  final ProjectImagePicker imagePicker;
  final ProjectImageProcessor imageProcessor;

  const ProjectsPage({
    super.key,
    this.imagePicker = const ProjectImagePicker(),
    this.imageProcessor = const ProjectImageProcessor(),
  });

  // ==================================================
  // SECTION: Page State
  // ==================================================

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final projects = ref.watch(projectsProvider);

    return projects.when(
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
    ProjectsState state,
  ) {
    final l10n = AppLocalizations.of(context)!;
    final notifier = ref.read(projectsProvider.notifier);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,

      children: [
        // SECTION: Projects Header

        AppListHeader(
          title: l10n.projectsPageTitle,
          icon: Icons.folder_outlined,

          action: ElevatedButton.icon(
            onPressed: state.isSaving
                ? null
                : () => _openProjectDialog(context, ref),

            icon: const Icon(Icons.add),

            label: Text(l10n.add),
          ),
        ),

        const SizedBox(height: AppDimensions.spacingLg),

        // SECTION: Projects Statistics
        AppListStatistics(
          totalCount: state.totalCount,
          activeCount: state.activeCount,
          inactiveCount: state.inactiveCount,

          totalLabel: l10n.projectsTotal,
          activeLabel: l10n.projectsActive,
          inactiveLabel: l10n.projectsInactive,
        ),

        const SizedBox(height: AppDimensions.spacingLg),

        // SECTION: Projects List
        Expanded(
          child: SingleChildScrollView(
            child: ProjectsList(
              projects: state.draftProjects,

              enabled: !state.isSaving,

              onToggle: notifier.toggleProject,

              onEdit: (project) {
                _openProjectDialog(context, ref, project: project);
              },

              onDelete: (id) {
                final project = state.draftProjects.firstWhere(
                  (project) => project.id == id,
                );

                _deleteProject(context, ref, project);
              },

              onReorder: notifier.reorder,
            ),
          ),
        ),

        const SizedBox(height: AppDimensions.spacingMd),

        // SECTION: Save Toolbar
        AppSaveToolbar(
          hasUnsavedChanges: state.hasUnsavedChanges,

          isSaving: state.isSaving,

          unsavedChangesLabel: l10n.projectsUnsavedChanges,

          onSave: () => _save(context, ref),

          onDiscard: () => _discardChanges(context, ref),
        ),
      ],
    );
  }

  // ==================================================
  // SECTION: Add & Edit Project
  // ==================================================

  Future<void> _openProjectDialog(
    BuildContext context,
    WidgetRef ref, {
    ProjectEntry? project,
  }) async {
    final existingImageFuture = project?.hasImage == true
        ? _readExistingImage(ref, project!.imagePath)
        : null;

    final result = await showDialog<ProjectDialogResult>(
      context: context,

      builder: (context) {
        if (existingImageFuture == null) {
          return ProjectDialog(
            project: project,
            pickImage: imagePicker.pick,
            imageProcessor: imageProcessor,
          );
        }

        return FutureBuilder<Uint8List?>(
          future: existingImageFuture,

          builder: (context, snapshot) {
            if (snapshot.connectionState != ConnectionState.done) {
              return const AlertDialog(
                content: Center(
                  heightFactor: 1,
                  child: CircularProgressIndicator(),
                ),
              );
            }

            return ProjectDialog(
              project: project,
              existingImageBytes: snapshot.data,
              pickImage: imagePicker.pick,
              imageProcessor: imageProcessor,
            );
          },
        );
      },
    );

    if (!context.mounted || result == null) {
      return;
    }

    final current = ref.read(projectsProvider).asData?.value;

    if (current == null || current.isSaving) {
      return;
    }

    try {
      final notifier = ref.read(projectsProvider.notifier);

      var imagePath = result.imagePath;

      // SECTION: Stage New Image

      if (result.imageBytes != null) {
        imagePath = await notifier.stageImage(bytes: result.imageBytes!);
      }

      // SECTION: Add or Update Draft

      if (project == null) {
        notifier.addProject(
          title: result.title,
          description: result.description,
          technologies: result.technologies,
          projectUrl: result.projectUrl,
          imagePath: imagePath,
          imageFormat: result.imageFormat,
        );
      } else {
        notifier.updateProject(
          id: project.id,
          title: result.title,
          description: result.description,
          technologies: result.technologies,
          projectUrl: result.projectUrl,
          imagePath: imagePath,
          imageFormat: result.imageFormat,
        );
      }
    } catch (error) {
      debugPrint('Project update failed: $error');

      if (!context.mounted) return;

      final l10n = AppLocalizations.of(context)!;

      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(l10n.projectsUpdateError)));
    }
  }

  // ==================================================
  // SECTION: Read Existing Project Image
  // ==================================================

  Future<Uint8List?> _readExistingImage(WidgetRef ref, String imagePath) async {
    try {
      final imageService = ref.read(projectImageServiceProvider);

      return await imageService.readImage(imagePath);
    } catch (error) {
      debugPrint('Project image loading failed: $error');

      return null;
    }
  }

  // ==================================================
  // SECTION: Delete Confirmation
  // ==================================================

  Future<void> _deleteProject(
    BuildContext context,
    WidgetRef ref,
    ProjectEntry project,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,

      builder: (context) {
        final l10n = AppLocalizations.of(context)!;

        return AppDeleteDialog(
          title: l10n.projectsDeleteTitle,

          message: l10n.projectsDeleteMessage(project.title),
        );
      },
    );

    if (!context.mounted || confirmed != true) {
      return;
    }

    final current = ref.read(projectsProvider).asData?.value;

    if (current == null || current.isSaving) {
      return;
    }

    ref.read(projectsProvider.notifier).deleteProject(project.id);
  }

  // ==================================================
  // SECTION: Save Projects
  // ==================================================

  Future<void> _save(BuildContext context, WidgetRef ref) async {
    try {
      await ref.read(projectsProvider.notifier).save();

      if (!context.mounted) return;

      final l10n = AppLocalizations.of(context)!;

      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(l10n.projectsSaved)));
    } catch (error) {
      debugPrint('Projects save failed: $error');

      if (!context.mounted) return;

      final l10n = AppLocalizations.of(context)!;

      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(l10n.projectsSaveError)));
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
          title: l10n.projectsDiscardTitle,

          message: l10n.discardChangesMessage,

          confirmLabel: l10n.projectsDiscardConfirm,

          confirmationIcon: Icons.undo,
        );
      },
    );

    if (!context.mounted || confirmed != true) {
      return;
    }

    final current = ref.read(projectsProvider).asData?.value;

    if (current == null || current.isSaving) {
      return;
    }

    await ref.read(projectsProvider.notifier).discardChanges();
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

          Text(l10n.projectsLoadError, textAlign: TextAlign.center),

          const SizedBox(height: AppDimensions.spacingMd),

          ElevatedButton.icon(
            onPressed: () {
              ref.invalidate(projectsProvider);
            },

            icon: const Icon(Icons.refresh),

            label: Text(l10n.projectsRetry),
          ),
        ],
      ),
    );
  }
}
