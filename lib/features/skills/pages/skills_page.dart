import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_dimensions.dart';
import '../../../l10n/app_localizations.dart';

import '../../../shared/widgets/app_list_header.dart';
import '../../../shared/widgets/app_save_toolbar.dart';

import '../models/skills_state.dart';
import '../providers/skills_provider.dart';
import '../widgets/skills_list.dart';
import '../../../shared/widgets/app_delete_dialog.dart';

import '../models/skill.dart';
import '../models/skill_category.dart';
import '../widgets/skill_category_dialog.dart';
import '../widgets/skill_dialog.dart';

// ==================================================
// SECTION: Skills Page
// ==================================================

class SkillsPage extends ConsumerWidget {
  const SkillsPage({super.key});

  // ==================================================
  // SECTION: Skills State
  // ==================================================

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final skills = ref.watch(skillsProvider);

    return skills.when(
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
  // SECTION: Skills Page Content
  // ==================================================

  Widget _buildPageContent(
    BuildContext context,
    WidgetRef ref,
    SkillsState state,
  ) {
    final l10n = AppLocalizations.of(context)!;

    final notifier = ref.read(skillsProvider.notifier);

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
                // SECTION: Skills Header

                AppListHeader(
                  title: l10n.skillsPageTitle,

                  icon: Icons.psychology_outlined,

                  action: ElevatedButton.icon(
                    onPressed: state.isSaving
                        ? null
                        : () => _addSkill(context, ref),

                    icon: const Icon(Icons.add),

                    label: Text(l10n.skillsAdd),
                  ),
                ),

                // SECTION: Skills Statistics
                // SECTION: Skills List
                Expanded(
                  child: SkillsList(
                    state: state,

                    onToggle: notifier.toggleSkill,

                    onReorder: notifier.reorderSkills,

                    onAddCategory: () => _addCategory(context, ref),

                    onRenameCategory: (category) {
                      _renameCategory(context, ref, category);
                    },

                    onDeleteCategory: (category) {
                      _deleteCategory(context, ref, category);
                    },

                    onMoveCategory: (category, delta) {
                      _moveCategory(ref, category, delta);
                    },

                    onEdit: (skill) {
                      _editSkill(context, ref, skill);
                    },

                    onDelete: (skill) {
                      _deleteSkill(context, ref, skill);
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

          unsavedChangesLabel: l10n.skillsUnsavedChanges,

          onSave: () => _saveSkills(context, ref),

          onDiscard: () => _discardChanges(context, ref),
        ),
      ],
    );
  }

  // ==================================================
  // SECTION: Add Skill
  // ==================================================

  Future<void> _addSkill(BuildContext context, WidgetRef ref) async {
    final categories = _draftCategories(ref);

    final result = await showDialog<SkillDialogResult>(
      context: context,

      builder: (context) {
        return SkillDialog(categories: categories);
      },
    );

    if (!context.mounted || result == null) return;

    final notifier = ref.read(skillsProvider.notifier);
    final newCategoryName = result.newCategoryName;

    if (newCategoryName != null) {
      final category = notifier.addCategory(newCategoryName);

      notifier.addSkill(result.name, categoryId: category.id);

      return;
    }

    notifier.addSkill(result.name, categoryId: result.categoryId);
  }

  // ==================================================
  // SECTION: Edit Skill
  // ==================================================

  Future<void> _editSkill(
    BuildContext context,
    WidgetRef ref,
    Skill skill,
  ) async {
    final categories = _draftCategories(ref);

    final result = await showDialog<SkillDialogResult>(
      context: context,

      builder: (context) {
        return SkillDialog(skill: skill, categories: categories);
      },
    );

    if (!context.mounted || result == null) return;

    final notifier = ref.read(skillsProvider.notifier);
    final newCategoryName = result.newCategoryName;

    notifier.updateSkill(id: skill.id, name: result.name);

    if (newCategoryName != null) {
      final category = notifier.addCategory(newCategoryName);

      notifier.assignCategory(skillId: skill.id, categoryId: category.id);

      return;
    }

    if (result.categoryId != skill.categoryId) {
      notifier.assignCategory(skillId: skill.id, categoryId: result.categoryId);
    }
  }

  // ==================================================
  // SECTION: Draft Categories
  // ==================================================

  List<SkillCategory> _draftCategories(WidgetRef ref) {
    return ref.read(skillsProvider).asData?.value.draftCategories ?? const [];
  }

  // ==================================================
  // SECTION: Add Category
  // ==================================================

  Future<void> _addCategory(BuildContext context, WidgetRef ref) async {
    final categories = _draftCategories(ref);

    final name = await showDialog<String>(
      context: context,

      builder: (context) {
        return SkillCategoryDialog(categories: categories);
      },
    );

    if (!context.mounted || name == null) return;

    ref.read(skillsProvider.notifier).addCategory(name);
  }

  // ==================================================
  // SECTION: Rename Category
  // ==================================================

  Future<void> _renameCategory(
    BuildContext context,
    WidgetRef ref,
    SkillCategory category,
  ) async {
    final categories = _draftCategories(ref);

    final name = await showDialog<String>(
      context: context,

      builder: (context) {
        return SkillCategoryDialog(category: category, categories: categories);
      },
    );

    if (!context.mounted || name == null || name == category.name) return;

    ref
        .read(skillsProvider.notifier)
        .updateCategory(id: category.id, name: name);
  }

  // ==================================================
  // SECTION: Delete Category
  // ==================================================

  Future<void> _deleteCategory(
    BuildContext context,
    WidgetRef ref,
    SkillCategory category,
  ) async {
    final l10n = AppLocalizations.of(context)!;

    final confirmed = await showDialog<bool>(
      context: context,

      builder: (context) {
        return AppDeleteDialog(
          title: l10n.skillCategoryDeleteTitle,

          message: l10n.skillCategoryDeleteMessage(category.name),
        );
      },
    );

    if (!context.mounted || confirmed != true) return;

    ref.read(skillsProvider.notifier).deleteCategory(category.id);
  }

  // ==================================================
  // SECTION: Move Category
  // ==================================================

  void _moveCategory(WidgetRef ref, SkillCategory category, int delta) {
    final state = ref.read(skillsProvider).asData?.value;

    if (state == null) return;

    final oldIndex = state.draftCategories.indexWhere(
      (entry) => entry.id == category.id,
    );

    if (oldIndex == -1) return;

    // ReorderableListView target index: moving up inserts before the previous
    // category, moving down inserts after the next one.

    final newIndex = delta < 0 ? oldIndex - 1 : oldIndex + 2;

    if (newIndex < 0 || newIndex > state.draftCategories.length) return;

    ref.read(skillsProvider.notifier).reorderCategories(oldIndex, newIndex);
  }

  // ==================================================
  // SECTION: Delete Skill
  // ==================================================

  Future<void> _deleteSkill(
    BuildContext context,
    WidgetRef ref,
    Skill skill,
  ) async {
    final l10n = AppLocalizations.of(context)!;

    final confirmed = await showDialog<bool>(
      context: context,

      builder: (context) {
        return AppDeleteDialog(
          title: l10n.skillsDeleteTitle,

          message: l10n.skillsDeleteMessage(skill.name),
        );
      },
    );

    if (!context.mounted || confirmed != true) {
      return;
    }

    ref.read(skillsProvider.notifier).deleteSkill(skill.id);
  }

  // ==================================================
  // SECTION: Save Skills
  // ==================================================

  Future<void> _saveSkills(BuildContext context, WidgetRef ref) async {
    try {
      await ref.read(skillsProvider.notifier).save();

      if (!context.mounted) return;

      final l10n = AppLocalizations.of(context)!;

      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(l10n.skillsSaved)));
    } catch (error) {
      debugPrint('Skills save failed: $error');

      if (!context.mounted) return;

      final l10n = AppLocalizations.of(context)!;

      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(l10n.skillsSaveError)));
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

    if (!context.mounted || confirmed != true) {
      return;
    }

    ref.read(skillsProvider.notifier).discardChanges();
  }

  // ==================================================
  // SECTION: Skills Load Error
  // ==================================================

  Widget _buildErrorState(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;

    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,

        children: [
          Text(l10n.skillsLoadError, textAlign: TextAlign.center),

          const SizedBox(height: AppDimensions.spacingMd),

          OutlinedButton.icon(
            onPressed: () {
              ref.invalidate(skillsProvider);
            },

            icon: const Icon(Icons.refresh),

            label: Text(l10n.retry),
          ),
        ],
      ),
    );
  }
}
