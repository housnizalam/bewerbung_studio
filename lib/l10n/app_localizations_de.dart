// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for German (`de`).
class AppLocalizationsDe extends AppLocalizations {
  AppLocalizationsDe([String locale = 'de']) : super(locale);

  @override
  String get personalDataUnsavedChanges => 'Ungespeicherte Änderungen';

  @override
  String get companyName => 'Unternehmensname';

  @override
  String get appTitle => 'Bewerbung Studio';

  @override
  String get dashboard => 'Übersicht';

  @override
  String get myData => 'Meine Daten';

  @override
  String get dashboardProfile => 'Mein Profil';

  @override
  String get dashboardEditProfile => 'Persönliche Daten bearbeiten';

  @override
  String get dashboardProfileEmpty =>
      'Fügen Sie Ihren Namen, Ihre Berufsbezeichnung und Ihre Kontaktdaten hinzu.';

  @override
  String get dashboardProfileUnavailable =>
      'Das Profil konnte nicht geladen werden.';

  @override
  String get dashboardDesign => 'Aktuelles Design';

  @override
  String get dashboardChangeDesign => 'Design ändern';

  @override
  String get dashboardTemplateSample =>
      'Beispieldeckblatt der ausgewählten Vorlage';

  @override
  String get dashboardQuickActions => 'Schnellaktionen';

  @override
  String get dashboardEditLetter => 'Anschreiben bearbeiten';

  @override
  String get dashboardPreviewApplication => 'Bewerbung ansehen';

  @override
  String get dashboardLoading => 'Wird geladen…';

  @override
  String get dashboardCountsUnavailable => 'Anzahl nicht verfügbar';

  @override
  String dashboardDataCount(int total, int active) {
    return '$total gesamt · $active aktiv';
  }

  @override
  String get application => 'Anschreiben';

  @override
  String get letterHint =>
      'Anschreiben hier eingeben oder einfügen. Name und Unterschrift werden automatisch ergänzt.';

  @override
  String get letterUnsaved => 'Nicht gespeicherte Änderungen';

  @override
  String get letterSaved => 'Anschreiben gespeichert.';

  @override
  String get letterLoadError =>
      'Anschreiben oder Unterschrift konnte nicht geladen werden.';

  @override
  String get letterSaveError =>
      'Speichern fehlgeschlagen. Bitte erneut versuchen.';

  @override
  String get letterOverflow =>
      'Das Anschreiben umfasst mehrere A4-Seiten. Vorschau und PDF-Export enthalten den vollständigen Text.';

  @override
  String get signatureSettings => 'Name und Unterschrift';

  @override
  String get signatureName => 'Name unter dem Anschreiben';

  @override
  String get signatureHint =>
      'Wird separat gespeichert und für jedes Anschreiben verwendet.';

  @override
  String get signatureImport => 'Unterschrift importieren';

  @override
  String get signatureReplace => 'Bild ersetzen';

  @override
  String get signatureRemove => 'Bild entfernen';

  @override
  String get signatureThreshold =>
      'Schwellenwert für die Hintergrundentfernung';

  @override
  String get signatureError =>
      'Keine lesbare Unterschrift. Bitte ein PNG- oder JPEG-Bild mit sichtbaren Linien wählen oder den Schwellenwert erhöhen.';

  @override
  String get signatureMissing =>
      'Die Unterschrift konnte nicht geladen werden. Bitte ersetzen oder entfernen Sie das Bild.';

  @override
  String get signatureSaved => 'Name und Unterschrift gespeichert.';

  @override
  String get designTemplate => 'Dokumentvorlage';

  @override
  String get designColor => 'Dokumentfarbe';

  @override
  String get designReset => 'Farbpalette zurücksetzen';

  @override
  String get designPrimary => 'Primärfarbe';

  @override
  String get designSecondary => 'Sekundärfarbe';

  @override
  String get designCoverText => 'Deckblatttext';

  @override
  String get designHeadingText => 'Abschnittsüberschriften';

  @override
  String get designBodyText => 'Fließtext';

  @override
  String get designAutomatic => 'Automatischer Kontrast';

  @override
  String get designContrastWarning =>
      'Einige gewählte Textfarben haben einen geringen Kontrast zum Hintergrund. Speichern und Exportieren sind weiterhin möglich.';

  @override
  String get designHex => 'Hex-Farbe';

  @override
  String get designHue => 'Farbton';

  @override
  String get designPreview => 'Vorschau ohne Zeugnisse';

  @override
  String get designCover => 'Deckblatt';

  @override
  String get designNone => 'Kein Deckblatt';

  @override
  String get designGenerated => 'Deckblatt der Vorlage';

  @override
  String get designCustom => 'Eigenes Deckblatt';

  @override
  String get designImport => 'Datei auswählen';

  @override
  String get designReplace => 'Ersetzen';

  @override
  String get designRemove => 'Entfernen';

  @override
  String get designTypes =>
      'PNG, JPG, JPEG oder einseitiges PDF in A4 (Hochformat).';

  @override
  String get designBadFile =>
      'Deckblatt nicht lesbar. Bitte eine gültige Datei auswählen.';

  @override
  String get designPageCount => 'Das PDF muss genau eine Seite enthalten.';

  @override
  String get designPageSize =>
      'Bitte ein PDF in A4-Hochformat wählen. Andere Formate können nicht verlustfrei angepasst werden.';

  @override
  String get designSaved => 'Design gespeichert.';

  @override
  String get designLoadError => 'Design konnte nicht geladen werden.';

  @override
  String get designSaveError => 'Design konnte nicht gespeichert werden.';

  @override
  String get designUnsaved => 'Nicht gespeicherte Änderungen';

  @override
  String get designPick => 'Farbe wählen';

  @override
  String get designMissing => 'Bitte ein Deckblatt auswählen.';

  @override
  String get design => 'Design';

  @override
  String get exportPdf => 'PDF exportieren';

  @override
  String get settings => 'Einstellungen';

  @override
  String get save => 'Speichern';

  @override
  String get cancel => 'Abbrechen';

  @override
  String get add => 'Hinzufügen';

  @override
  String get edit => 'Bearbeiten';

  @override
  String get delete => 'Löschen';

  @override
  String get language => 'Sprache';

  @override
  String get savePdf => 'PDF speichern';

  @override
  String get pdfSaved => 'PDF erfolgreich gespeichert.';

  @override
  String get pdfSaveError => 'Die PDF-Datei konnte nicht gespeichert werden.';

  @override
  String get pdfLoadError => 'Die PDF-Datei konnte nicht erstellt werden.';

  @override
  String get pdfLoading => 'PDF wird erstellt...';

  @override
  String get personalDetails => 'Persönlich';

  @override
  String get personalInformation => 'Persönliche Daten';

  @override
  String get workExperience => 'Berufserfahrung';

  @override
  String get education => 'Bildung';

  @override
  String get skills => 'Kenntnisse';

  @override
  String get languages => 'Sprachen';

  @override
  String get projects => 'Projekte';

  @override
  String get certificates => 'Zeugnisse';

  @override
  String get customSections => 'Eigene Abschnitte';

  @override
  String get contactDetails => 'Kontaktdaten';

  @override
  String get onlineProfiles => 'Online-Profile';

  @override
  String get profileSummary => 'Kurzprofil';

  @override
  String get comingSoon => 'Dieser Bereich befindet sich in Entwicklung.';

  @override
  String get firstName => 'Vorname';

  @override
  String get lastName => 'Nachname';

  @override
  String get jobTitle => 'Berufsbezeichnung';

  @override
  String get birthDate => 'Geburtsdatum';

  @override
  String get street => 'Straße und Hausnummer';

  @override
  String get postalCode => 'Postleitzahl';

  @override
  String get city => 'Wohnort';

  @override
  String get country => 'Land';

  @override
  String get phone => 'Telefon';

  @override
  String get email => 'E-Mail';

  @override
  String get website => 'Webseite';

  @override
  String get linkedIn => 'LinkedIn';

  @override
  String get github => 'GitHub';

  @override
  String get profilePhoto => 'Bewerbungsfoto';

  @override
  String get selectPhoto => 'Foto auswählen';

  @override
  String get selectDate => 'Datum auswählen';

  @override
  String get clearDate => 'Datum entfernen';

  @override
  String get personalDataSaved => 'Persönliche Daten erfolgreich gespeichert.';

  @override
  String get personalDataSaveError =>
      'Die persönlichen Daten konnten nicht gespeichert werden.';

  @override
  String get personalDataLoadError =>
      'Die persönlichen Daten konnten nicht geladen werden.';

  @override
  String get saving => 'Wird gespeichert...';

  @override
  String get retry => 'Erneut versuchen';

  @override
  String get invalidEmail => 'Bitte eine gültige E-Mail-Adresse eingeben.';

  @override
  String get invalidPhone => 'Bitte eine gültige Telefonnummer eingeben.';

  @override
  String get invalidUrl => 'Bitte einen gültigen Link eingeben.';

  @override
  String get validationError => 'Bitte überprüfen Sie Ihre Eingaben.';

  @override
  String get changePhoto => 'Foto ändern';

  @override
  String get removePhoto => 'Foto entfernen';

  @override
  String get photoLoadError => 'Das Foto konnte nicht geladen werden.';

  @override
  String get photoSelectionError =>
      'Das ausgewählte Bild konnte nicht geöffnet werden.';

  @override
  String get photoTooLarge => 'Das Bild darf maximal 20 MB groß sein.';

  @override
  String get certificatesAdd => 'Hinzufügen';

  @override
  String get certificatesEdit => 'Bearbeiten';

  @override
  String get certificatesDelete => 'Löschen';

  @override
  String get certificatesActivate => 'Aktivieren';

  @override
  String get certificatesDeactivate => 'Deaktivieren';

  @override
  String get certificatesTotal => 'Gesamt';

  @override
  String get certificatesActive => 'Aktiv';

  @override
  String get certificatesInactive => 'Inaktiv';

  @override
  String get certificatesEmpty => 'Noch keine Zeugnisse vorhanden.';

  @override
  String get certificatesLoadError =>
      'Die Zeugnisse konnten nicht geladen werden.';

  @override
  String get certificatesUnsavedChanges => 'Nicht gespeicherte Änderungen';

  @override
  String get certificatesPageTitle => 'Zeugnisse';

  @override
  String get certificatesAddTitle => 'Zeugnis hinzufügen';

  @override
  String get certificatesEditTitle => 'Zeugnis bearbeiten';

  @override
  String get certificatesDeleteTitle => 'Zeugnis löschen?';

  @override
  String certificatesDeleteMessage(Object name) {
    return 'Möchten Sie „$name“ wirklich löschen?';
  }

  @override
  String get certificatesSaved => 'Zeugnisse erfolgreich gespeichert.';

  @override
  String get certificatesSaveError =>
      'Die Zeugnisse konnten nicht gespeichert werden.';

  @override
  String get certificateTitle => 'Titel';

  @override
  String get certificateIssuer => 'Aussteller';

  @override
  String get certificateDate => 'Ausstellungsdatum';

  @override
  String get certificateFile => 'Datei auswählen (PDF, JPG, JPEG, PNG) *';

  @override
  String get certificatePreview => 'Vorschau';

  @override
  String get certificateError =>
      'Datei fehlt oder ist nicht lesbar. Bitte eine gültige PDF-, JPEG- oder PNG-Datei auswählen.';

  @override
  String get customSectionsAdd => 'Hinzufügen';

  @override
  String get customSectionsEdit => 'Bearbeiten';

  @override
  String get customSectionsDelete => 'Löschen';

  @override
  String get customSectionsActivate => 'Aktivieren';

  @override
  String get customSectionsDeactivate => 'Deaktivieren';

  @override
  String get customSectionsTotal => 'Gesamt';

  @override
  String get customSectionsActive => 'Aktiv';

  @override
  String get customSectionsInactive => 'Inaktiv';

  @override
  String get customSectionsEmpty => 'Noch keine Abschnitte vorhanden.';

  @override
  String get customSectionsLoadError =>
      'Die Abschnitte konnten nicht geladen werden.';

  @override
  String get customSectionsUnsavedChanges => 'Nicht gespeicherte Änderungen';

  @override
  String get customSectionsAddTitle => 'Abschnitt hinzufügen';

  @override
  String get customSectionsEditTitle => 'Abschnitt bearbeiten';

  @override
  String get customSectionsDeleteTitle => 'Abschnitt löschen?';

  @override
  String customSectionsDeleteMessage(Object name) {
    return 'Möchten Sie „$name“ wirklich löschen?';
  }

  @override
  String get customSectionsSaved => 'Abschnitte erfolgreich gespeichert.';

  @override
  String get customSectionsSaveError =>
      'Die Abschnitte konnten nicht gespeichert werden.';

  @override
  String get customSectionTitle => 'Titel';

  @override
  String get customSectionTitleRequired => 'Bitte einen Titel eingeben.';

  @override
  String get customSectionText => 'Text';

  @override
  String get skillsAdd => 'Hinzufügen';

  @override
  String get skillsEdit => 'Bearbeiten';

  @override
  String get skillsDelete => 'Löschen';

  @override
  String get skillsActivate => 'Aktivieren';

  @override
  String get skillsDeactivate => 'Deaktivieren';

  @override
  String get skillsTotal => 'Gesamt';

  @override
  String get skillsActive => 'Aktiv';

  @override
  String get skillsInactive => 'Inaktiv';

  @override
  String get skillsEmpty => 'Noch keine Kenntnisse vorhanden.';

  @override
  String get skillsLoadError => 'Die Kenntnisse konnten nicht geladen werden.';

  @override
  String get skillsUnsavedChanges => 'Nicht gespeicherte Änderungen';

  @override
  String get skillsPageTitle => 'Kenntnisse';

  @override
  String get skillsAddTitle => 'Kenntnis hinzufügen';

  @override
  String get skillsEditTitle => 'Kenntnis bearbeiten';

  @override
  String get skillName => 'Bezeichnung';

  @override
  String get skillNameRequired => 'Bitte eine Bezeichnung eingeben.';

  @override
  String get skillsDeleteTitle => 'Kenntnis löschen?';

  @override
  String skillsDeleteMessage(String name) {
    return 'Möchten Sie „$name“ wirklich löschen?';
  }

  @override
  String get dialogCancel => 'Abbrechen';

  @override
  String get dialogApply => 'Übernehmen';

  @override
  String get dialogDelete => 'Löschen';

  @override
  String get skillsSaved => 'Kenntnisse erfolgreich gespeichert.';

  @override
  String get skillsSaveError =>
      'Die Kenntnisse konnten nicht gespeichert werden.';

  @override
  String get skillCategory => 'Kategorie';

  @override
  String get skillCategoryNone => 'Ohne Kategorie';

  @override
  String get skillCategoryNew => 'Neue Kategorie …';

  @override
  String get skillCategoryName => 'Kategoriename';

  @override
  String get skillCategoryNameRequired =>
      'Bitte einen Kategorienamen eingeben.';

  @override
  String get skillCategoryExists => 'Diese Kategorie existiert bereits.';

  @override
  String get skillCategoryAdd => 'Kategorie hinzufügen';

  @override
  String get skillCategoryEdit => 'Kategorie bearbeiten';

  @override
  String get skillCategoryEditTitle => 'Kategorie bearbeiten';

  @override
  String get skillCategoryDelete => 'Kategorie löschen';

  @override
  String get skillCategoryDeleteTitle => 'Kategorie löschen?';

  @override
  String skillCategoryDeleteMessage(String name) {
    return 'Möchten Sie die Kategorie „$name“ löschen? Die enthaltenen Kenntnisse bleiben erhalten und erscheinen danach ohne Kategorie.';
  }

  @override
  String get skillCategoryEmpty => 'Noch keine Kenntnisse in dieser Kategorie.';

  @override
  String get skillCategoryMoveUp => 'Nach oben';

  @override
  String get skillCategoryMoveDown => 'Nach unten';

  @override
  String get discardChanges => 'Verwerfen';

  @override
  String get discardChangesTitle => 'Änderungen verwerfen?';

  @override
  String get discardChangesMessage =>
      'Alle nicht gespeicherten Änderungen gehen verloren.';

  @override
  String get languagesAddTitle => 'Sprache hinzufügen';

  @override
  String get languagesEditTitle => 'Sprache bearbeiten';

  @override
  String get languageNameRequired => 'Bitte eine Sprache eingeben.';

  @override
  String get languageLevel => 'Sprachniveau';

  @override
  String get languageLevelRequired => 'Bitte ein Sprachniveau auswählen.';

  @override
  String get languageLevelNative => 'Muttersprache';

  @override
  String get languagesTotal => 'Gesamt';

  @override
  String get languagesActive => 'Aktiv';

  @override
  String get languagesInactive => 'Inaktiv';

  @override
  String get languagesActivate => 'Aktivieren';

  @override
  String get languagesDeactivate => 'Deaktivieren';

  @override
  String get languagesDelete => 'Löschen';

  @override
  String get languagesEmpty => 'Noch keine Sprachen vorhanden.';

  @override
  String get languagesPageTitle => 'Sprachkenntnisse';

  @override
  String get languagesLoadError => 'Die Sprachen konnten nicht geladen werden.';

  @override
  String get languagesUnsavedChanges => 'Nicht gespeicherte Änderungen';

  @override
  String get languagesSaved => 'Sprachen erfolgreich gespeichert.';

  @override
  String get languagesSaveError =>
      'Die Sprachen konnten nicht gespeichert werden.';

  @override
  String get languagesDeleteTitle => 'Sprache löschen?';

  @override
  String languagesDeleteMessage(String name) {
    return 'Möchten Sie „$name“ wirklich löschen?';
  }

  @override
  String get yearMonthPickerMonth => 'Monat';

  @override
  String get yearMonthPickerYear => 'Jahr';

  @override
  String get yearMonthPickerMonthRequired => 'Bitte einen Monat auswählen.';

  @override
  String get yearMonthPickerYearRequired => 'Bitte ein Jahr auswählen.';

  @override
  String get yearMonthPickerInvalidYear =>
      'Bitte ein gültiges vierstelliges Jahr eingeben.';

  @override
  String get workExperienceAddTitle => 'Berufserfahrung hinzufügen';

  @override
  String get workExperienceEditTitle => 'Berufserfahrung bearbeiten';

  @override
  String get workExperienceJobTitle => 'Berufsbezeichnung';

  @override
  String get workExperienceCompany => 'Unternehmen';

  @override
  String get workExperienceLocation => 'Standort';

  @override
  String get workExperienceStartDate => 'Beginn';

  @override
  String get workExperienceEndDate => 'Ende';

  @override
  String get workExperienceCurrent => 'Derzeit beschäftigt';

  @override
  String get workExperienceDescription => 'Tätigkeitsbeschreibung';

  @override
  String get workExperienceJobTitleRequired =>
      'Bitte eine Berufsbezeichnung eingeben.';

  @override
  String get workExperienceCompanyRequired => 'Bitte ein Unternehmen eingeben.';

  @override
  String get workExperienceInvalidDateRange =>
      'Das Enddatum darf nicht vor dem Startdatum liegen.';

  @override
  String get workExperienceTotal => 'Gesamt';

  @override
  String get workExperienceActive => 'Aktiv';

  @override
  String get workExperienceInactive => 'Inaktiv';

  @override
  String get workExperienceActivate => 'Aktivieren';

  @override
  String get workExperienceDeactivate => 'Deaktivieren';

  @override
  String get workExperienceDelete => 'Löschen';

  @override
  String get workExperienceEmpty => 'Noch keine Berufserfahrungen vorhanden.';

  @override
  String get workExperiencePresent => 'Heute';

  @override
  String get workExperienceLoadError =>
      'Die Berufserfahrungen konnten nicht geladen werden.';

  @override
  String get workExperienceUnsavedChanges => 'Nicht gespeicherte Änderungen';

  @override
  String get workExperienceSaved =>
      'Berufserfahrungen erfolgreich gespeichert.';

  @override
  String get workExperienceSaveError =>
      'Die Berufserfahrungen konnten nicht gespeichert werden.';

  @override
  String get workExperienceDeleteTitle => 'Berufserfahrung löschen?';

  @override
  String workExperienceDeleteMessage(String name) {
    return 'Möchten Sie „$name“ wirklich löschen?';
  }

  @override
  String get educationAddTitle => 'Ausbildung hinzufügen';

  @override
  String get educationEditTitle => 'Ausbildung bearbeiten';

  @override
  String get educationEntryTitle => 'Bezeichnung';

  @override
  String get educationInstitution => 'Bildungseinrichtung';

  @override
  String get educationLocation => 'Ort';

  @override
  String get educationStartDate => 'Beginn';

  @override
  String get educationEndDate => 'Ende';

  @override
  String get educationOngoing => 'Ausbildung läuft noch';

  @override
  String get educationDescription => 'Beschreibung (optional)';

  @override
  String get educationTitleRequired => 'Bitte eine Bezeichnung eingeben.';

  @override
  String get educationInstitutionRequired =>
      'Bitte eine Bildungseinrichtung eingeben.';

  @override
  String get educationInvalidDateRange =>
      'Das Enddatum darf nicht vor dem Startdatum liegen.';

  @override
  String get educationTotal => 'Gesamt';

  @override
  String get educationActive => 'Aktiv';

  @override
  String get educationInactive => 'Inaktiv';

  @override
  String get educationEmpty => 'Noch keine Ausbildungseinträge vorhanden.';

  @override
  String get educationActivate => 'Aktivieren';

  @override
  String get educationDeactivate => 'Deaktivieren';

  @override
  String get educationEdit => 'Bearbeiten';

  @override
  String get educationDelete => 'Löschen';

  @override
  String get educationPresent => 'Heute';

  @override
  String get educationPageTitle => 'Ausbildung & Weiterbildung';

  @override
  String get educationLoadError =>
      'Die Ausbildungsdaten konnten nicht geladen werden.';

  @override
  String get educationUnsavedChanges => 'Nicht gespeicherte Änderungen';

  @override
  String get educationSaved => 'Ausbildungsdaten erfolgreich gespeichert.';

  @override
  String get educationSaveError =>
      'Die Ausbildungsdaten konnten nicht gespeichert werden.';

  @override
  String get educationDeleteTitle => 'Ausbildung löschen?';

  @override
  String educationDeleteMessage(String name) {
    return 'Möchten Sie „$name“ wirklich löschen?';
  }

  @override
  String get educationDiscardTitle => 'Änderungen verwerfen?';

  @override
  String get educationDiscardConfirm => 'Verwerfen';

  @override
  String get educationRetry => 'Erneut versuchen';

  @override
  String get projectImageDialogTitle => 'Projektbild anpassen';

  @override
  String get projectImageLandscape => 'Querformat';

  @override
  String get projectImagePortrait => 'Hochformat';

  @override
  String get projectImageSquare => 'Quadratisch';

  @override
  String get projectImageCropHint => 'Das Bild wird mittig zugeschnitten.';

  @override
  String get projectImageProcessError =>
      'Das Bild konnte nicht verarbeitet werden.';

  @override
  String get projectsAddTitle => 'Projekt hinzufügen';

  @override
  String get projectsEditTitle => 'Projekt bearbeiten';

  @override
  String get projectName => 'Projektname';

  @override
  String get projectNameRequired => 'Bitte einen Projektnamen eingeben.';

  @override
  String get projectDescription => 'Beschreibung';

  @override
  String get projectTechnologies => 'Technologien';

  @override
  String get projectUrl => 'Projektlink';

  @override
  String get projectImage => 'Projektbild';

  @override
  String get projectImageEmpty => 'Kein Projektbild vorhanden.';

  @override
  String get projectImageChoose => 'Bild auswählen';

  @override
  String get projectImageReplace => 'Bild ersetzen';

  @override
  String get projectImageRemove => 'Bild entfernen';

  @override
  String get projectImagePickError => 'Das Bild konnte nicht geöffnet werden.';

  @override
  String get projectImageUnavailable => 'Die Bildvorschau ist nicht verfügbar.';

  @override
  String get projectsEmpty => 'Noch keine Projekte vorhanden.';

  @override
  String get projectsActivate => 'Aktivieren';

  @override
  String get projectsDeactivate => 'Deaktivieren';

  @override
  String get projectsEdit => 'Bearbeiten';

  @override
  String get projectsDelete => 'Löschen';

  @override
  String get projectsPageTitle => 'Projekte';

  @override
  String get projectsTotal => 'Gesamt';

  @override
  String get projectsActive => 'Aktiv';

  @override
  String get projectsInactive => 'Inaktiv';

  @override
  String get projectsUnsavedChanges => 'Nicht gespeicherte Änderungen';

  @override
  String get projectsLoadError => 'Die Projekte konnten nicht geladen werden.';

  @override
  String get projectsRetry => 'Erneut versuchen';

  @override
  String get projectsSaved => 'Projekte erfolgreich gespeichert.';

  @override
  String get projectsSaveError =>
      'Die Projekte konnten nicht gespeichert werden.';

  @override
  String get projectsUpdateError =>
      'Das Projekt konnte nicht übernommen werden.';

  @override
  String get projectsDeleteTitle => 'Projekt löschen?';

  @override
  String projectsDeleteMessage(String name) {
    return 'Möchten Sie „$name“ wirklich löschen?';
  }

  @override
  String get projectsDiscardTitle => 'Änderungen verwerfen?';

  @override
  String get projectsDiscardConfirm => 'Verwerfen';

  @override
  String get settingsGeneral => 'Allgemein';

  @override
  String get settingsLanguage => 'Sprache';

  @override
  String get settingsExportDirectory => 'Standardordner für PDF-Exporte';

  @override
  String get settingsSystemDefault => 'Systemstandard verwenden';

  @override
  String get settingsChooseDirectory => 'Ordner auswählen';

  @override
  String get settingsResetDirectory => 'Ordner zurücksetzen';

  @override
  String get settingsDirectoryUnavailable => 'Der Ordner ist nicht verfügbar.';

  @override
  String get settingsSaveError =>
      'Die Einstellungen konnten nicht gespeichert werden.';

  @override
  String get settingsBackupRestore => 'Sicherung und Wiederherstellung';

  @override
  String get settingsBackupPrivacy =>
      'Die ZIP-Sicherung ist unverschlüsselt und enthält personenbezogene Daten. Bewahren Sie sie an einem sicheren Ort auf.';

  @override
  String settingsLastBackup(String value) {
    return 'Letzte erfolgreiche Sicherung: $value';
  }

  @override
  String get settingsNoBackup => 'Noch keine';

  @override
  String get settingsCreateBackup => 'Sicherung erstellen';

  @override
  String get settingsRestore => 'Wiederherstellen';

  @override
  String get settingsBackupCreated => 'Die Sicherung wurde erstellt.';

  @override
  String get settingsBackupTimestampError =>
      'Die Sicherung wurde erstellt. Der Zeitpunkt konnte nicht gespeichert werden.';

  @override
  String get settingsBackupError =>
      'Die Sicherung konnte nicht erstellt werden. Prüfen Sie die gespeicherten Dateien und den Zielordner.';

  @override
  String get settingsPendingChanges =>
      'Speichern oder verwerfen Sie offene Änderungen, und versuchen Sie es erneut.';

  @override
  String get settingsInvalidBackup =>
      'Die Sicherung ist beschädigt, unsicher oder mit dieser Version nicht kompatibel.';

  @override
  String get settingsRestoreConfirmTitle => 'Gespeicherte Daten ersetzen?';

  @override
  String get settingsRestoreConfirmText =>
      'Die Wiederherstellung ersetzt alle gespeicherten Bewerbungsdaten, Dateien und Einstellungen. Zuvor wird automatisch eine lokale Sicherheitssicherung erstellt.';

  @override
  String get settingsRestoreError =>
      'Die Wiederherstellung konnte nicht abgeschlossen werden.';

  @override
  String get settingsRestored => 'Sicherung wiederhergestellt';

  @override
  String get settingsSafetyLocation =>
      'Die Sicherung Ihrer vorherigen Daten liegt hier:';

  @override
  String get settingsAbout => 'Über die Anwendung';

  @override
  String settingsVersion(String value) {
    return 'Version $value';
  }

  @override
  String get settingsDeveloper => 'Entwickler: Housni Zalam';

  @override
  String get settingsRepository => 'GitHub-Repository';

  @override
  String get settingsLinkError =>
      'Das GitHub-Repository konnte nicht geöffnet werden.';

  @override
  String get settingsPersonalDraft =>
      'Ihre persönlichen Daten enthalten ungespeicherte Änderungen. Möchten Sie sie verwerfen, um die Einstellungen zu öffnen?';
}
