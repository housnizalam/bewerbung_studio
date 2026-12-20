import 'package:flutter/material.dart';

import '../../../core/theme/app_dimensions.dart';
import '../../../l10n/app_localizations.dart';

import '../../../shared/models/year_month.dart';
import '../../../shared/widgets/app_text_field.dart';
import '../../../shared/widgets/app_year_month_picker.dart';

import '../models/work_experience.dart';

// ==================================================
// SECTION: Work Experience Dialog Result
// ==================================================

typedef WorkExperienceDialogResult = ({
  String jobTitle,
  String company,
  String location,
  YearMonth startDate,
  YearMonth? endDate,
  String description,
});

// ==================================================
// SECTION: Work Experience Dialog
// ==================================================

class WorkExperienceDialog extends StatefulWidget {
  final WorkExperience? experience;

  const WorkExperienceDialog({super.key, this.experience});

  @override
  State<WorkExperienceDialog> createState() => _WorkExperienceDialogState();
}

class _WorkExperienceDialogState extends State<WorkExperienceDialog> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _jobTitleController;
  late final TextEditingController _companyController;
  late final TextEditingController _locationController;
  late final TextEditingController _descriptionController;

  YearMonth? _startDate;
  YearMonth? _endDate;

  late bool _isCurrent;

  bool get _isEditing => widget.experience != null;

  // ==================================================
  // SECTION: Lifecycle
  // ==================================================

  @override
  void initState() {
    super.initState();

    final experience = widget.experience;

    _jobTitleController = TextEditingController(
      text: experience?.jobTitle ?? '',
    );

    _companyController = TextEditingController(text: experience?.company ?? '');

    _locationController = TextEditingController(
      text: experience?.location ?? '',
    );

    _descriptionController = TextEditingController(
      text: experience?.description ?? '',
    );

    _startDate = experience?.startDate;
    _endDate = experience?.endDate;

    _isCurrent = experience?.isCurrent ?? false;
  }

  @override
  void dispose() {
    _jobTitleController.dispose();
    _companyController.dispose();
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
  // SECTION: Required Field Validation
  // ==================================================

  String? _validateRequired(String? value, String errorMessage) {
    if (value == null || value.trim().isEmpty) {
      return errorMessage;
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

    if (_hasInvalidDateRange) return;

    final startDate = _startDate;

    if (startDate == null) return;

    if (!_isCurrent && _endDate == null) return;

    final WorkExperienceDialogResult result = (
      jobTitle: _jobTitleController.text.trim(),

      company: _companyController.text.trim(),

      location: _locationController.text.trim(),

      startDate: startDate,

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
        _isEditing ? l10n.workExperienceEditTitle : l10n.workExperienceAddTitle,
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
              // SECTION: Job Title

              AppTextField(
                label: l10n.workExperienceJobTitle,

                controller: _jobTitleController,

                validator: (value) => _validateRequired(
                  value,
                  l10n.workExperienceJobTitleRequired,
                ),
              ),

              const SizedBox(height: AppDimensions.spacingMd),

              // SECTION: Company
              AppTextField(
                label: l10n.workExperienceCompany,

                controller: _companyController,

                validator: (value) => _validateRequired(
                  value,
                  l10n.workExperienceCompanyRequired,
                ),
              ),

              const SizedBox(height: AppDimensions.spacingMd),

              // SECTION: Location
              AppTextField(
                label: l10n.workExperienceLocation,

                controller: _locationController,
              ),

              const SizedBox(height: AppDimensions.spacingLg),

              // SECTION: Start Date
              AppYearMonthPicker(
                label: l10n.workExperienceStartDate,

                initialValue: widget.experience?.startDate,

                onChanged: (value) {
                  setState(() {
                    _startDate = value;
                  });
                },
              ),

              const SizedBox(height: AppDimensions.spacingSm),

              // SECTION: Current Employment
              CheckboxListTile(
                value: _isCurrent,

                contentPadding: EdgeInsets.zero,

                controlAffinity: ListTileControlAffinity.leading,

                title: Text(l10n.workExperienceCurrent),

                onChanged: (value) {
                  setState(() {
                    _isCurrent = value ?? false;
                  });
                },
              ),

              // SECTION: End Date
              AppYearMonthPicker(
                label: l10n.workExperienceEndDate,

                initialValue: widget.experience?.endDate,

                enabled: !_isCurrent,

                onChanged: (value) {
                  setState(() {
                    _endDate = value;
                  });
                },
              ),

              // SECTION: Date Range Error
              if (_hasInvalidDateRange) ...[
                const SizedBox(height: AppDimensions.spacingSm),

                Text(
                  l10n.workExperienceInvalidDateRange,

                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.error,
                  ),
                ),
              ],

              const SizedBox(height: AppDimensions.spacingLg),

              // SECTION: Job Description
              AppTextField(
                label: l10n.workExperienceDescription,

                controller: _descriptionController,

                maxLines: 4,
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
