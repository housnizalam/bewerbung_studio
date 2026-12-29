// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get personalDataUnsavedChanges => 'Unsaved changes';

  @override
  String get companyName => 'Company name';

  @override
  String get appTitle => 'Bewerbung Studio';

  @override
  String get dashboard => 'Dashboard';

  @override
  String get myData => 'My Data';

  @override
  String get dashboardProfile => 'My Profile';

  @override
  String get dashboardEditProfile => 'Edit personal information';

  @override
  String get dashboardProfileEmpty =>
      'Add your name, professional title, and contact details.';

  @override
  String get dashboardProfileUnavailable => 'Could not load your profile.';

  @override
  String get dashboardDesign => 'Current Design';

  @override
  String get dashboardChangeDesign => 'Change design';

  @override
  String get dashboardTemplateSample =>
      'Sample cover for the selected template';

  @override
  String get dashboardQuickActions => 'Quick Actions';

  @override
  String get dashboardEditLetter => 'Edit cover letter';

  @override
  String get dashboardPreviewApplication => 'Preview application';

  @override
  String get dashboardLoading => 'Loading…';

  @override
  String get dashboardCountsUnavailable => 'Counts unavailable';

  @override
  String dashboardDataCount(int total, int active) {
    return '$total total · $active active';
  }

  @override
  String get application => 'Cover Letter';

  @override
  String get letterHint =>
      'Type or paste your letter here. Your signature and name are added automatically.';

  @override
  String get letterUnsaved => 'Unsaved changes';

  @override
  String get letterSaved => 'Cover letter saved.';

  @override
  String get letterLoadError => 'Unable to load the cover letter or signature.';

  @override
  String get letterSaveError => 'Unable to save. Please try again.';

  @override
  String get letterOverflow =>
      'Your cover letter spans multiple A4 pages. Preview and PDF export include the full text.';

  @override
  String get signatureSettings => 'Name and signature';

  @override
  String get signatureName => 'Signing name';

  @override
  String get signatureHint =>
      'Saved separately and used for every cover letter.';

  @override
  String get signatureImport => 'Import signature';

  @override
  String get signatureReplace => 'Replace image';

  @override
  String get signatureRemove => 'Remove image';

  @override
  String get signatureThreshold => 'Background removal threshold';

  @override
  String get signatureError =>
      'No readable signature. Choose a PNG or JPEG with visible strokes or raise the threshold.';

  @override
  String get signatureMissing =>
      'The signature could not be loaded. Replace or remove the image.';

  @override
  String get signatureSaved => 'Name and signature saved.';

  @override
  String get designTemplate => 'Document template';

  @override
  String get designColor => 'Document color';

  @override
  String get designReset => 'Reset palette';

  @override
  String get designPrimary => 'Primary';

  @override
  String get designSecondary => 'Secondary';

  @override
  String get designCoverText => 'Cover text';

  @override
  String get designHeadingText => 'Section headings';

  @override
  String get designBodyText => 'Body text';

  @override
  String get designAutomatic => 'Automatic contrast';

  @override
  String get designContrastWarning =>
      'Some selected text colors have low contrast against their background. You can still save and export.';

  @override
  String get designHex => 'Hex color';

  @override
  String get designHue => 'Hue';

  @override
  String get designPreview => 'Preview without certificates';

  @override
  String get designCover => 'Cover page';

  @override
  String get designNone => 'No cover page';

  @override
  String get designGenerated => 'Template cover page';

  @override
  String get designCustom => 'Custom cover page';

  @override
  String get designImport => 'Select file';

  @override
  String get designReplace => 'Replace';

  @override
  String get designRemove => 'Remove';

  @override
  String get designTypes => 'PNG, JPG, JPEG or single-page portrait A4 PDF.';

  @override
  String get designBadFile =>
      'Cannot read the cover page. Select a valid file.';

  @override
  String get designPageCount => 'The PDF must contain exactly one page.';

  @override
  String get designPageSize =>
      'Choose a portrait A4 PDF. Other formats cannot be safely resized without altering the content.';

  @override
  String get designSaved => 'Design saved.';

  @override
  String get designLoadError => 'Could not load the design.';

  @override
  String get designSaveError => 'Could not save the design.';

  @override
  String get designUnsaved => 'Unsaved changes';

  @override
  String get designPick => 'Choose color';

  @override
  String get designMissing => 'Select a cover file.';

  @override
  String get design => 'Design';

  @override
  String get exportPdf => 'Export PDF';

  @override
  String get settings => 'Settings';

  @override
  String get save => 'Save';

  @override
  String get cancel => 'Cancel';

  @override
  String get add => 'Add';

  @override
  String get edit => 'Edit';

  @override
  String get delete => 'Delete';

  @override
  String get language => 'Language';

  @override
  String get savePdf => 'Save PDF';

  @override
  String get pdfSaved => 'PDF saved successfully.';

  @override
  String get pdfSaveError => 'The PDF file could not be saved.';

  @override
  String get pdfLoadError => 'The PDF file could not be created.';

  @override
  String get pdfLoading => 'Generating PDF...';

  @override
  String get personalDetails => 'Personal';

  @override
  String get personalInformation => 'Personal Information';

  @override
  String get workExperience => 'Work Experience';

  @override
  String get education => 'Education';

  @override
  String get skills => 'Skills';

  @override
  String get languages => 'Languages';

  @override
  String get projects => 'Projects';

  @override
  String get certificates => 'Certificates';

  @override
  String get customSections => 'Custom Sections';

  @override
  String get contactDetails => 'Contact Details';

  @override
  String get onlineProfiles => 'Online Profiles';

  @override
  String get profileSummary => 'Profile Summary';

  @override
  String get comingSoon => 'This section is under development.';

  @override
  String get firstName => 'First Name';

  @override
  String get lastName => 'Last Name';

  @override
  String get jobTitle => 'Job Title';

  @override
  String get birthDate => 'Date of Birth';

  @override
  String get street => 'Street and House Number';

  @override
  String get postalCode => 'Postal Code';

  @override
  String get city => 'City';

  @override
  String get country => 'Country';

  @override
  String get phone => 'Phone';

  @override
  String get email => 'Email';

  @override
  String get website => 'Website';

  @override
  String get linkedIn => 'LinkedIn';

  @override
  String get github => 'GitHub';

  @override
  String get profilePhoto => 'Application Photo';

  @override
  String get selectPhoto => 'Select Photo';

  @override
  String get selectDate => 'Select Date';

  @override
  String get clearDate => 'Clear Date';

  @override
  String get personalDataSaved => 'Personal data saved successfully.';

  @override
  String get personalDataSaveError => 'Personal data could not be saved.';

  @override
  String get personalDataLoadError => 'Personal data could not be loaded.';

  @override
  String get saving => 'Saving...';

  @override
  String get retry => 'Try again';

  @override
  String get invalidEmail => 'Please enter a valid email address.';

  @override
  String get invalidPhone => 'Please enter a valid phone number.';

  @override
  String get invalidUrl => 'Please enter a valid link.';

  @override
  String get validationError => 'Please check your entries.';

  @override
  String get changePhoto => 'Change Photo';

  @override
  String get removePhoto => 'Remove Photo';

  @override
  String get photoLoadError => 'The photo could not be loaded.';

  @override
  String get photoSelectionError => 'The selected image could not be opened.';

  @override
  String get photoTooLarge => 'The image must not exceed 20 MB.';

  @override
  String get certificatesAdd => 'Add';

  @override
  String get certificatesEdit => 'Edit';

  @override
  String get certificatesDelete => 'Delete';

  @override
  String get certificatesActivate => 'Activate';

  @override
  String get certificatesDeactivate => 'Deactivate';

  @override
  String get certificatesTotal => 'Total';

  @override
  String get certificatesActive => 'Active';

  @override
  String get certificatesInactive => 'Inactive';

  @override
  String get certificatesEmpty => 'No certificates added yet.';

  @override
  String get certificatesLoadError => 'The certificates could not be loaded.';

  @override
  String get certificatesUnsavedChanges => 'Unsaved changes';

  @override
  String get certificatesPageTitle => 'Certificates';

  @override
  String get certificatesAddTitle => 'Add Certificate';

  @override
  String get certificatesEditTitle => 'Edit Certificate';

  @override
  String get certificatesDeleteTitle => 'Delete Certificate?';

  @override
  String certificatesDeleteMessage(Object name) {
    return 'Do you really want to delete \"$name\"?';
  }

  @override
  String get certificatesSaved => 'Certificates saved successfully.';

  @override
  String get certificatesSaveError => 'The certificates could not be saved.';

  @override
  String get certificateTitle => 'Title';

  @override
  String get certificateIssuer => 'Issuer';

  @override
  String get certificateDate => 'Issue date';

  @override
  String get certificateFile => 'Choose file (PDF, JPG, JPEG, PNG) *';

  @override
  String get certificatePreview => 'Preview';

  @override
  String get certificateError =>
      'File missing or unreadable. Choose a valid PDF, JPEG or PNG file.';

  @override
  String get customSectionsAdd => 'Add';

  @override
  String get customSectionsEdit => 'Edit';

  @override
  String get customSectionsDelete => 'Delete';

  @override
  String get customSectionsActivate => 'Activate';

  @override
  String get customSectionsDeactivate => 'Deactivate';

  @override
  String get customSectionsTotal => 'Total';

  @override
  String get customSectionsActive => 'Active';

  @override
  String get customSectionsInactive => 'Inactive';

  @override
  String get customSectionsEmpty => 'No custom sections added yet.';

  @override
  String get customSectionsLoadError =>
      'The custom sections could not be loaded.';

  @override
  String get customSectionsUnsavedChanges => 'Unsaved changes';

  @override
  String get customSectionsAddTitle => 'Add Section';

  @override
  String get customSectionsEditTitle => 'Edit Section';

  @override
  String get customSectionsDeleteTitle => 'Delete Section?';

  @override
  String customSectionsDeleteMessage(Object name) {
    return 'Do you really want to delete \"$name\"?';
  }

  @override
  String get customSectionsSaved => 'Custom sections saved successfully.';

  @override
  String get customSectionsSaveError =>
      'The custom sections could not be saved.';

  @override
  String get customSectionTitle => 'Title';

  @override
  String get customSectionTitleRequired => 'Please enter a title.';

  @override
  String get customSectionText => 'Text';

  @override
  String get skillsAdd => 'Add';

  @override
  String get skillsEdit => 'Edit';

  @override
  String get skillsDelete => 'Delete';

  @override
  String get skillsActivate => 'Activate';

  @override
  String get skillsDeactivate => 'Deactivate';

  @override
  String get skillsTotal => 'Total';

  @override
  String get skillsActive => 'Active';

  @override
  String get skillsInactive => 'Inactive';

  @override
  String get skillsEmpty => 'No skills added yet.';

  @override
  String get skillsLoadError => 'The skills could not be loaded.';

  @override
  String get skillsUnsavedChanges => 'Unsaved changes';

  @override
  String get skillsPageTitle => 'Skills';

  @override
  String get skillsAddTitle => 'Add Skill';

  @override
  String get skillsEditTitle => 'Edit Skill';

  @override
  String get skillName => 'Name';

  @override
  String get skillNameRequired => 'Please enter a name.';

  @override
  String get skillsDeleteTitle => 'Delete Skill?';

  @override
  String skillsDeleteMessage(String name) {
    return 'Do you really want to delete \"$name\"?';
  }

  @override
  String get dialogCancel => 'Cancel';

  @override
  String get dialogApply => 'Apply';

  @override
  String get dialogDelete => 'Delete';

  @override
  String get skillsSaved => 'Skills saved successfully.';

  @override
  String get skillsSaveError => 'The skills could not be saved.';

  @override
  String get skillCategory => 'Category';

  @override
  String get skillCategoryNone => 'No category';

  @override
  String get skillCategoryNew => 'New category …';

  @override
  String get skillCategoryName => 'Category name';

  @override
  String get skillCategoryNameRequired => 'Please enter a category name.';

  @override
  String get skillCategoryExists => 'This category already exists.';

  @override
  String get skillCategoryAdd => 'Add category';

  @override
  String get skillCategoryEdit => 'Edit category';

  @override
  String get skillCategoryEditTitle => 'Edit Category';

  @override
  String get skillCategoryDelete => 'Delete category';

  @override
  String get skillCategoryDeleteTitle => 'Delete Category?';

  @override
  String skillCategoryDeleteMessage(String name) {
    return 'Do you really want to delete the category \"$name\"? Its skills are kept and will appear without a category.';
  }

  @override
  String get skillCategoryEmpty => 'No skills in this category yet.';

  @override
  String get skillCategoryMoveUp => 'Move up';

  @override
  String get skillCategoryMoveDown => 'Move down';

  @override
  String get discardChanges => 'Discard';

  @override
  String get discardChangesTitle => 'Discard changes?';

  @override
  String get discardChangesMessage => 'All unsaved changes will be lost.';

  @override
  String get languagesAddTitle => 'Add Language';

  @override
  String get languagesEditTitle => 'Edit Language';

  @override
  String get languageNameRequired => 'Please enter a language.';

  @override
  String get languageLevel => 'Proficiency level';

  @override
  String get languageLevelRequired => 'Please select a proficiency level.';

  @override
  String get languageLevelNative => 'Native speaker';

  @override
  String get languagesTotal => 'Total';

  @override
  String get languagesActive => 'Active';

  @override
  String get languagesInactive => 'Inactive';

  @override
  String get languagesActivate => 'Activate';

  @override
  String get languagesDeactivate => 'Deactivate';

  @override
  String get languagesDelete => 'Delete';

  @override
  String get languagesEmpty => 'No languages added yet.';

  @override
  String get languagesPageTitle => 'Language Skills';

  @override
  String get languagesLoadError => 'The languages could not be loaded.';

  @override
  String get languagesUnsavedChanges => 'Unsaved changes';

  @override
  String get languagesSaved => 'Languages saved successfully.';

  @override
  String get languagesSaveError => 'The languages could not be saved.';

  @override
  String get languagesDeleteTitle => 'Delete Language?';

  @override
  String languagesDeleteMessage(String name) {
    return 'Do you really want to delete \"$name\"?';
  }

  @override
  String get yearMonthPickerMonth => 'Month';

  @override
  String get yearMonthPickerYear => 'Year';

  @override
  String get yearMonthPickerMonthRequired => 'Please select a month.';

  @override
  String get yearMonthPickerYearRequired => 'Please select a year.';

  @override
  String get yearMonthPickerInvalidYear =>
      'Please enter a valid four-digit year.';

  @override
  String get workExperienceAddTitle => 'Add Work Experience';

  @override
  String get workExperienceEditTitle => 'Edit Work Experience';

  @override
  String get workExperienceJobTitle => 'Job title';

  @override
  String get workExperienceCompany => 'Company';

  @override
  String get workExperienceLocation => 'Location';

  @override
  String get workExperienceStartDate => 'Start date';

  @override
  String get workExperienceEndDate => 'End date';

  @override
  String get workExperienceCurrent => 'Currently employed';

  @override
  String get workExperienceDescription => 'Job description';

  @override
  String get workExperienceJobTitleRequired => 'Please enter a job title.';

  @override
  String get workExperienceCompanyRequired => 'Please enter a company.';

  @override
  String get workExperienceInvalidDateRange =>
      'The end date must not be before the start date.';

  @override
  String get workExperienceTotal => 'Total';

  @override
  String get workExperienceActive => 'Active';

  @override
  String get workExperienceInactive => 'Inactive';

  @override
  String get workExperienceActivate => 'Activate';

  @override
  String get workExperienceDeactivate => 'Deactivate';

  @override
  String get workExperienceDelete => 'Delete';

  @override
  String get workExperienceEmpty => 'No work experience added yet.';

  @override
  String get workExperiencePresent => 'Present';

  @override
  String get workExperienceLoadError =>
      'The work experiences could not be loaded.';

  @override
  String get workExperienceUnsavedChanges => 'Unsaved changes';

  @override
  String get workExperienceSaved => 'Work experience saved successfully.';

  @override
  String get workExperienceSaveError =>
      'The work experiences could not be saved.';

  @override
  String get workExperienceDeleteTitle => 'Delete Work Experience?';

  @override
  String workExperienceDeleteMessage(String name) {
    return 'Do you really want to delete \"$name\"?';
  }

  @override
  String get educationAddTitle => 'Add Education';

  @override
  String get educationEditTitle => 'Edit Education';

  @override
  String get educationEntryTitle => 'Qualification';

  @override
  String get educationInstitution => 'Educational Institution';

  @override
  String get educationLocation => 'Location';

  @override
  String get educationStartDate => 'Start Date';

  @override
  String get educationEndDate => 'End Date';

  @override
  String get educationOngoing => 'Education is ongoing';

  @override
  String get educationDescription => 'Description (optional)';

  @override
  String get educationTitleRequired => 'Please enter a qualification.';

  @override
  String get educationInstitutionRequired =>
      'Please enter an educational institution.';

  @override
  String get educationInvalidDateRange =>
      'The end date must not be before the start date.';

  @override
  String get educationTotal => 'Total';

  @override
  String get educationActive => 'Active';

  @override
  String get educationInactive => 'Inactive';

  @override
  String get educationEmpty => 'No education entries added yet.';

  @override
  String get educationActivate => 'Activate';

  @override
  String get educationDeactivate => 'Deactivate';

  @override
  String get educationEdit => 'Edit';

  @override
  String get educationDelete => 'Delete';

  @override
  String get educationPresent => 'Present';

  @override
  String get educationPageTitle => 'Education & Training';

  @override
  String get educationLoadError => 'The education data could not be loaded.';

  @override
  String get educationUnsavedChanges => 'Unsaved changes';

  @override
  String get educationSaved => 'Education data saved successfully.';

  @override
  String get educationSaveError => 'The education data could not be saved.';

  @override
  String get educationDeleteTitle => 'Delete Education?';

  @override
  String educationDeleteMessage(String name) {
    return 'Do you really want to delete \"$name\"?';
  }

  @override
  String get educationDiscardTitle => 'Discard changes?';

  @override
  String get educationDiscardConfirm => 'Discard';

  @override
  String get educationRetry => 'Try again';

  @override
  String get projectImageDialogTitle => 'Adjust Project Image';

  @override
  String get projectImageLandscape => 'Landscape';

  @override
  String get projectImagePortrait => 'Portrait';

  @override
  String get projectImageSquare => 'Square';

  @override
  String get projectImageCropHint =>
      'The image will be cropped from the center.';

  @override
  String get projectImageProcessError => 'The image could not be processed.';

  @override
  String get projectsAddTitle => 'Add Project';

  @override
  String get projectsEditTitle => 'Edit Project';

  @override
  String get projectName => 'Project Name';

  @override
  String get projectNameRequired => 'Please enter a project name.';

  @override
  String get projectDescription => 'Description';

  @override
  String get projectTechnologies => 'Technologies';

  @override
  String get projectUrl => 'Project Link';

  @override
  String get projectImage => 'Project Image';

  @override
  String get projectImageEmpty => 'No project image added.';

  @override
  String get projectImageChoose => 'Select Image';

  @override
  String get projectImageReplace => 'Replace Image';

  @override
  String get projectImageRemove => 'Remove Image';

  @override
  String get projectImagePickError => 'The image could not be opened.';

  @override
  String get projectImageUnavailable => 'The image preview is unavailable.';

  @override
  String get projectsEmpty => 'No projects added yet.';

  @override
  String get projectsActivate => 'Activate';

  @override
  String get projectsDeactivate => 'Deactivate';

  @override
  String get projectsEdit => 'Edit';

  @override
  String get projectsDelete => 'Delete';

  @override
  String get projectsPageTitle => 'Projects';

  @override
  String get projectsTotal => 'Total';

  @override
  String get projectsActive => 'Active';

  @override
  String get projectsInactive => 'Inactive';

  @override
  String get projectsUnsavedChanges => 'Unsaved changes';

  @override
  String get projectsLoadError => 'The projects could not be loaded.';

  @override
  String get projectsRetry => 'Try again';

  @override
  String get projectsSaved => 'Projects saved successfully.';

  @override
  String get projectsSaveError => 'The projects could not be saved.';

  @override
  String get projectsUpdateError => 'The project could not be applied.';

  @override
  String get projectsDeleteTitle => 'Delete Project?';

  @override
  String projectsDeleteMessage(String name) {
    return 'Do you really want to delete \"$name\"?';
  }

  @override
  String get projectsDiscardTitle => 'Discard changes?';

  @override
  String get projectsDiscardConfirm => 'Discard';

  @override
  String get settingsGeneral => 'General';

  @override
  String get settingsLanguage => 'Language';

  @override
  String get settingsExportDirectory => 'Default PDF export folder';

  @override
  String get settingsSystemDefault => 'Use system default';

  @override
  String get settingsChooseDirectory => 'Choose folder';

  @override
  String get settingsResetDirectory => 'Reset folder';

  @override
  String get settingsDirectoryUnavailable => 'The folder is unavailable.';

  @override
  String get settingsSaveError => 'Could not save settings.';

  @override
  String get settingsBackupRestore => 'Backup and restore';

  @override
  String get settingsBackupPrivacy =>
      'The ZIP backup is unencrypted and contains personal information. Store it in a safe place.';

  @override
  String settingsLastBackup(String value) {
    return 'Last successful backup: $value';
  }

  @override
  String get settingsNoBackup => 'None yet';

  @override
  String get settingsCreateBackup => 'Create backup';

  @override
  String get settingsRestore => 'Restore';

  @override
  String get settingsBackupCreated => 'Backup created.';

  @override
  String get settingsBackupTimestampError =>
      'Backup created. Its timestamp could not be saved.';

  @override
  String get settingsBackupError =>
      'Could not create the backup. Check saved files and the destination folder.';

  @override
  String get settingsPendingChanges =>
      'Save or discard pending changes, then try again.';

  @override
  String get settingsInvalidBackup =>
      'The backup is damaged, unsafe, or incompatible with this version.';

  @override
  String get settingsRestoreConfirmTitle => 'Replace saved data?';

  @override
  String get settingsRestoreConfirmText =>
      'Restoring replaces all saved application data, files, and settings. A local safety backup is created first.';

  @override
  String get settingsRestoreError => 'Could not complete the restore.';

  @override
  String get settingsRestored => 'Backup restored';

  @override
  String get settingsSafetyLocation => 'Your previous data was backed up here:';

  @override
  String get settingsAbout => 'About the application';

  @override
  String settingsVersion(String value) {
    return 'Version $value';
  }

  @override
  String get settingsDeveloper => 'Developer: Housni Zalam';

  @override
  String get settingsRepository => 'GitHub repository';

  @override
  String get settingsLinkError => 'Could not open the GitHub repository.';

  @override
  String get settingsPersonalDraft =>
      'Your personal data has unsaved changes. Discard these changes to open Settings?';
}
