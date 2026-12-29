import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_de.dart';
import 'app_localizations_en.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('de'),
    Locale('en'),
  ];

  /// No description provided for @personalDataUnsavedChanges.
  ///
  /// In de, this message translates to:
  /// **'Ungespeicherte Änderungen'**
  String get personalDataUnsavedChanges;

  /// No description provided for @companyName.
  ///
  /// In de, this message translates to:
  /// **'Unternehmensname'**
  String get companyName;

  /// No description provided for @appTitle.
  ///
  /// In de, this message translates to:
  /// **'Bewerbung Studio'**
  String get appTitle;

  /// No description provided for @dashboard.
  ///
  /// In de, this message translates to:
  /// **'Übersicht'**
  String get dashboard;

  /// No description provided for @myData.
  ///
  /// In de, this message translates to:
  /// **'Meine Daten'**
  String get myData;

  /// No description provided for @dashboardProfile.
  ///
  /// In de, this message translates to:
  /// **'Mein Profil'**
  String get dashboardProfile;

  /// No description provided for @dashboardEditProfile.
  ///
  /// In de, this message translates to:
  /// **'Persönliche Daten bearbeiten'**
  String get dashboardEditProfile;

  /// No description provided for @dashboardProfileEmpty.
  ///
  /// In de, this message translates to:
  /// **'Fügen Sie Ihren Namen, Ihre Berufsbezeichnung und Ihre Kontaktdaten hinzu.'**
  String get dashboardProfileEmpty;

  /// No description provided for @dashboardProfileUnavailable.
  ///
  /// In de, this message translates to:
  /// **'Das Profil konnte nicht geladen werden.'**
  String get dashboardProfileUnavailable;

  /// No description provided for @dashboardDesign.
  ///
  /// In de, this message translates to:
  /// **'Aktuelles Design'**
  String get dashboardDesign;

  /// No description provided for @dashboardChangeDesign.
  ///
  /// In de, this message translates to:
  /// **'Design ändern'**
  String get dashboardChangeDesign;

  /// No description provided for @dashboardTemplateSample.
  ///
  /// In de, this message translates to:
  /// **'Beispieldeckblatt der ausgewählten Vorlage'**
  String get dashboardTemplateSample;

  /// No description provided for @dashboardQuickActions.
  ///
  /// In de, this message translates to:
  /// **'Schnellaktionen'**
  String get dashboardQuickActions;

  /// No description provided for @dashboardEditLetter.
  ///
  /// In de, this message translates to:
  /// **'Anschreiben bearbeiten'**
  String get dashboardEditLetter;

  /// No description provided for @dashboardPreviewApplication.
  ///
  /// In de, this message translates to:
  /// **'Bewerbung ansehen'**
  String get dashboardPreviewApplication;

  /// No description provided for @dashboardLoading.
  ///
  /// In de, this message translates to:
  /// **'Wird geladen…'**
  String get dashboardLoading;

  /// No description provided for @dashboardCountsUnavailable.
  ///
  /// In de, this message translates to:
  /// **'Anzahl nicht verfügbar'**
  String get dashboardCountsUnavailable;

  /// No description provided for @dashboardDataCount.
  ///
  /// In de, this message translates to:
  /// **'{total} gesamt · {active} aktiv'**
  String dashboardDataCount(int total, int active);

  /// No description provided for @application.
  ///
  /// In de, this message translates to:
  /// **'Anschreiben'**
  String get application;

  /// No description provided for @letterHint.
  ///
  /// In de, this message translates to:
  /// **'Anschreiben hier eingeben oder einfügen. Name und Unterschrift werden automatisch ergänzt.'**
  String get letterHint;

  /// No description provided for @letterUnsaved.
  ///
  /// In de, this message translates to:
  /// **'Nicht gespeicherte Änderungen'**
  String get letterUnsaved;

  /// No description provided for @letterSaved.
  ///
  /// In de, this message translates to:
  /// **'Anschreiben gespeichert.'**
  String get letterSaved;

  /// No description provided for @letterLoadError.
  ///
  /// In de, this message translates to:
  /// **'Anschreiben oder Unterschrift konnte nicht geladen werden.'**
  String get letterLoadError;

  /// No description provided for @letterSaveError.
  ///
  /// In de, this message translates to:
  /// **'Speichern fehlgeschlagen. Bitte erneut versuchen.'**
  String get letterSaveError;

  /// No description provided for @letterOverflow.
  ///
  /// In de, this message translates to:
  /// **'Das Anschreiben umfasst mehrere A4-Seiten. Vorschau und PDF-Export enthalten den vollständigen Text.'**
  String get letterOverflow;

  /// No description provided for @signatureSettings.
  ///
  /// In de, this message translates to:
  /// **'Name und Unterschrift'**
  String get signatureSettings;

  /// No description provided for @signatureName.
  ///
  /// In de, this message translates to:
  /// **'Name unter dem Anschreiben'**
  String get signatureName;

  /// No description provided for @signatureHint.
  ///
  /// In de, this message translates to:
  /// **'Wird separat gespeichert und für jedes Anschreiben verwendet.'**
  String get signatureHint;

  /// No description provided for @signatureImport.
  ///
  /// In de, this message translates to:
  /// **'Unterschrift importieren'**
  String get signatureImport;

  /// No description provided for @signatureReplace.
  ///
  /// In de, this message translates to:
  /// **'Bild ersetzen'**
  String get signatureReplace;

  /// No description provided for @signatureRemove.
  ///
  /// In de, this message translates to:
  /// **'Bild entfernen'**
  String get signatureRemove;

  /// No description provided for @signatureThreshold.
  ///
  /// In de, this message translates to:
  /// **'Schwellenwert für die Hintergrundentfernung'**
  String get signatureThreshold;

  /// No description provided for @signatureError.
  ///
  /// In de, this message translates to:
  /// **'Keine lesbare Unterschrift. Bitte ein PNG- oder JPEG-Bild mit sichtbaren Linien wählen oder den Schwellenwert erhöhen.'**
  String get signatureError;

  /// No description provided for @signatureMissing.
  ///
  /// In de, this message translates to:
  /// **'Die Unterschrift konnte nicht geladen werden. Bitte ersetzen oder entfernen Sie das Bild.'**
  String get signatureMissing;

  /// No description provided for @signatureSaved.
  ///
  /// In de, this message translates to:
  /// **'Name und Unterschrift gespeichert.'**
  String get signatureSaved;

  /// No description provided for @designTemplate.
  ///
  /// In de, this message translates to:
  /// **'Dokumentvorlage'**
  String get designTemplate;

  /// No description provided for @designColor.
  ///
  /// In de, this message translates to:
  /// **'Dokumentfarbe'**
  String get designColor;

  /// No description provided for @designReset.
  ///
  /// In de, this message translates to:
  /// **'Farbpalette zurücksetzen'**
  String get designReset;

  /// No description provided for @designPrimary.
  ///
  /// In de, this message translates to:
  /// **'Primärfarbe'**
  String get designPrimary;

  /// No description provided for @designSecondary.
  ///
  /// In de, this message translates to:
  /// **'Sekundärfarbe'**
  String get designSecondary;

  /// No description provided for @designCoverText.
  ///
  /// In de, this message translates to:
  /// **'Deckblatttext'**
  String get designCoverText;

  /// No description provided for @designHeadingText.
  ///
  /// In de, this message translates to:
  /// **'Abschnittsüberschriften'**
  String get designHeadingText;

  /// No description provided for @designBodyText.
  ///
  /// In de, this message translates to:
  /// **'Fließtext'**
  String get designBodyText;

  /// No description provided for @designAutomatic.
  ///
  /// In de, this message translates to:
  /// **'Automatischer Kontrast'**
  String get designAutomatic;

  /// No description provided for @designContrastWarning.
  ///
  /// In de, this message translates to:
  /// **'Einige gewählte Textfarben haben einen geringen Kontrast zum Hintergrund. Speichern und Exportieren sind weiterhin möglich.'**
  String get designContrastWarning;

  /// No description provided for @designHex.
  ///
  /// In de, this message translates to:
  /// **'Hex-Farbe'**
  String get designHex;

  /// No description provided for @designHue.
  ///
  /// In de, this message translates to:
  /// **'Farbton'**
  String get designHue;

  /// No description provided for @designPreview.
  ///
  /// In de, this message translates to:
  /// **'Vorschau ohne Zeugnisse'**
  String get designPreview;

  /// No description provided for @designCover.
  ///
  /// In de, this message translates to:
  /// **'Deckblatt'**
  String get designCover;

  /// No description provided for @designNone.
  ///
  /// In de, this message translates to:
  /// **'Kein Deckblatt'**
  String get designNone;

  /// No description provided for @designGenerated.
  ///
  /// In de, this message translates to:
  /// **'Deckblatt der Vorlage'**
  String get designGenerated;

  /// No description provided for @designCustom.
  ///
  /// In de, this message translates to:
  /// **'Eigenes Deckblatt'**
  String get designCustom;

  /// No description provided for @designImport.
  ///
  /// In de, this message translates to:
  /// **'Datei auswählen'**
  String get designImport;

  /// No description provided for @designReplace.
  ///
  /// In de, this message translates to:
  /// **'Ersetzen'**
  String get designReplace;

  /// No description provided for @designRemove.
  ///
  /// In de, this message translates to:
  /// **'Entfernen'**
  String get designRemove;

  /// No description provided for @designTypes.
  ///
  /// In de, this message translates to:
  /// **'PNG, JPG, JPEG oder einseitiges PDF in A4 (Hochformat).'**
  String get designTypes;

  /// No description provided for @designBadFile.
  ///
  /// In de, this message translates to:
  /// **'Deckblatt nicht lesbar. Bitte eine gültige Datei auswählen.'**
  String get designBadFile;

  /// No description provided for @designPageCount.
  ///
  /// In de, this message translates to:
  /// **'Das PDF muss genau eine Seite enthalten.'**
  String get designPageCount;

  /// No description provided for @designPageSize.
  ///
  /// In de, this message translates to:
  /// **'Bitte ein PDF in A4-Hochformat wählen. Andere Formate können nicht verlustfrei angepasst werden.'**
  String get designPageSize;

  /// No description provided for @designSaved.
  ///
  /// In de, this message translates to:
  /// **'Design gespeichert.'**
  String get designSaved;

  /// No description provided for @designLoadError.
  ///
  /// In de, this message translates to:
  /// **'Design konnte nicht geladen werden.'**
  String get designLoadError;

  /// No description provided for @designSaveError.
  ///
  /// In de, this message translates to:
  /// **'Design konnte nicht gespeichert werden.'**
  String get designSaveError;

  /// No description provided for @designUnsaved.
  ///
  /// In de, this message translates to:
  /// **'Nicht gespeicherte Änderungen'**
  String get designUnsaved;

  /// No description provided for @designPick.
  ///
  /// In de, this message translates to:
  /// **'Farbe wählen'**
  String get designPick;

  /// No description provided for @designMissing.
  ///
  /// In de, this message translates to:
  /// **'Bitte ein Deckblatt auswählen.'**
  String get designMissing;

  /// No description provided for @design.
  ///
  /// In de, this message translates to:
  /// **'Design'**
  String get design;

  /// No description provided for @exportPdf.
  ///
  /// In de, this message translates to:
  /// **'PDF exportieren'**
  String get exportPdf;

  /// No description provided for @settings.
  ///
  /// In de, this message translates to:
  /// **'Einstellungen'**
  String get settings;

  /// No description provided for @save.
  ///
  /// In de, this message translates to:
  /// **'Speichern'**
  String get save;

  /// No description provided for @cancel.
  ///
  /// In de, this message translates to:
  /// **'Abbrechen'**
  String get cancel;

  /// No description provided for @add.
  ///
  /// In de, this message translates to:
  /// **'Hinzufügen'**
  String get add;

  /// No description provided for @edit.
  ///
  /// In de, this message translates to:
  /// **'Bearbeiten'**
  String get edit;

  /// No description provided for @delete.
  ///
  /// In de, this message translates to:
  /// **'Löschen'**
  String get delete;

  /// No description provided for @language.
  ///
  /// In de, this message translates to:
  /// **'Sprache'**
  String get language;

  /// No description provided for @savePdf.
  ///
  /// In de, this message translates to:
  /// **'PDF speichern'**
  String get savePdf;

  /// No description provided for @pdfSaved.
  ///
  /// In de, this message translates to:
  /// **'PDF erfolgreich gespeichert.'**
  String get pdfSaved;

  /// No description provided for @pdfSaveError.
  ///
  /// In de, this message translates to:
  /// **'Die PDF-Datei konnte nicht gespeichert werden.'**
  String get pdfSaveError;

  /// No description provided for @pdfLoadError.
  ///
  /// In de, this message translates to:
  /// **'Die PDF-Datei konnte nicht erstellt werden.'**
  String get pdfLoadError;

  /// No description provided for @pdfLoading.
  ///
  /// In de, this message translates to:
  /// **'PDF wird erstellt...'**
  String get pdfLoading;

  /// No description provided for @personalDetails.
  ///
  /// In de, this message translates to:
  /// **'Persönlich'**
  String get personalDetails;

  /// No description provided for @personalInformation.
  ///
  /// In de, this message translates to:
  /// **'Persönliche Daten'**
  String get personalInformation;

  /// No description provided for @workExperience.
  ///
  /// In de, this message translates to:
  /// **'Berufserfahrung'**
  String get workExperience;

  /// No description provided for @education.
  ///
  /// In de, this message translates to:
  /// **'Bildung'**
  String get education;

  /// No description provided for @skills.
  ///
  /// In de, this message translates to:
  /// **'Kenntnisse'**
  String get skills;

  /// No description provided for @languages.
  ///
  /// In de, this message translates to:
  /// **'Sprachen'**
  String get languages;

  /// No description provided for @projects.
  ///
  /// In de, this message translates to:
  /// **'Projekte'**
  String get projects;

  /// No description provided for @certificates.
  ///
  /// In de, this message translates to:
  /// **'Zeugnisse'**
  String get certificates;

  /// No description provided for @customSections.
  ///
  /// In de, this message translates to:
  /// **'Eigene Abschnitte'**
  String get customSections;

  /// No description provided for @contactDetails.
  ///
  /// In de, this message translates to:
  /// **'Kontaktdaten'**
  String get contactDetails;

  /// No description provided for @onlineProfiles.
  ///
  /// In de, this message translates to:
  /// **'Online-Profile'**
  String get onlineProfiles;

  /// No description provided for @profileSummary.
  ///
  /// In de, this message translates to:
  /// **'Kurzprofil'**
  String get profileSummary;

  /// No description provided for @comingSoon.
  ///
  /// In de, this message translates to:
  /// **'Dieser Bereich befindet sich in Entwicklung.'**
  String get comingSoon;

  /// No description provided for @firstName.
  ///
  /// In de, this message translates to:
  /// **'Vorname'**
  String get firstName;

  /// No description provided for @lastName.
  ///
  /// In de, this message translates to:
  /// **'Nachname'**
  String get lastName;

  /// No description provided for @jobTitle.
  ///
  /// In de, this message translates to:
  /// **'Berufsbezeichnung'**
  String get jobTitle;

  /// No description provided for @birthDate.
  ///
  /// In de, this message translates to:
  /// **'Geburtsdatum'**
  String get birthDate;

  /// No description provided for @street.
  ///
  /// In de, this message translates to:
  /// **'Straße und Hausnummer'**
  String get street;

  /// No description provided for @postalCode.
  ///
  /// In de, this message translates to:
  /// **'Postleitzahl'**
  String get postalCode;

  /// No description provided for @city.
  ///
  /// In de, this message translates to:
  /// **'Wohnort'**
  String get city;

  /// No description provided for @country.
  ///
  /// In de, this message translates to:
  /// **'Land'**
  String get country;

  /// No description provided for @phone.
  ///
  /// In de, this message translates to:
  /// **'Telefon'**
  String get phone;

  /// No description provided for @email.
  ///
  /// In de, this message translates to:
  /// **'E-Mail'**
  String get email;

  /// No description provided for @website.
  ///
  /// In de, this message translates to:
  /// **'Webseite'**
  String get website;

  /// No description provided for @linkedIn.
  ///
  /// In de, this message translates to:
  /// **'LinkedIn'**
  String get linkedIn;

  /// No description provided for @github.
  ///
  /// In de, this message translates to:
  /// **'GitHub'**
  String get github;

  /// No description provided for @profilePhoto.
  ///
  /// In de, this message translates to:
  /// **'Bewerbungsfoto'**
  String get profilePhoto;

  /// No description provided for @selectPhoto.
  ///
  /// In de, this message translates to:
  /// **'Foto auswählen'**
  String get selectPhoto;

  /// No description provided for @selectDate.
  ///
  /// In de, this message translates to:
  /// **'Datum auswählen'**
  String get selectDate;

  /// No description provided for @clearDate.
  ///
  /// In de, this message translates to:
  /// **'Datum entfernen'**
  String get clearDate;

  /// No description provided for @personalDataSaved.
  ///
  /// In de, this message translates to:
  /// **'Persönliche Daten erfolgreich gespeichert.'**
  String get personalDataSaved;

  /// No description provided for @personalDataSaveError.
  ///
  /// In de, this message translates to:
  /// **'Die persönlichen Daten konnten nicht gespeichert werden.'**
  String get personalDataSaveError;

  /// No description provided for @personalDataLoadError.
  ///
  /// In de, this message translates to:
  /// **'Die persönlichen Daten konnten nicht geladen werden.'**
  String get personalDataLoadError;

  /// No description provided for @saving.
  ///
  /// In de, this message translates to:
  /// **'Wird gespeichert...'**
  String get saving;

  /// No description provided for @retry.
  ///
  /// In de, this message translates to:
  /// **'Erneut versuchen'**
  String get retry;

  /// No description provided for @invalidEmail.
  ///
  /// In de, this message translates to:
  /// **'Bitte eine gültige E-Mail-Adresse eingeben.'**
  String get invalidEmail;

  /// No description provided for @invalidPhone.
  ///
  /// In de, this message translates to:
  /// **'Bitte eine gültige Telefonnummer eingeben.'**
  String get invalidPhone;

  /// No description provided for @invalidUrl.
  ///
  /// In de, this message translates to:
  /// **'Bitte einen gültigen Link eingeben.'**
  String get invalidUrl;

  /// No description provided for @validationError.
  ///
  /// In de, this message translates to:
  /// **'Bitte überprüfen Sie Ihre Eingaben.'**
  String get validationError;

  /// No description provided for @changePhoto.
  ///
  /// In de, this message translates to:
  /// **'Foto ändern'**
  String get changePhoto;

  /// No description provided for @removePhoto.
  ///
  /// In de, this message translates to:
  /// **'Foto entfernen'**
  String get removePhoto;

  /// No description provided for @photoLoadError.
  ///
  /// In de, this message translates to:
  /// **'Das Foto konnte nicht geladen werden.'**
  String get photoLoadError;

  /// No description provided for @photoSelectionError.
  ///
  /// In de, this message translates to:
  /// **'Das ausgewählte Bild konnte nicht geöffnet werden.'**
  String get photoSelectionError;

  /// No description provided for @photoTooLarge.
  ///
  /// In de, this message translates to:
  /// **'Das Bild darf maximal 20 MB groß sein.'**
  String get photoTooLarge;

  /// No description provided for @certificatesAdd.
  ///
  /// In de, this message translates to:
  /// **'Hinzufügen'**
  String get certificatesAdd;

  /// No description provided for @certificatesEdit.
  ///
  /// In de, this message translates to:
  /// **'Bearbeiten'**
  String get certificatesEdit;

  /// No description provided for @certificatesDelete.
  ///
  /// In de, this message translates to:
  /// **'Löschen'**
  String get certificatesDelete;

  /// No description provided for @certificatesActivate.
  ///
  /// In de, this message translates to:
  /// **'Aktivieren'**
  String get certificatesActivate;

  /// No description provided for @certificatesDeactivate.
  ///
  /// In de, this message translates to:
  /// **'Deaktivieren'**
  String get certificatesDeactivate;

  /// No description provided for @certificatesTotal.
  ///
  /// In de, this message translates to:
  /// **'Gesamt'**
  String get certificatesTotal;

  /// No description provided for @certificatesActive.
  ///
  /// In de, this message translates to:
  /// **'Aktiv'**
  String get certificatesActive;

  /// No description provided for @certificatesInactive.
  ///
  /// In de, this message translates to:
  /// **'Inaktiv'**
  String get certificatesInactive;

  /// No description provided for @certificatesEmpty.
  ///
  /// In de, this message translates to:
  /// **'Noch keine Zeugnisse vorhanden.'**
  String get certificatesEmpty;

  /// No description provided for @certificatesLoadError.
  ///
  /// In de, this message translates to:
  /// **'Die Zeugnisse konnten nicht geladen werden.'**
  String get certificatesLoadError;

  /// No description provided for @certificatesUnsavedChanges.
  ///
  /// In de, this message translates to:
  /// **'Nicht gespeicherte Änderungen'**
  String get certificatesUnsavedChanges;

  /// No description provided for @certificatesPageTitle.
  ///
  /// In de, this message translates to:
  /// **'Zeugnisse'**
  String get certificatesPageTitle;

  /// No description provided for @certificatesAddTitle.
  ///
  /// In de, this message translates to:
  /// **'Zeugnis hinzufügen'**
  String get certificatesAddTitle;

  /// No description provided for @certificatesEditTitle.
  ///
  /// In de, this message translates to:
  /// **'Zeugnis bearbeiten'**
  String get certificatesEditTitle;

  /// No description provided for @certificatesDeleteTitle.
  ///
  /// In de, this message translates to:
  /// **'Zeugnis löschen?'**
  String get certificatesDeleteTitle;

  /// No description provided for @certificatesDeleteMessage.
  ///
  /// In de, this message translates to:
  /// **'Möchten Sie „{name}“ wirklich löschen?'**
  String certificatesDeleteMessage(Object name);

  /// No description provided for @certificatesSaved.
  ///
  /// In de, this message translates to:
  /// **'Zeugnisse erfolgreich gespeichert.'**
  String get certificatesSaved;

  /// No description provided for @certificatesSaveError.
  ///
  /// In de, this message translates to:
  /// **'Die Zeugnisse konnten nicht gespeichert werden.'**
  String get certificatesSaveError;

  /// No description provided for @certificateTitle.
  ///
  /// In de, this message translates to:
  /// **'Titel'**
  String get certificateTitle;

  /// No description provided for @certificateIssuer.
  ///
  /// In de, this message translates to:
  /// **'Aussteller'**
  String get certificateIssuer;

  /// No description provided for @certificateDate.
  ///
  /// In de, this message translates to:
  /// **'Ausstellungsdatum'**
  String get certificateDate;

  /// No description provided for @certificateFile.
  ///
  /// In de, this message translates to:
  /// **'Datei auswählen (PDF, JPG, JPEG, PNG) *'**
  String get certificateFile;

  /// No description provided for @certificatePreview.
  ///
  /// In de, this message translates to:
  /// **'Vorschau'**
  String get certificatePreview;

  /// No description provided for @certificateError.
  ///
  /// In de, this message translates to:
  /// **'Datei fehlt oder ist nicht lesbar. Bitte eine gültige PDF-, JPEG- oder PNG-Datei auswählen.'**
  String get certificateError;

  /// No description provided for @customSectionsAdd.
  ///
  /// In de, this message translates to:
  /// **'Hinzufügen'**
  String get customSectionsAdd;

  /// No description provided for @customSectionsEdit.
  ///
  /// In de, this message translates to:
  /// **'Bearbeiten'**
  String get customSectionsEdit;

  /// No description provided for @customSectionsDelete.
  ///
  /// In de, this message translates to:
  /// **'Löschen'**
  String get customSectionsDelete;

  /// No description provided for @customSectionsActivate.
  ///
  /// In de, this message translates to:
  /// **'Aktivieren'**
  String get customSectionsActivate;

  /// No description provided for @customSectionsDeactivate.
  ///
  /// In de, this message translates to:
  /// **'Deaktivieren'**
  String get customSectionsDeactivate;

  /// No description provided for @customSectionsTotal.
  ///
  /// In de, this message translates to:
  /// **'Gesamt'**
  String get customSectionsTotal;

  /// No description provided for @customSectionsActive.
  ///
  /// In de, this message translates to:
  /// **'Aktiv'**
  String get customSectionsActive;

  /// No description provided for @customSectionsInactive.
  ///
  /// In de, this message translates to:
  /// **'Inaktiv'**
  String get customSectionsInactive;

  /// No description provided for @customSectionsEmpty.
  ///
  /// In de, this message translates to:
  /// **'Noch keine Abschnitte vorhanden.'**
  String get customSectionsEmpty;

  /// No description provided for @customSectionsLoadError.
  ///
  /// In de, this message translates to:
  /// **'Die Abschnitte konnten nicht geladen werden.'**
  String get customSectionsLoadError;

  /// No description provided for @customSectionsUnsavedChanges.
  ///
  /// In de, this message translates to:
  /// **'Nicht gespeicherte Änderungen'**
  String get customSectionsUnsavedChanges;

  /// No description provided for @customSectionsAddTitle.
  ///
  /// In de, this message translates to:
  /// **'Abschnitt hinzufügen'**
  String get customSectionsAddTitle;

  /// No description provided for @customSectionsEditTitle.
  ///
  /// In de, this message translates to:
  /// **'Abschnitt bearbeiten'**
  String get customSectionsEditTitle;

  /// No description provided for @customSectionsDeleteTitle.
  ///
  /// In de, this message translates to:
  /// **'Abschnitt löschen?'**
  String get customSectionsDeleteTitle;

  /// No description provided for @customSectionsDeleteMessage.
  ///
  /// In de, this message translates to:
  /// **'Möchten Sie „{name}“ wirklich löschen?'**
  String customSectionsDeleteMessage(Object name);

  /// No description provided for @customSectionsSaved.
  ///
  /// In de, this message translates to:
  /// **'Abschnitte erfolgreich gespeichert.'**
  String get customSectionsSaved;

  /// No description provided for @customSectionsSaveError.
  ///
  /// In de, this message translates to:
  /// **'Die Abschnitte konnten nicht gespeichert werden.'**
  String get customSectionsSaveError;

  /// No description provided for @customSectionTitle.
  ///
  /// In de, this message translates to:
  /// **'Titel'**
  String get customSectionTitle;

  /// No description provided for @customSectionTitleRequired.
  ///
  /// In de, this message translates to:
  /// **'Bitte einen Titel eingeben.'**
  String get customSectionTitleRequired;

  /// No description provided for @customSectionText.
  ///
  /// In de, this message translates to:
  /// **'Text'**
  String get customSectionText;

  /// No description provided for @skillsAdd.
  ///
  /// In de, this message translates to:
  /// **'Hinzufügen'**
  String get skillsAdd;

  /// No description provided for @skillsEdit.
  ///
  /// In de, this message translates to:
  /// **'Bearbeiten'**
  String get skillsEdit;

  /// No description provided for @skillsDelete.
  ///
  /// In de, this message translates to:
  /// **'Löschen'**
  String get skillsDelete;

  /// No description provided for @skillsActivate.
  ///
  /// In de, this message translates to:
  /// **'Aktivieren'**
  String get skillsActivate;

  /// No description provided for @skillsDeactivate.
  ///
  /// In de, this message translates to:
  /// **'Deaktivieren'**
  String get skillsDeactivate;

  /// No description provided for @skillsTotal.
  ///
  /// In de, this message translates to:
  /// **'Gesamt'**
  String get skillsTotal;

  /// No description provided for @skillsActive.
  ///
  /// In de, this message translates to:
  /// **'Aktiv'**
  String get skillsActive;

  /// No description provided for @skillsInactive.
  ///
  /// In de, this message translates to:
  /// **'Inaktiv'**
  String get skillsInactive;

  /// No description provided for @skillsEmpty.
  ///
  /// In de, this message translates to:
  /// **'Noch keine Kenntnisse vorhanden.'**
  String get skillsEmpty;

  /// No description provided for @skillsLoadError.
  ///
  /// In de, this message translates to:
  /// **'Die Kenntnisse konnten nicht geladen werden.'**
  String get skillsLoadError;

  /// No description provided for @skillsUnsavedChanges.
  ///
  /// In de, this message translates to:
  /// **'Nicht gespeicherte Änderungen'**
  String get skillsUnsavedChanges;

  /// No description provided for @skillsPageTitle.
  ///
  /// In de, this message translates to:
  /// **'Kenntnisse'**
  String get skillsPageTitle;

  /// No description provided for @skillsAddTitle.
  ///
  /// In de, this message translates to:
  /// **'Kenntnis hinzufügen'**
  String get skillsAddTitle;

  /// No description provided for @skillsEditTitle.
  ///
  /// In de, this message translates to:
  /// **'Kenntnis bearbeiten'**
  String get skillsEditTitle;

  /// No description provided for @skillName.
  ///
  /// In de, this message translates to:
  /// **'Bezeichnung'**
  String get skillName;

  /// No description provided for @skillNameRequired.
  ///
  /// In de, this message translates to:
  /// **'Bitte eine Bezeichnung eingeben.'**
  String get skillNameRequired;

  /// No description provided for @skillsDeleteTitle.
  ///
  /// In de, this message translates to:
  /// **'Kenntnis löschen?'**
  String get skillsDeleteTitle;

  /// No description provided for @skillsDeleteMessage.
  ///
  /// In de, this message translates to:
  /// **'Möchten Sie „{name}“ wirklich löschen?'**
  String skillsDeleteMessage(String name);

  /// No description provided for @dialogCancel.
  ///
  /// In de, this message translates to:
  /// **'Abbrechen'**
  String get dialogCancel;

  /// No description provided for @dialogApply.
  ///
  /// In de, this message translates to:
  /// **'Übernehmen'**
  String get dialogApply;

  /// No description provided for @dialogDelete.
  ///
  /// In de, this message translates to:
  /// **'Löschen'**
  String get dialogDelete;

  /// No description provided for @skillsSaved.
  ///
  /// In de, this message translates to:
  /// **'Kenntnisse erfolgreich gespeichert.'**
  String get skillsSaved;

  /// No description provided for @skillsSaveError.
  ///
  /// In de, this message translates to:
  /// **'Die Kenntnisse konnten nicht gespeichert werden.'**
  String get skillsSaveError;

  /// No description provided for @skillCategory.
  ///
  /// In de, this message translates to:
  /// **'Kategorie'**
  String get skillCategory;

  /// No description provided for @skillCategoryNone.
  ///
  /// In de, this message translates to:
  /// **'Ohne Kategorie'**
  String get skillCategoryNone;

  /// No description provided for @skillCategoryNew.
  ///
  /// In de, this message translates to:
  /// **'Neue Kategorie …'**
  String get skillCategoryNew;

  /// No description provided for @skillCategoryName.
  ///
  /// In de, this message translates to:
  /// **'Kategoriename'**
  String get skillCategoryName;

  /// No description provided for @skillCategoryNameRequired.
  ///
  /// In de, this message translates to:
  /// **'Bitte einen Kategorienamen eingeben.'**
  String get skillCategoryNameRequired;

  /// No description provided for @skillCategoryExists.
  ///
  /// In de, this message translates to:
  /// **'Diese Kategorie existiert bereits.'**
  String get skillCategoryExists;

  /// No description provided for @skillCategoryAdd.
  ///
  /// In de, this message translates to:
  /// **'Kategorie hinzufügen'**
  String get skillCategoryAdd;

  /// No description provided for @skillCategoryEdit.
  ///
  /// In de, this message translates to:
  /// **'Kategorie bearbeiten'**
  String get skillCategoryEdit;

  /// No description provided for @skillCategoryEditTitle.
  ///
  /// In de, this message translates to:
  /// **'Kategorie bearbeiten'**
  String get skillCategoryEditTitle;

  /// No description provided for @skillCategoryDelete.
  ///
  /// In de, this message translates to:
  /// **'Kategorie löschen'**
  String get skillCategoryDelete;

  /// No description provided for @skillCategoryDeleteTitle.
  ///
  /// In de, this message translates to:
  /// **'Kategorie löschen?'**
  String get skillCategoryDeleteTitle;

  /// No description provided for @skillCategoryDeleteMessage.
  ///
  /// In de, this message translates to:
  /// **'Möchten Sie die Kategorie „{name}“ löschen? Die enthaltenen Kenntnisse bleiben erhalten und erscheinen danach ohne Kategorie.'**
  String skillCategoryDeleteMessage(String name);

  /// No description provided for @skillCategoryEmpty.
  ///
  /// In de, this message translates to:
  /// **'Noch keine Kenntnisse in dieser Kategorie.'**
  String get skillCategoryEmpty;

  /// No description provided for @skillCategoryMoveUp.
  ///
  /// In de, this message translates to:
  /// **'Nach oben'**
  String get skillCategoryMoveUp;

  /// No description provided for @skillCategoryMoveDown.
  ///
  /// In de, this message translates to:
  /// **'Nach unten'**
  String get skillCategoryMoveDown;

  /// No description provided for @discardChanges.
  ///
  /// In de, this message translates to:
  /// **'Verwerfen'**
  String get discardChanges;

  /// No description provided for @discardChangesTitle.
  ///
  /// In de, this message translates to:
  /// **'Änderungen verwerfen?'**
  String get discardChangesTitle;

  /// No description provided for @discardChangesMessage.
  ///
  /// In de, this message translates to:
  /// **'Alle nicht gespeicherten Änderungen gehen verloren.'**
  String get discardChangesMessage;

  /// No description provided for @languagesAddTitle.
  ///
  /// In de, this message translates to:
  /// **'Sprache hinzufügen'**
  String get languagesAddTitle;

  /// No description provided for @languagesEditTitle.
  ///
  /// In de, this message translates to:
  /// **'Sprache bearbeiten'**
  String get languagesEditTitle;

  /// No description provided for @languageNameRequired.
  ///
  /// In de, this message translates to:
  /// **'Bitte eine Sprache eingeben.'**
  String get languageNameRequired;

  /// No description provided for @languageLevel.
  ///
  /// In de, this message translates to:
  /// **'Sprachniveau'**
  String get languageLevel;

  /// No description provided for @languageLevelRequired.
  ///
  /// In de, this message translates to:
  /// **'Bitte ein Sprachniveau auswählen.'**
  String get languageLevelRequired;

  /// No description provided for @languageLevelNative.
  ///
  /// In de, this message translates to:
  /// **'Muttersprache'**
  String get languageLevelNative;

  /// No description provided for @languagesTotal.
  ///
  /// In de, this message translates to:
  /// **'Gesamt'**
  String get languagesTotal;

  /// No description provided for @languagesActive.
  ///
  /// In de, this message translates to:
  /// **'Aktiv'**
  String get languagesActive;

  /// No description provided for @languagesInactive.
  ///
  /// In de, this message translates to:
  /// **'Inaktiv'**
  String get languagesInactive;

  /// No description provided for @languagesActivate.
  ///
  /// In de, this message translates to:
  /// **'Aktivieren'**
  String get languagesActivate;

  /// No description provided for @languagesDeactivate.
  ///
  /// In de, this message translates to:
  /// **'Deaktivieren'**
  String get languagesDeactivate;

  /// No description provided for @languagesDelete.
  ///
  /// In de, this message translates to:
  /// **'Löschen'**
  String get languagesDelete;

  /// No description provided for @languagesEmpty.
  ///
  /// In de, this message translates to:
  /// **'Noch keine Sprachen vorhanden.'**
  String get languagesEmpty;

  /// No description provided for @languagesPageTitle.
  ///
  /// In de, this message translates to:
  /// **'Sprachkenntnisse'**
  String get languagesPageTitle;

  /// No description provided for @languagesLoadError.
  ///
  /// In de, this message translates to:
  /// **'Die Sprachen konnten nicht geladen werden.'**
  String get languagesLoadError;

  /// No description provided for @languagesUnsavedChanges.
  ///
  /// In de, this message translates to:
  /// **'Nicht gespeicherte Änderungen'**
  String get languagesUnsavedChanges;

  /// No description provided for @languagesSaved.
  ///
  /// In de, this message translates to:
  /// **'Sprachen erfolgreich gespeichert.'**
  String get languagesSaved;

  /// No description provided for @languagesSaveError.
  ///
  /// In de, this message translates to:
  /// **'Die Sprachen konnten nicht gespeichert werden.'**
  String get languagesSaveError;

  /// No description provided for @languagesDeleteTitle.
  ///
  /// In de, this message translates to:
  /// **'Sprache löschen?'**
  String get languagesDeleteTitle;

  /// No description provided for @languagesDeleteMessage.
  ///
  /// In de, this message translates to:
  /// **'Möchten Sie „{name}“ wirklich löschen?'**
  String languagesDeleteMessage(String name);

  /// No description provided for @yearMonthPickerMonth.
  ///
  /// In de, this message translates to:
  /// **'Monat'**
  String get yearMonthPickerMonth;

  /// No description provided for @yearMonthPickerYear.
  ///
  /// In de, this message translates to:
  /// **'Jahr'**
  String get yearMonthPickerYear;

  /// No description provided for @yearMonthPickerMonthRequired.
  ///
  /// In de, this message translates to:
  /// **'Bitte einen Monat auswählen.'**
  String get yearMonthPickerMonthRequired;

  /// No description provided for @yearMonthPickerYearRequired.
  ///
  /// In de, this message translates to:
  /// **'Bitte ein Jahr auswählen.'**
  String get yearMonthPickerYearRequired;

  /// No description provided for @yearMonthPickerInvalidYear.
  ///
  /// In de, this message translates to:
  /// **'Bitte ein gültiges vierstelliges Jahr eingeben.'**
  String get yearMonthPickerInvalidYear;

  /// No description provided for @workExperienceAddTitle.
  ///
  /// In de, this message translates to:
  /// **'Berufserfahrung hinzufügen'**
  String get workExperienceAddTitle;

  /// No description provided for @workExperienceEditTitle.
  ///
  /// In de, this message translates to:
  /// **'Berufserfahrung bearbeiten'**
  String get workExperienceEditTitle;

  /// No description provided for @workExperienceJobTitle.
  ///
  /// In de, this message translates to:
  /// **'Berufsbezeichnung'**
  String get workExperienceJobTitle;

  /// No description provided for @workExperienceCompany.
  ///
  /// In de, this message translates to:
  /// **'Unternehmen'**
  String get workExperienceCompany;

  /// No description provided for @workExperienceLocation.
  ///
  /// In de, this message translates to:
  /// **'Standort'**
  String get workExperienceLocation;

  /// No description provided for @workExperienceStartDate.
  ///
  /// In de, this message translates to:
  /// **'Beginn'**
  String get workExperienceStartDate;

  /// No description provided for @workExperienceEndDate.
  ///
  /// In de, this message translates to:
  /// **'Ende'**
  String get workExperienceEndDate;

  /// No description provided for @workExperienceCurrent.
  ///
  /// In de, this message translates to:
  /// **'Derzeit beschäftigt'**
  String get workExperienceCurrent;

  /// No description provided for @workExperienceDescription.
  ///
  /// In de, this message translates to:
  /// **'Tätigkeitsbeschreibung'**
  String get workExperienceDescription;

  /// No description provided for @workExperienceJobTitleRequired.
  ///
  /// In de, this message translates to:
  /// **'Bitte eine Berufsbezeichnung eingeben.'**
  String get workExperienceJobTitleRequired;

  /// No description provided for @workExperienceCompanyRequired.
  ///
  /// In de, this message translates to:
  /// **'Bitte ein Unternehmen eingeben.'**
  String get workExperienceCompanyRequired;

  /// No description provided for @workExperienceInvalidDateRange.
  ///
  /// In de, this message translates to:
  /// **'Das Enddatum darf nicht vor dem Startdatum liegen.'**
  String get workExperienceInvalidDateRange;

  /// No description provided for @workExperienceTotal.
  ///
  /// In de, this message translates to:
  /// **'Gesamt'**
  String get workExperienceTotal;

  /// No description provided for @workExperienceActive.
  ///
  /// In de, this message translates to:
  /// **'Aktiv'**
  String get workExperienceActive;

  /// No description provided for @workExperienceInactive.
  ///
  /// In de, this message translates to:
  /// **'Inaktiv'**
  String get workExperienceInactive;

  /// No description provided for @workExperienceActivate.
  ///
  /// In de, this message translates to:
  /// **'Aktivieren'**
  String get workExperienceActivate;

  /// No description provided for @workExperienceDeactivate.
  ///
  /// In de, this message translates to:
  /// **'Deaktivieren'**
  String get workExperienceDeactivate;

  /// No description provided for @workExperienceDelete.
  ///
  /// In de, this message translates to:
  /// **'Löschen'**
  String get workExperienceDelete;

  /// No description provided for @workExperienceEmpty.
  ///
  /// In de, this message translates to:
  /// **'Noch keine Berufserfahrungen vorhanden.'**
  String get workExperienceEmpty;

  /// No description provided for @workExperiencePresent.
  ///
  /// In de, this message translates to:
  /// **'Heute'**
  String get workExperiencePresent;

  /// No description provided for @workExperienceLoadError.
  ///
  /// In de, this message translates to:
  /// **'Die Berufserfahrungen konnten nicht geladen werden.'**
  String get workExperienceLoadError;

  /// No description provided for @workExperienceUnsavedChanges.
  ///
  /// In de, this message translates to:
  /// **'Nicht gespeicherte Änderungen'**
  String get workExperienceUnsavedChanges;

  /// No description provided for @workExperienceSaved.
  ///
  /// In de, this message translates to:
  /// **'Berufserfahrungen erfolgreich gespeichert.'**
  String get workExperienceSaved;

  /// No description provided for @workExperienceSaveError.
  ///
  /// In de, this message translates to:
  /// **'Die Berufserfahrungen konnten nicht gespeichert werden.'**
  String get workExperienceSaveError;

  /// No description provided for @workExperienceDeleteTitle.
  ///
  /// In de, this message translates to:
  /// **'Berufserfahrung löschen?'**
  String get workExperienceDeleteTitle;

  /// No description provided for @workExperienceDeleteMessage.
  ///
  /// In de, this message translates to:
  /// **'Möchten Sie „{name}“ wirklich löschen?'**
  String workExperienceDeleteMessage(String name);

  /// No description provided for @educationAddTitle.
  ///
  /// In de, this message translates to:
  /// **'Ausbildung hinzufügen'**
  String get educationAddTitle;

  /// No description provided for @educationEditTitle.
  ///
  /// In de, this message translates to:
  /// **'Ausbildung bearbeiten'**
  String get educationEditTitle;

  /// No description provided for @educationEntryTitle.
  ///
  /// In de, this message translates to:
  /// **'Bezeichnung'**
  String get educationEntryTitle;

  /// No description provided for @educationInstitution.
  ///
  /// In de, this message translates to:
  /// **'Bildungseinrichtung'**
  String get educationInstitution;

  /// No description provided for @educationLocation.
  ///
  /// In de, this message translates to:
  /// **'Ort'**
  String get educationLocation;

  /// No description provided for @educationStartDate.
  ///
  /// In de, this message translates to:
  /// **'Beginn'**
  String get educationStartDate;

  /// No description provided for @educationEndDate.
  ///
  /// In de, this message translates to:
  /// **'Ende'**
  String get educationEndDate;

  /// No description provided for @educationOngoing.
  ///
  /// In de, this message translates to:
  /// **'Ausbildung läuft noch'**
  String get educationOngoing;

  /// No description provided for @educationDescription.
  ///
  /// In de, this message translates to:
  /// **'Beschreibung (optional)'**
  String get educationDescription;

  /// No description provided for @educationTitleRequired.
  ///
  /// In de, this message translates to:
  /// **'Bitte eine Bezeichnung eingeben.'**
  String get educationTitleRequired;

  /// No description provided for @educationInstitutionRequired.
  ///
  /// In de, this message translates to:
  /// **'Bitte eine Bildungseinrichtung eingeben.'**
  String get educationInstitutionRequired;

  /// No description provided for @educationInvalidDateRange.
  ///
  /// In de, this message translates to:
  /// **'Das Enddatum darf nicht vor dem Startdatum liegen.'**
  String get educationInvalidDateRange;

  /// No description provided for @educationTotal.
  ///
  /// In de, this message translates to:
  /// **'Gesamt'**
  String get educationTotal;

  /// No description provided for @educationActive.
  ///
  /// In de, this message translates to:
  /// **'Aktiv'**
  String get educationActive;

  /// No description provided for @educationInactive.
  ///
  /// In de, this message translates to:
  /// **'Inaktiv'**
  String get educationInactive;

  /// No description provided for @educationEmpty.
  ///
  /// In de, this message translates to:
  /// **'Noch keine Ausbildungseinträge vorhanden.'**
  String get educationEmpty;

  /// No description provided for @educationActivate.
  ///
  /// In de, this message translates to:
  /// **'Aktivieren'**
  String get educationActivate;

  /// No description provided for @educationDeactivate.
  ///
  /// In de, this message translates to:
  /// **'Deaktivieren'**
  String get educationDeactivate;

  /// No description provided for @educationEdit.
  ///
  /// In de, this message translates to:
  /// **'Bearbeiten'**
  String get educationEdit;

  /// No description provided for @educationDelete.
  ///
  /// In de, this message translates to:
  /// **'Löschen'**
  String get educationDelete;

  /// No description provided for @educationPresent.
  ///
  /// In de, this message translates to:
  /// **'Heute'**
  String get educationPresent;

  /// No description provided for @educationPageTitle.
  ///
  /// In de, this message translates to:
  /// **'Ausbildung & Weiterbildung'**
  String get educationPageTitle;

  /// No description provided for @educationLoadError.
  ///
  /// In de, this message translates to:
  /// **'Die Ausbildungsdaten konnten nicht geladen werden.'**
  String get educationLoadError;

  /// No description provided for @educationUnsavedChanges.
  ///
  /// In de, this message translates to:
  /// **'Nicht gespeicherte Änderungen'**
  String get educationUnsavedChanges;

  /// No description provided for @educationSaved.
  ///
  /// In de, this message translates to:
  /// **'Ausbildungsdaten erfolgreich gespeichert.'**
  String get educationSaved;

  /// No description provided for @educationSaveError.
  ///
  /// In de, this message translates to:
  /// **'Die Ausbildungsdaten konnten nicht gespeichert werden.'**
  String get educationSaveError;

  /// No description provided for @educationDeleteTitle.
  ///
  /// In de, this message translates to:
  /// **'Ausbildung löschen?'**
  String get educationDeleteTitle;

  /// No description provided for @educationDeleteMessage.
  ///
  /// In de, this message translates to:
  /// **'Möchten Sie „{name}“ wirklich löschen?'**
  String educationDeleteMessage(String name);

  /// No description provided for @educationDiscardTitle.
  ///
  /// In de, this message translates to:
  /// **'Änderungen verwerfen?'**
  String get educationDiscardTitle;

  /// No description provided for @educationDiscardConfirm.
  ///
  /// In de, this message translates to:
  /// **'Verwerfen'**
  String get educationDiscardConfirm;

  /// No description provided for @educationRetry.
  ///
  /// In de, this message translates to:
  /// **'Erneut versuchen'**
  String get educationRetry;

  /// No description provided for @projectImageDialogTitle.
  ///
  /// In de, this message translates to:
  /// **'Projektbild anpassen'**
  String get projectImageDialogTitle;

  /// No description provided for @projectImageLandscape.
  ///
  /// In de, this message translates to:
  /// **'Querformat'**
  String get projectImageLandscape;

  /// No description provided for @projectImagePortrait.
  ///
  /// In de, this message translates to:
  /// **'Hochformat'**
  String get projectImagePortrait;

  /// No description provided for @projectImageSquare.
  ///
  /// In de, this message translates to:
  /// **'Quadratisch'**
  String get projectImageSquare;

  /// No description provided for @projectImageCropHint.
  ///
  /// In de, this message translates to:
  /// **'Das Bild wird mittig zugeschnitten.'**
  String get projectImageCropHint;

  /// No description provided for @projectImageProcessError.
  ///
  /// In de, this message translates to:
  /// **'Das Bild konnte nicht verarbeitet werden.'**
  String get projectImageProcessError;

  /// No description provided for @projectsAddTitle.
  ///
  /// In de, this message translates to:
  /// **'Projekt hinzufügen'**
  String get projectsAddTitle;

  /// No description provided for @projectsEditTitle.
  ///
  /// In de, this message translates to:
  /// **'Projekt bearbeiten'**
  String get projectsEditTitle;

  /// No description provided for @projectName.
  ///
  /// In de, this message translates to:
  /// **'Projektname'**
  String get projectName;

  /// No description provided for @projectNameRequired.
  ///
  /// In de, this message translates to:
  /// **'Bitte einen Projektnamen eingeben.'**
  String get projectNameRequired;

  /// No description provided for @projectDescription.
  ///
  /// In de, this message translates to:
  /// **'Beschreibung'**
  String get projectDescription;

  /// No description provided for @projectTechnologies.
  ///
  /// In de, this message translates to:
  /// **'Technologien'**
  String get projectTechnologies;

  /// No description provided for @projectUrl.
  ///
  /// In de, this message translates to:
  /// **'Projektlink'**
  String get projectUrl;

  /// No description provided for @projectImage.
  ///
  /// In de, this message translates to:
  /// **'Projektbild'**
  String get projectImage;

  /// No description provided for @projectImageEmpty.
  ///
  /// In de, this message translates to:
  /// **'Kein Projektbild vorhanden.'**
  String get projectImageEmpty;

  /// No description provided for @projectImageChoose.
  ///
  /// In de, this message translates to:
  /// **'Bild auswählen'**
  String get projectImageChoose;

  /// No description provided for @projectImageReplace.
  ///
  /// In de, this message translates to:
  /// **'Bild ersetzen'**
  String get projectImageReplace;

  /// No description provided for @projectImageRemove.
  ///
  /// In de, this message translates to:
  /// **'Bild entfernen'**
  String get projectImageRemove;

  /// No description provided for @projectImagePickError.
  ///
  /// In de, this message translates to:
  /// **'Das Bild konnte nicht geöffnet werden.'**
  String get projectImagePickError;

  /// No description provided for @projectImageUnavailable.
  ///
  /// In de, this message translates to:
  /// **'Die Bildvorschau ist nicht verfügbar.'**
  String get projectImageUnavailable;

  /// No description provided for @projectsEmpty.
  ///
  /// In de, this message translates to:
  /// **'Noch keine Projekte vorhanden.'**
  String get projectsEmpty;

  /// No description provided for @projectsActivate.
  ///
  /// In de, this message translates to:
  /// **'Aktivieren'**
  String get projectsActivate;

  /// No description provided for @projectsDeactivate.
  ///
  /// In de, this message translates to:
  /// **'Deaktivieren'**
  String get projectsDeactivate;

  /// No description provided for @projectsEdit.
  ///
  /// In de, this message translates to:
  /// **'Bearbeiten'**
  String get projectsEdit;

  /// No description provided for @projectsDelete.
  ///
  /// In de, this message translates to:
  /// **'Löschen'**
  String get projectsDelete;

  /// No description provided for @projectsPageTitle.
  ///
  /// In de, this message translates to:
  /// **'Projekte'**
  String get projectsPageTitle;

  /// No description provided for @projectsTotal.
  ///
  /// In de, this message translates to:
  /// **'Gesamt'**
  String get projectsTotal;

  /// No description provided for @projectsActive.
  ///
  /// In de, this message translates to:
  /// **'Aktiv'**
  String get projectsActive;

  /// No description provided for @projectsInactive.
  ///
  /// In de, this message translates to:
  /// **'Inaktiv'**
  String get projectsInactive;

  /// No description provided for @projectsUnsavedChanges.
  ///
  /// In de, this message translates to:
  /// **'Nicht gespeicherte Änderungen'**
  String get projectsUnsavedChanges;

  /// No description provided for @projectsLoadError.
  ///
  /// In de, this message translates to:
  /// **'Die Projekte konnten nicht geladen werden.'**
  String get projectsLoadError;

  /// No description provided for @projectsRetry.
  ///
  /// In de, this message translates to:
  /// **'Erneut versuchen'**
  String get projectsRetry;

  /// No description provided for @projectsSaved.
  ///
  /// In de, this message translates to:
  /// **'Projekte erfolgreich gespeichert.'**
  String get projectsSaved;

  /// No description provided for @projectsSaveError.
  ///
  /// In de, this message translates to:
  /// **'Die Projekte konnten nicht gespeichert werden.'**
  String get projectsSaveError;

  /// No description provided for @projectsUpdateError.
  ///
  /// In de, this message translates to:
  /// **'Das Projekt konnte nicht übernommen werden.'**
  String get projectsUpdateError;

  /// No description provided for @projectsDeleteTitle.
  ///
  /// In de, this message translates to:
  /// **'Projekt löschen?'**
  String get projectsDeleteTitle;

  /// No description provided for @projectsDeleteMessage.
  ///
  /// In de, this message translates to:
  /// **'Möchten Sie „{name}“ wirklich löschen?'**
  String projectsDeleteMessage(String name);

  /// No description provided for @projectsDiscardTitle.
  ///
  /// In de, this message translates to:
  /// **'Änderungen verwerfen?'**
  String get projectsDiscardTitle;

  /// No description provided for @projectsDiscardConfirm.
  ///
  /// In de, this message translates to:
  /// **'Verwerfen'**
  String get projectsDiscardConfirm;

  /// No description provided for @settingsGeneral.
  ///
  /// In de, this message translates to:
  /// **'Allgemein'**
  String get settingsGeneral;

  /// No description provided for @settingsLanguage.
  ///
  /// In de, this message translates to:
  /// **'Sprache'**
  String get settingsLanguage;

  /// No description provided for @settingsExportDirectory.
  ///
  /// In de, this message translates to:
  /// **'Standardordner für PDF-Exporte'**
  String get settingsExportDirectory;

  /// No description provided for @settingsSystemDefault.
  ///
  /// In de, this message translates to:
  /// **'Systemstandard verwenden'**
  String get settingsSystemDefault;

  /// No description provided for @settingsChooseDirectory.
  ///
  /// In de, this message translates to:
  /// **'Ordner auswählen'**
  String get settingsChooseDirectory;

  /// No description provided for @settingsResetDirectory.
  ///
  /// In de, this message translates to:
  /// **'Ordner zurücksetzen'**
  String get settingsResetDirectory;

  /// No description provided for @settingsDirectoryUnavailable.
  ///
  /// In de, this message translates to:
  /// **'Der Ordner ist nicht verfügbar.'**
  String get settingsDirectoryUnavailable;

  /// No description provided for @settingsSaveError.
  ///
  /// In de, this message translates to:
  /// **'Die Einstellungen konnten nicht gespeichert werden.'**
  String get settingsSaveError;

  /// No description provided for @settingsBackupRestore.
  ///
  /// In de, this message translates to:
  /// **'Sicherung und Wiederherstellung'**
  String get settingsBackupRestore;

  /// No description provided for @settingsBackupPrivacy.
  ///
  /// In de, this message translates to:
  /// **'Die ZIP-Sicherung ist unverschlüsselt und enthält personenbezogene Daten. Bewahren Sie sie an einem sicheren Ort auf.'**
  String get settingsBackupPrivacy;

  /// No description provided for @settingsLastBackup.
  ///
  /// In de, this message translates to:
  /// **'Letzte erfolgreiche Sicherung: {value}'**
  String settingsLastBackup(String value);

  /// No description provided for @settingsNoBackup.
  ///
  /// In de, this message translates to:
  /// **'Noch keine'**
  String get settingsNoBackup;

  /// No description provided for @settingsCreateBackup.
  ///
  /// In de, this message translates to:
  /// **'Sicherung erstellen'**
  String get settingsCreateBackup;

  /// No description provided for @settingsRestore.
  ///
  /// In de, this message translates to:
  /// **'Wiederherstellen'**
  String get settingsRestore;

  /// No description provided for @settingsBackupCreated.
  ///
  /// In de, this message translates to:
  /// **'Die Sicherung wurde erstellt.'**
  String get settingsBackupCreated;

  /// No description provided for @settingsBackupTimestampError.
  ///
  /// In de, this message translates to:
  /// **'Die Sicherung wurde erstellt. Der Zeitpunkt konnte nicht gespeichert werden.'**
  String get settingsBackupTimestampError;

  /// No description provided for @settingsBackupError.
  ///
  /// In de, this message translates to:
  /// **'Die Sicherung konnte nicht erstellt werden. Prüfen Sie die gespeicherten Dateien und den Zielordner.'**
  String get settingsBackupError;

  /// No description provided for @settingsPendingChanges.
  ///
  /// In de, this message translates to:
  /// **'Speichern oder verwerfen Sie offene Änderungen, und versuchen Sie es erneut.'**
  String get settingsPendingChanges;

  /// No description provided for @settingsInvalidBackup.
  ///
  /// In de, this message translates to:
  /// **'Die Sicherung ist beschädigt, unsicher oder mit dieser Version nicht kompatibel.'**
  String get settingsInvalidBackup;

  /// No description provided for @settingsRestoreConfirmTitle.
  ///
  /// In de, this message translates to:
  /// **'Gespeicherte Daten ersetzen?'**
  String get settingsRestoreConfirmTitle;

  /// No description provided for @settingsRestoreConfirmText.
  ///
  /// In de, this message translates to:
  /// **'Die Wiederherstellung ersetzt alle gespeicherten Bewerbungsdaten, Dateien und Einstellungen. Zuvor wird automatisch eine lokale Sicherheitssicherung erstellt.'**
  String get settingsRestoreConfirmText;

  /// No description provided for @settingsRestoreError.
  ///
  /// In de, this message translates to:
  /// **'Die Wiederherstellung konnte nicht abgeschlossen werden.'**
  String get settingsRestoreError;

  /// No description provided for @settingsRestored.
  ///
  /// In de, this message translates to:
  /// **'Sicherung wiederhergestellt'**
  String get settingsRestored;

  /// No description provided for @settingsSafetyLocation.
  ///
  /// In de, this message translates to:
  /// **'Die Sicherung Ihrer vorherigen Daten liegt hier:'**
  String get settingsSafetyLocation;

  /// No description provided for @settingsAbout.
  ///
  /// In de, this message translates to:
  /// **'Über die Anwendung'**
  String get settingsAbout;

  /// No description provided for @settingsVersion.
  ///
  /// In de, this message translates to:
  /// **'Version {value}'**
  String settingsVersion(String value);

  /// No description provided for @settingsDeveloper.
  ///
  /// In de, this message translates to:
  /// **'Entwickler: Housni Zalam'**
  String get settingsDeveloper;

  /// No description provided for @settingsRepository.
  ///
  /// In de, this message translates to:
  /// **'GitHub-Repository'**
  String get settingsRepository;

  /// No description provided for @settingsLinkError.
  ///
  /// In de, this message translates to:
  /// **'Das GitHub-Repository konnte nicht geöffnet werden.'**
  String get settingsLinkError;

  /// No description provided for @settingsPersonalDraft.
  ///
  /// In de, this message translates to:
  /// **'Ihre persönlichen Daten enthalten ungespeicherte Änderungen. Möchten Sie sie verwerfen, um die Einstellungen zu öffnen?'**
  String get settingsPersonalDraft;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['de', 'en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'de':
      return AppLocalizationsDe();
    case 'en':
      return AppLocalizationsEn();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
