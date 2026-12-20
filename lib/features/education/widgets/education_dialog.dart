import 'package:flutter/material.dart';

import '../../../core/theme/app_dimensions.dart';
import '../../../l10n/app_localizations.dart';
import '../../../shared/models/year_month.dart';
import '../../../shared/widgets/app_text_field.dart';
import '../../../shared/widgets/app_year_month_picker.dart';

import '../models/education_entry.dart';

// ==================================================
// SECTION: Education Dialog Result
// ==================================================

typedef EducationDialogResult = ({
  String title,
  String institution,
  String location,
  YearMonth startDate,
  YearMonth? endDate,
  String description,
});

// ==================================================
// SECTION: Education Dialog
// ==================================================

class EducationDialog extends StatefulWidget {
  final EducationEntry? entry;

  const EducationDialog({super.key, this.entry});

  @override
  State<EducationDialog> createState() => _EducationDialogState();
}

class _EducationDialogState extends State<EducationDialog> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _titleController;
  late final TextEditingController _institutionController;
  late final TextEditingController _locationController;
  late final TextEditingController _descriptionController;

  YearMonth? _startDate;
  YearMonth? _endDate;

  late bool _isCurrent;

  bool get _isEditing => widget.entry != null;

  // ==================================================
  // SECTION: Lifecycle
  // ==================================================

  @override
  void initState() {
    super.initState();

    final entry = widget.entry;

    _titleController = TextEditingController(text: entry?.title ?? '');

    _institutionController = TextEditingController(
      text: entry?.institution ?? '',
    );

    _locationController = TextEditingController(text: entry?.location ?? '');

    _descriptionController = TextEditingController(
      text: entry?.description ?? '',
    );

    _startDate = entry?.startDate;
    _endDate = entry?.endDate;

    _isCurrent = entry?.isCurrent ?? false;
  }

  @override
  void dispose() {
    _titleController.dispose();
    _institutionController.dispose();
    _locationController.dispose();
    _descriptionController.dispose();

    super.dispose();
  }

  // ==================================================
  // SECTION: Date Range Validation
  // ==================================================

  bool get _hasInvalidDateRange {
    final start = _startDate;
    final end = _endDate;

    if (_isCurrent || start == null || end == null) {
      return false;
    }

    return end.compareTo(start) < 0;
  }

  // ==================================================
  // SECTION: Submit Dialog
  // ==================================================

  void _submit() {
    final isValid = _formKey.currentState?.validate() ?? false;

    if (!isValid ||
        _hasInvalidDateRange ||
        _startDate == null ||
        (!_isCurrent && _endDate == null)) {
      return;
    }

    final EducationDialogResult result = (
      title: _titleController.text.trim(),
      institution: _institutionController.text.trim(),
      location: _locationController.text.trim(),
      startDate: _startDate!,
      endDate: _isCurrent ? null : _endDate,
      description: _descriptionController.text.trim(),
    );

    Navigator.of(context).pop(result);
  }

  // ==================================================
  // SECTION: Dialog Layout
  // ==================================================

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);

    return AlertDialog(
      scrollable: true,

      title: Text(
        _isEditing ? l10n.educationEditTitle : l10n.educationAddTitle,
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
              // SECTION: Education Information

              AppTextField(
                label: l10n.educationEntryTitle,
                controller: _titleController,

                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return l10n.educationTitleRequired;
                  }

                  return null;
                },
              ),

              const SizedBox(height: AppDimensions.spacingMd),

              AppTextField(
                label: l10n.educationInstitution,
                controller: _institutionController,

                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return l10n.educationInstitutionRequired;
                  }

                  return null;
                },
              ),

              const SizedBox(height: AppDimensions.spacingMd),

              AppTextField(
                label: l10n.educationLocation,
                controller: _locationController,
              ),

              const SizedBox(height: AppDimensions.spacingLg),

              // SECTION: Start Date
              AppYearMonthPicker(
                label: l10n.educationStartDate,
                initialValue: widget.entry?.startDate,

                onChanged: (value) {
                  setState(() {
                    _startDate = value;
                  });
                },
              ),

              const SizedBox(height: AppDimensions.spacingSm),

              // SECTION: Ongoing Education
              CheckboxListTile(
                contentPadding: EdgeInsets.zero,

                title: Text(l10n.educationOngoing),

                value: _isCurrent,

                onChanged: (value) {
                  setState(() {
                    _isCurrent = value ?? false;
                  });
                },
              ),

              // SECTION: End Date
              AppYearMonthPicker(
                label: l10n.educationEndDate,
                initialValue: widget.entry?.endDate,
                enabled: !_isCurrent,

                onChanged: (value) {
                  setState(() {
                    _endDate = value;
                  });
                },
              ),

              if (_hasInvalidDateRange) ...[
                const SizedBox(height: AppDimensions.spacingSm),

                Text(
                  l10n.educationInvalidDateRange,

                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.error,
                  ),
                ),
              ],

              const SizedBox(height: AppDimensions.spacingLg),

              // SECTION: Description
              AppTextField(
                label: l10n.educationDescription,
                controller: _descriptionController,
                maxLines: 4,
              ),
            ],
          ),
        ),
      ),

      // ==================================================
      // SECTION: Dialog Actions
      // ==================================================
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
