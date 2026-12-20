import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_dimensions.dart';
import '../../../l10n/app_localizations.dart';

import '../../../shared/widgets/app_list_header.dart';
import '../../../shared/widgets/app_save_toolbar.dart';
import '../../../shared/widgets/app_delete_dialog.dart';

import '../models/language.dart';
import '../models/languages_state.dart';
import '../providers/languages_provider.dart';
import '../widgets/language_dialog.dart';
import '../widgets/languages_list.dart';

// ==================================================
// SECTION: Languages Page
// ==================================================

class LanguagesPage extends ConsumerWidget {
  const LanguagesPage({super.key});

  // ==================================================
  // SECTION: Languages State
  // ==================================================

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final languages = ref.watch(languagesProvider);

    return languages.when(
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
  // SECTION: Languages Page Content
  // ==================================================

  Widget _buildPageContent(
    BuildContext context,
    WidgetRef ref,
    LanguagesState state,
  ) {
    final l10n = AppLocalizations.of(context)!;
    final notifier = ref.read(languagesProvider.notifier);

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
                // SECTION: Languages Header

                AppListHeader(
                  title: l10n.languagesPageTitle,

                  icon: Icons.translate,

                  action: ElevatedButton.icon(
                    onPressed: state.isSaving
                        ? null
                        : () => _addLanguage(context, ref),

                    icon: const Icon(Icons.add),

                    label: Text(l10n.add),
                  ),
                ),

                // SECTION: Languages List
                Expanded(
                  child: LanguagesList(
                    state: state,

                    onToggle: notifier.toggleLanguage,

                    onReorder: notifier.reorderLanguages,

                    onEdit: (language) {
                      _editLanguage(context, ref, language);
                    },

                    onDelete: (language) {
                      _deleteLanguage(context, ref, language);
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

          unsavedChangesLabel: l10n.languagesUnsavedChanges,

          onSave: () => _saveLanguages(context, ref),

          onDiscard: () => _discardChanges(context, ref),
        ),
      ],
    );
  }

  // ==================================================
  // SECTION: Add Language
  // ==================================================

  Future<void> _addLanguage(BuildContext context, WidgetRef ref) async {
    final result = await showDialog<LanguageDialogResult>(
      context: context,

      builder: (context) {
        return const LanguageDialog();
      },
    );

    if (!context.mounted || result == null) return;

    ref
        .read(languagesProvider.notifier)
        .addLanguage(name: result.name, level: result.level);
  }

  // ==================================================
  // SECTION: Edit Language
  // ==================================================

  Future<void> _editLanguage(
    BuildContext context,
    WidgetRef ref,
    Language language,
  ) async {
    final result = await showDialog<LanguageDialogResult>(
      context: context,

      builder: (context) {
        return LanguageDialog(language: language);
      },
    );

    if (!context.mounted || result == null) return;

    ref
        .read(languagesProvider.notifier)
        .updateLanguage(
          id: language.id,
          name: result.name,
          level: result.level,
        );
  }

  // ==================================================
  // SECTION: Delete Language
  // ==================================================

  Future<void> _deleteLanguage(
    BuildContext context,
    WidgetRef ref,
    Language language,
  ) async {
    final l10n = AppLocalizations.of(context)!;

    final confirmed = await showDialog<bool>(
      context: context,

      builder: (context) {
        return AppDeleteDialog(
          title: l10n.languagesDeleteTitle,

          message: l10n.languagesDeleteMessage(language.name),
        );
      },
    );

    if (!context.mounted || confirmed != true) return;

    ref.read(languagesProvider.notifier).deleteLanguage(language.id);
  }

  // ==================================================
  // SECTION: Save Languages
  // ==================================================

  Future<void> _saveLanguages(BuildContext context, WidgetRef ref) async {
    try {
      await ref.read(languagesProvider.notifier).save();

      if (!context.mounted) return;

      final l10n = AppLocalizations.of(context)!;

      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(l10n.languagesSaved)));
    } catch (error) {
      debugPrint('Languages save failed: $error');

      if (!context.mounted) return;

      final l10n = AppLocalizations.of(context)!;

      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(l10n.languagesSaveError)));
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

    ref.read(languagesProvider.notifier).discardChanges();
  }

  // ==================================================
  // SECTION: Languages Load Error
  // ==================================================

  Widget _buildErrorState(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;

    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,

        children: [
          Text(l10n.languagesLoadError, textAlign: TextAlign.center),

          const SizedBox(height: AppDimensions.spacingMd),

          OutlinedButton.icon(
            onPressed: () {
              ref.invalidate(languagesProvider);
            },

            icon: const Icon(Icons.refresh),

            label: Text(l10n.retry),
          ),
        ],
      ),
    );
  }
}
