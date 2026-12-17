import 'package:flutter/material.dart';

import '../../../core/theme/app_dimensions.dart';
import '../../../l10n/app_localizations.dart';
import '../../../shared/widgets/app_text_field.dart';

import '../models/skill.dart';

// ==================================================
// SECTION: Skill Dialog
// ==================================================

class SkillDialog extends StatefulWidget {
  final Skill? skill;

  const SkillDialog({super.key, this.skill});

  @override
  State<SkillDialog> createState() => _SkillDialogState();
}

class _SkillDialogState extends State<SkillDialog> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _nameController;

  bool get _isEditing => widget.skill != null;

  // ==================================================
  // SECTION: Lifecycle
  // ==================================================

  @override
  void initState() {
    super.initState();

    _nameController = TextEditingController(text: widget.skill?.name ?? '');
  }

  @override
  void dispose() {
    _nameController.dispose();

    super.dispose();
  }

  // ==================================================
  // SECTION: Submit Dialog
  // ==================================================

  void _submit() {
    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }

    final name = _nameController.text.trim();

    Navigator.of(context).pop(name);
  }

  // ==================================================
  // SECTION: Dialog Layout
  // ==================================================

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return AlertDialog(
      title: Text(_isEditing ? l10n.skillsEditTitle : l10n.skillsAddTitle),

      content: SizedBox(
        width: AppDimensions.formTwoColumnBreakpoint,

        child: Form(
          key: _formKey,

          autovalidateMode: AutovalidateMode.onUserInteraction,

          child: AppTextField(
            label: l10n.skillName,
            controller: _nameController,

            validator: (value) {
              if (value == null || value.trim().isEmpty) {
                return l10n.skillNameRequired;
              }

              return null;
            },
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
