import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_dimensions.dart';
import '../../../../l10n/app_localizations.dart';

import '../../models/personal_data.dart';
import '../../providers/personal_data_provider.dart';

import 'personal_form_controllers.dart';
import 'personal_information_section.dart';
import 'contact_details_section.dart';
import 'online_profiles_section.dart';
import 'profile_summary_section.dart';

// ==================================================
// SECTION: Personal Data Form
// ==================================================

class PersonalDataForm extends ConsumerStatefulWidget {
  final PersonalData initialData;

  const PersonalDataForm({super.key, required this.initialData});

  @override
  ConsumerState<PersonalDataForm> createState() => _PersonalDataFormState();
}

class _PersonalDataFormState extends ConsumerState<PersonalDataForm> {
  final _formKey = GlobalKey<FormState>();

  final _controllers = PersonalFormControllers();

  DateTime? _birthDate;
  bool _isSaving = false;
  Locale? _previousLocale;

  // ==================================================
  // SECTION: Lifecycle
  // ==================================================

  @override
  void initState() {
    super.initState();

    _controllers.loadFrom(widget.initialData);

    _birthDate = widget.initialData.birthDate;
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    _updateBirthDateText();

    // SECTION: Refresh Validation Language

    final currentLocale = Localizations.localeOf(context);

    final languageChanged =
        _previousLocale != null && _previousLocale != currentLocale;

    _previousLocale = currentLocale;

    if (languageChanged) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;

        _formKey.currentState?.validate();
      });
    }
  }

  @override
  void dispose() {
    _controllers.dispose();

    super.dispose();
  }

  // ==================================================
  // SECTION: Birth Date Selection
  // ==================================================

  Future<void> _selectBirthDate() async {
    final now = DateTime.now();

    final selectedDate = await showDatePicker(
      context: context,

      initialDate: _birthDate ?? DateTime(now.year - 30, now.month, now.day),

      firstDate: DateTime(1900),
      lastDate: DateUtils.dateOnly(now),
    );

    if (!mounted || selectedDate == null) return;

    _birthDate = selectedDate;

    _updateBirthDateText();
  }

  void _clearBirthDate() {
    _birthDate = null;

    _controllers.birthDate.clear();
  }

  void _updateBirthDateText() {
    final date = _birthDate;

    _controllers.birthDate.text = date == null
        ? ''
        : MaterialLocalizations.of(context).formatCompactDate(date);
  }

  // ==================================================
  // SECTION: Save Personal Data
  // ==================================================

  Future<void> _savePersonalData() async {
    if (_isSaving) return;

    if (!(_formKey.currentState?.validate() ?? false)) {
      final l10n = AppLocalizations.of(context)!;

      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(l10n.validationError)));

      return;
    }

    FocusScope.of(context).unfocus();

    final data = _controllers.toPersonalData(
      birthDate: _birthDate,
      photoPath: widget.initialData.photoPath,
    );

    setState(() {
      _isSaving = true;
    });

    try {
      await ref.read(personalDataProvider.notifier).save(data);

      if (!mounted) return;

      final l10n = AppLocalizations.of(context)!;

      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(l10n.personalDataSaved)));
    } catch (error) {
      debugPrint('Personal data save failed: $error');

      if (!mounted) return;

      final l10n = AppLocalizations.of(context)!;

      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(l10n.personalDataSaveError)));
    } finally {
      if (mounted) {
        setState(() {
          _isSaving = false;
        });
      }
    }
  }

  // ==================================================
  // SECTION: Form Layout
  // ==================================================

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          child: SingleChildScrollView(
            child: AbsorbPointer(
              absorbing: _isSaving,

              child: Form(
                key: _formKey,
                autovalidateMode: AutovalidateMode.onUserInteraction,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,

                  children: [
                    PersonalInformationSection(
                      controllers: _controllers,
                      onSelectBirthDate: _selectBirthDate,
                      onClearBirthDate: _clearBirthDate,
                    ),

                    const SizedBox(height: AppDimensions.spacingMd),

                    ContactDetailsSection(controllers: _controllers),

                    const SizedBox(height: AppDimensions.spacingMd),

                    OnlineProfilesSection(controllers: _controllers),

                    const SizedBox(height: AppDimensions.spacingMd),

                    ProfileSummarySection(controller: _controllers.summary),
                  ],
                ),
              ),
            ),
          ),
        ),

        const SizedBox(height: AppDimensions.spacingMd),

        _buildFormToolbar(context),
      ],
    );
  }

  // ==================================================
  // SECTION: Form Toolbar
  // ==================================================

  Widget _buildFormToolbar(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Card(
      margin: EdgeInsets.zero,

      child: Padding(
        padding: const EdgeInsets.all(AppDimensions.spacingMd),

        child: Row(
          mainAxisAlignment: MainAxisAlignment.end,

          children: [
            ElevatedButton.icon(
              onPressed: _isSaving ? null : _savePersonalData,

              icon: _isSaving
                  ? const SizedBox(
                      width: AppDimensions.iconSize,
                      height: AppDimensions.iconSize,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.save_outlined),

              label: Text(_isSaving ? l10n.saving : l10n.save),
            ),
          ],
        ),
      ),
    );
  }
}
