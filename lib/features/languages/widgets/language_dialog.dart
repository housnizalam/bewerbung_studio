import 'package:flutter/material.dart';

import '../../../core/theme/app_dimensions.dart';
import '../../../l10n/app_localizations.dart';
import '../../../shared/widgets/app_text_field.dart';

import '../localization/language_level_labels.dart';
import '../models/language.dart';
import '../models/language_level.dart';

// ==================================================
// SECTION: Language Dialog Result
// ==================================================

typedef LanguageDialogResult = ({String name, LanguageLevel level});

// ==================================================
// SECTION: Language Dialog
// ==================================================

class LanguageDialog extends StatefulWidget {
  final Language? language;

  const LanguageDialog({super.key, this.language});

  @override
  State<LanguageDialog> createState() => _LanguageDialogState();
}

class _LanguageDialogState extends State<LanguageDialog> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _nameController;

  LanguageLevel? _selectedLevel;

  bool get _isEditing => widget.language != null;

  // ==================================================
  // SECTION: Lifecycle
  // ==================================================

  @override
  void initState() {
    super.initState();

    _nameController = TextEditingController(text: widget.language?.name ?? '');

    _selectedLevel = widget.language?.level;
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

    final level = _selectedLevel;

    if (level == null) return;

    final LanguageDialogResult result = (
      name: _nameController.text.trim(),
      level: level,
    );

    Navigator.of(context).pop(result);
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
        _isEditing ? l10n.languagesEditTitle : l10n.languagesAddTitle,
      ),

      content: SizedBox(
        width: AppDimensions.formTwoColumnBreakpoint,

        child: Form(
          key: _formKey,

          autovalidateMode: AutovalidateMode.onUserInteraction,

          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,

            children: [
              // SECTION: Language Name

              AppTextField(
                label: l10n.language,
                controller: _nameController,

                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return l10n.languageNameRequired;
                  }

                  return null;
                },
              ),

              const SizedBox(height: AppDimensions.spacingMd),

              // SECTION: Language Level
              DropdownButtonFormField<LanguageLevel>(
                initialValue: _selectedLevel,

                isExpanded: true,

                decoration: InputDecoration(labelText: l10n.languageLevel),

                items: LanguageLevel.values.map((level) {
                  return DropdownMenuItem<LanguageLevel>(
                    value: level,
                    child: Text(level.label(l10n)),
                  );
                }).toList(),

                onChanged: (value) {
                  _selectedLevel = value;
                },

                validator: (value) {
                  if (value == null) {
                    return l10n.languageLevelRequired;
                  }

                  return null;
                },
              ),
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
