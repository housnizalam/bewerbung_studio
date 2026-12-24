import 'package:flutter/material.dart';

import '../../../core/theme/app_dimensions.dart';
import '../../../l10n/app_localizations.dart';
import '../../../shared/widgets/app_text_field.dart';

import '../models/custom_section.dart';

// SECTION: Custom Section Dialog

class CustomSectionDialog extends StatefulWidget {
  final CustomSection? customSection;

  const CustomSectionDialog({super.key, this.customSection});

  @override
  State<CustomSectionDialog> createState() => _CustomSectionDialogState();
}

class _CustomSectionDialogState extends State<CustomSectionDialog> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _titleController;
  late final TextEditingController _textController;

  bool get _isEditing => widget.customSection != null;

  // SECTION: Lifecycle

  @override
  void initState() {
    super.initState();

    _textController = TextEditingController(text: widget.customSection?.text);
    _titleController = TextEditingController(
      text: widget.customSection?.title ?? '',
    );
  }

  @override
  void dispose() {
    _textController.dispose();
    _titleController.dispose();

    super.dispose();
  }

  // SECTION: Submit Dialog

  void _submit() {
    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }

    final title = _titleController.text.trim();

    Navigator.of(context).pop((title: title, text: _textController.text));
  }

  // SECTION: Dialog Layout

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return AlertDialog(
      scrollable: true,
      title: Text(
        _isEditing ? l10n.customSectionsEditTitle : l10n.customSectionsAddTitle,
      ),

      content: SizedBox(
        width: AppDimensions.formTwoColumnBreakpoint,

        child: Form(
          key: _formKey,

          autovalidateMode: AutovalidateMode.onUserInteraction,

          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              AppTextField(
                label: l10n.customSectionTitle,
                controller: _titleController,

                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return l10n.customSectionTitleRequired;
                  }

                  return null;
                },
              ),
              const SizedBox(height: AppDimensions.spacingMd),
              AppTextField(
                label: l10n.customSectionText,
                controller: _textController,
                maxLines: 8,
                keyboardType: TextInputType.multiline,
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
