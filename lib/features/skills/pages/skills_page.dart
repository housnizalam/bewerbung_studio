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

          onSave: null,
        ),
      ],
    );
  }

  // ==================================================
  // SECTION: Add Skill
  // ==================================================

  Future<void> _addSkill(BuildContext context, WidgetRef ref) async {
    final name = await showDialog<String>(
      context: context,

      builder: (context) {
        return const SkillDialog();
      },
    );

    if (!context.mounted || name == null) return;

    ref.read(skillsProvider.notifier).addSkill(name);
  }

  // ==================================================
  // SECTION: Edit Skill
  // ==================================================

  Future<void> _editSkill(
    BuildContext context,
    WidgetRef ref,
    Skill skill,
  ) async {
    final name = await showDialog<String>(
      context: context,

      builder: (context) {
        return SkillDialog(skill: skill);
      },
    );

    if (!context.mounted || name == null) return;

    ref.read(skillsProvider.notifier).updateSkill(id: skill.id, name: name);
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
