import 'package:flutter/material.dart';

import '../../../core/theme/app_dimensions.dart';
import '../../../l10n/app_localizations.dart';
import '../../../shared/widgets/app_text_field.dart';

import '../models/skill_category.dart';

// ==================================================
// SECTION: Skill Category Dialog
// ==================================================

/// Collects a category name for creating or renaming a skill category.

class SkillCategoryDialog extends StatefulWidget {
  final SkillCategory? category;
  final List<SkillCategory> categories;

  const SkillCategoryDialog({
    super.key,
    this.category,
    this.categories = const [],
  });

  @override
  State<SkillCategoryDialog> createState() => _SkillCategoryDialogState();
}

class _SkillCategoryDialogState extends State<SkillCategoryDialog> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _nameController;

  bool get _isEditing => widget.category != null;

  // ==================================================
  // SECTION: Lifecycle
  // ==================================================

  @override
  void initState() {
    super.initState();

    _nameController = TextEditingController(text: widget.category?.name ?? '');
  }

  @override
  void dispose() {
    _nameController.dispose();

    super.dispose();
  }

  // ==================================================
  // SECTION: Category Name Validation
  // ==================================================

  String? _validateName(String? value) {
    final l10n = AppLocalizations.of(context)!;
    final normalizedName = value?.trim() ?? '';

    if (normalizedName.isEmpty) {
      return l10n.skillCategoryNameRequired;
    }

    final ownId = widget.category?.id;
    final exists = widget.categories.any(
      (category) =>
          category.id != ownId &&
          category.name.toLowerCase() == normalizedName.toLowerCase(),
    );

    if (exists) {
      return l10n.skillCategoryExists;
    }

    return null;
  }

  // ==================================================
  // SECTION: Submit Dialog
  // ==================================================

  void _submit() {
    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }

    Navigator.of(context).pop(_nameController.text.trim());
  }

  // ==================================================
  // SECTION: Dialog Layout
  // ==================================================

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return AlertDialog(
      scrollable: true,

      title: Text(
        _isEditing ? l10n.skillCategoryEditTitle : l10n.skillCategoryAdd,
      ),

      content: SizedBox(
        width: AppDimensions.formTwoColumnBreakpoint,

        child: Form(
          key: _formKey,

          autovalidateMode: AutovalidateMode.onUserInteraction,

          child: AppTextField(
            label: l10n.skillCategoryName,
            controller: _nameController,
            validator: _validateName,
          ),
        ),
      ),

      // SECTION: Dialog Actions
      actions: [
        TextButton(
          onPressed: () {
            Navigator.of(context).pop();
          },

          child: Text(l10n.dialogCancel),
        ),

        ElevatedButton(onPressed: _submit, child: Text(l10n.dialogApply)),
      ],
    );
  }
}
