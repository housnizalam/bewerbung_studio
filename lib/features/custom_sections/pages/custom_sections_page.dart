import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_dimensions.dart';
import '../../../l10n/app_localizations.dart';

import '../../../shared/widgets/app_list_header.dart';
import '../../../shared/widgets/app_save_toolbar.dart';

import '../models/custom_sections_state.dart';
import '../providers/custom_sections_provider.dart';
import '../widgets/custom_sections_list.dart';
import '../../../shared/widgets/app_delete_dialog.dart';

import '../models/custom_section.dart';
import '../widgets/custom_section_dialog.dart';

// SECTION: Custom Sections Page

class CustomSectionsPage extends ConsumerWidget {
  const CustomSectionsPage({super.key});

  // SECTION: Custom Sections State

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final customSections = ref.watch(customSectionsProvider);

    return customSections.when(
      loading: () => const Center(child: CircularProgressIndicator()),

      error: (error, stackTrace) {
        return _buildErrorState(context, ref);
      },

      data: (state) {
        return _buildPageContent(context, ref, state);
      },
    );
  }

  // SECTION: Custom Sections Page Content

  Widget _buildPageContent(
    BuildContext context,
    WidgetRef ref,
    CustomSectionsState state,
  ) {
    final l10n = AppLocalizations.of(context)!;

    final notifier = ref.read(customSectionsProvider.notifier);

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
                // SECTION: Custom Sections Header

                AppListHeader(
                  title: l10n.customSections,

                  icon: Icons.dashboard_customize_outlined,

                  action: ElevatedButton.icon(
                    onPressed: state.isSaving
                        ? null
                        : () => _editCustomSection(context, ref),

                    icon: const Icon(Icons.add),

                    label: Text(l10n.customSectionsAdd),
                  ),
                ),

                // SECTION: Custom Sections List
                Expanded(
                  child: CustomSectionsList(
                    state: state,

                    onToggle: notifier.toggleCustomSection,

                    onReorder: notifier.reorderCustomSections,

                    onEdit: (customSection) {
                      _editCustomSection(context, ref, customSection);
                    },

                    onDelete: (customSection) {
                      _deleteCustomSection(context, ref, customSection);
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

          unsavedChangesLabel: l10n.customSectionsUnsavedChanges,

          onSave: () => _saveCustomSections(context, ref),

          onDiscard: () => _discardChanges(context, ref),
        ),
      ],
    );
  }

  // SECTION: Add or edit a section
  Future<void> _editCustomSection(
    BuildContext context,
    WidgetRef ref, [
    CustomSection? section,
  ]) async {
    final result = await showDialog<({String title, String text})>(
      context: context,
      builder: (_) => CustomSectionDialog(customSection: section),
    );
    if (!context.mounted || result == null) return;
    final notifier = ref.read(customSectionsProvider.notifier);
    if (section == null) {
      notifier.addCustomSection(title: result.title, text: result.text);
    } else {
      notifier.updateCustomSection(
        id: section.id,
        title: result.title,
        text: result.text,
      );
    }
  }
  // SECTION: Delete Custom Section

  Future<void> _deleteCustomSection(
    BuildContext context,
    WidgetRef ref,
    CustomSection customSection,
  ) async {
    final l10n = AppLocalizations.of(context)!;

    final confirmed = await showDialog<bool>(
      context: context,

      builder: (context) {
        return AppDeleteDialog(
          title: l10n.customSectionsDeleteTitle,

          message: l10n.customSectionsDeleteMessage(customSection.title),
        );
      },
    );

    if (!context.mounted || confirmed != true) {
      return;
    }

    ref
        .read(customSectionsProvider.notifier)
        .deleteCustomSection(customSection.id);
  }

  // SECTION: Save Custom Sections

  Future<void> _saveCustomSections(BuildContext context, WidgetRef ref) async {
    try {
      await ref.read(customSectionsProvider.notifier).save();

      if (!context.mounted) return;

      final l10n = AppLocalizations.of(context)!;

      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(l10n.customSectionsSaved)));
    } catch (error) {
      debugPrint('CustomSections save failed: $error');

      if (!context.mounted) return;

      final l10n = AppLocalizations.of(context)!;

      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(l10n.customSectionsSaveError)));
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

    ref.read(customSectionsProvider.notifier).discardChanges();
  }

  // SECTION: Custom Sections Load Error

  Widget _buildErrorState(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;

    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,

        children: [
          Text(l10n.customSectionsLoadError, textAlign: TextAlign.center),

          const SizedBox(height: AppDimensions.spacingMd),

          OutlinedButton.icon(
            onPressed: () {
              ref.invalidate(customSectionsProvider);
            },

            icon: const Icon(Icons.refresh),

            label: Text(l10n.retry),
          ),
        ],
      ),
    );
  }
}
