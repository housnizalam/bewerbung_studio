import 'package:flutter/material.dart';

import '../../../core/theme/app_dimensions.dart';
import '../../../l10n/app_localizations.dart';
import '../../../shared/widgets/app_text_field.dart';

import '../models/skill.dart';
import '../models/skill_category.dart';

// ==================================================
// SECTION: Skill Dialog Result
// ==================================================

/// [categoryId] is null for skills without a category. [newCategoryName] is
/// set when the user created a category inside the dialog.
typedef SkillDialogResult = ({
  String name,
  String? categoryId,
  String? newCategoryName,
});

// ==================================================
// SECTION: Skill Dialog
// ==================================================

class SkillDialog extends StatefulWidget {
  final Skill? skill;
  final List<SkillCategory> categories;

  const SkillDialog({super.key, this.skill, this.categories = const []});

  @override
  State<SkillDialog> createState() => _SkillDialogState();
}

class _SkillDialogState extends State<SkillDialog> {
  // SECTION: Category Dropdown Keys

  static const String _noCategoryKey = '';
  static const String _newCategoryKey = '__new_skill_category__';

  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _nameController;
  final _categoryController = TextEditingController();

  String _selectedCategoryKey = _noCategoryKey;

  bool get _isEditing => widget.skill != null;

  bool get _createsCategory => _selectedCategoryKey == _newCategoryKey;

  // ==================================================
  // SECTION: Lifecycle
  // ==================================================

  @override
  void initState() {
    super.initState();

    _nameController = TextEditingController(text: widget.skill?.name ?? '');

    final categoryId = widget.skill?.categoryId;
    final isKnown = widget.categories.any(
      (category) => category.id == categoryId,
    );

    if (categoryId != null && isKnown && categoryId != _newCategoryKey) {
      _selectedCategoryKey = categoryId;
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _categoryController.dispose();

    super.dispose();
  }

  // ==================================================
  // SECTION: Submit Dialog
  // ==================================================

  void _submit() {
    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }

    final SkillDialogResult result = (
      name: _nameController.text.trim(),
      categoryId: _createsCategory ? null : _selectedCategoryKey,
      newCategoryName: _createsCategory
          ? _categoryController.text.trim()
          : null,
    );

    Navigator.of(context).pop(result);
  }

  // ==================================================
  // SECTION: Category Validation
  // ==================================================

  String? _validateCategoryName(String? value) {
    final l10n = AppLocalizations.of(context)!;
    final normalizedName = value?.trim() ?? '';

    if (normalizedName.isEmpty) {
      return l10n.skillCategoryNameRequired;
    }

    final exists = widget.categories.any(
      (category) => category.name.toLowerCase() == normalizedName.toLowerCase(),
    );

    if (exists) {
      return l10n.skillCategoryExists;
    }

    return null;
  }

  // ==================================================
  // SECTION: Dialog Layout
  // ==================================================

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return AlertDialog(
      scrollable: true,

      title: Text(_isEditing ? l10n.skillsEditTitle : l10n.skillsAddTitle),

      content: SizedBox(
        width: AppDimensions.formTwoColumnBreakpoint,

        child: Form(
          key: _formKey,

          autovalidateMode: AutovalidateMode.onUserInteraction,

          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,

            children: [
              // SECTION: Skill Name

              AppTextField(
                label: l10n.skillName,
                controller: _nameController,

                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return l10n.skillNameRequired;
                  }

                  return null;
                },
              ),

              const SizedBox(height: AppDimensions.spacingMd),

              // SECTION: Skill Category
              DropdownButtonFormField<String>(
                initialValue: _selectedCategoryKey,

                isExpanded: true,

                decoration: InputDecoration(labelText: l10n.skillCategory),

                items: [
                  DropdownMenuItem<String>(
                    value: _noCategoryKey,
                    child: Text(l10n.skillCategoryNone),
                  ),

                  ...widget.categories.map((category) {
                    return DropdownMenuItem<String>(
                      value: category.id,
                      child: Text(category.name),
                    );
                  }),

                  DropdownMenuItem<String>(
                    value: _newCategoryKey,
                    child: Text(l10n.skillCategoryNew),
                  ),
                ],

                onChanged: (value) {
                  setState(() {
                    _selectedCategoryKey = value ?? _noCategoryKey;
                  });
                },
              ),

              // SECTION: New Category Name
              if (_createsCategory) ...[
                const SizedBox(height: AppDimensions.spacingMd),

                AppTextField(
                  label: l10n.skillCategoryName,
                  controller: _categoryController,
                  validator: _validateCategoryName,
                ),
              ],
            ],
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
