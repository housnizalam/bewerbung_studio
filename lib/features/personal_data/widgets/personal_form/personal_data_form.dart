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
import '../../models/profile_photo_draft.dart';
import '../../services/profile_photo_picker.dart';
import '../../services/profile_photo_service.dart';

// ==================================================
// SECTION: Personal Data Form
// ==================================================

class PersonalDataForm extends ConsumerStatefulWidget {
  final PersonalData initialData;

  const PersonalDataForm({super.key, required this.initialData});

  @override
  ConsumerState<PersonalDataForm> createState() => PersonalDataFormState();
}

class PersonalDataFormState extends ConsumerState<PersonalDataForm> {
  final _formKey = GlobalKey<FormState>();

  final _controllers = PersonalFormControllers();

  DateTime? _birthDate;
  bool _isSaving = false;
  Locale? _previousLocale;
  late ProfilePhotoDraft _photoDraft;

  final _photoPicker = const ProfilePhotoPicker();

  bool _isSelectingPhoto = false;

  bool get isBusy => _isSaving || _isSelectingPhoto;

  bool get hasPendingChanges {
    if (_photoDraft.hasNewPhoto || _photoDraft.isRemoved) {
      return true;
    }
    final saved = ref.read(personalDataProvider).value ?? widget.initialData;
    final current = _controllers
        .toPersonalData(birthDate: _birthDate, photoPath: _photoDraft.savedPath)
        .toJson();
    return saved.toJson().entries.any(
      (entry) => current[entry.key] != entry.value,
    );
  }

  // ==================================================
  // SECTION: Lifecycle
  // ==================================================

  @override
  void initState() {
    super.initState();

    _controllers.loadFrom(widget.initialData);

    _birthDate = widget.initialData.birthDate;
    _photoDraft = ProfilePhotoDraft(savedPath: widget.initialData.photoPath);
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
  // SECTION: Profile Photo Actions
  // ==================================================

  Future<void> _selectPhoto() async {
    if (_isSelectingPhoto || _isSaving) return;

    setState(() {
      _isSelectingPhoto = true;
    });

    try {
      final selectedPhoto = await _photoPicker.pick();

      if (!mounted || selectedPhoto == null) return;

      setState(() {
        _photoDraft = _photoDraft.select(
          bytes: selectedPhoto.bytes,
          fileName: selectedPhoto.fileName,
        );
      });
    } catch (error) {
      if (!mounted) return;

      final l10n = AppLocalizations.of(context)!;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            error is PhotoTooLargeException
                ? l10n.photoTooLarge
                : l10n.photoSelectionError,
          ),
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isSelectingPhoto = false;
        });
      }
    }
  }

  void _removePhoto() {
    if (_isSaving || _isSelectingPhoto) return;

    setState(() {
      _photoDraft = _photoDraft.remove();
    });
  }

  // ==================================================
  // SECTION: Save Personal Data
  // ==================================================

  Future<void> _savePersonalData() async {
    if (_isSaving || _isSelectingPhoto) return;

    if (!(_formKey.currentState?.validate() ?? false)) {
      final l10n = AppLocalizations.of(context)!;

      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(l10n.validationError)));

      return;
    }

    FocusScope.of(context).unfocus();

    final draft = _photoDraft;

    final oldPhotoPath = draft.savedPath;

    String newPhotoPath = oldPhotoPath;
    String? createdPhotoPath;

    ProfilePhotoService? photoService;

    final notifier = ref.read(personalDataProvider.notifier);

    bool dataSaved = false;

    setState(() {
      _isSaving = true;
    });

    try {
      // SECTION: Prepare Photo Storage

      if (draft.hasNewPhoto || oldPhotoPath.isNotEmpty) {
        photoService = ref.read(profilePhotoServiceProvider);
      }

      // SECTION: Prepare New Photo

      if (draft.isRemoved) {
        newPhotoPath = '';
      } else if (draft.hasNewPhoto) {
        createdPhotoPath = await photoService!.savePhoto(
          bytes: draft.newBytes!,
          fileName: draft.newFileName!,
        );

        newPhotoPath = createdPhotoPath;
      }

      if (!mounted) return;

      // SECTION: Save Personal Data

      final data = _controllers.toPersonalData(
        birthDate: _birthDate,
        photoPath: newPhotoPath,
      );

      await notifier.save(data);

      dataSaved = true;

      if (mounted) {
        setState(() {
          _photoDraft = ProfilePhotoDraft(savedPath: newPhotoPath);
        });
      }

      // SECTION: Remove Previous Photo

      if (oldPhotoPath.isNotEmpty && oldPhotoPath != newPhotoPath) {
        try {
          await photoService!.deletePhoto(oldPhotoPath);
        } catch (error) {
          debugPrint('Old photo cleanup failed: $error');
        }
      }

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
      // SECTION: Rollback Unsaved Photo

      if (!dataSaved && createdPhotoPath != null) {
        try {
          await photoService?.deletePhoto(createdPhotoPath);
        } catch (error) {
          debugPrint('New photo cleanup failed: $error');
        }
      }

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
              absorbing: _isSaving || _isSelectingPhoto,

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

                      photoDraft: _photoDraft,

                      photoService: _photoDraft.savedPath.isNotEmpty
                          ? ref.read(profilePhotoServiceProvider)
                          : null,

                      onSelectPhoto: _selectPhoto,
                      onRemovePhoto: _removePhoto,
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
              onPressed: (_isSaving || _isSelectingPhoto)
                  ? null
                  : _savePersonalData,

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
