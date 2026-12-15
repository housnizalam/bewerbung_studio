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

  /// No description provided for @application.
  ///
  /// In de, this message translates to:
  /// **'Bewerbung'**
  String get application;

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
  /// **'Zertifikate'**
  String get certificates;

  /// No description provided for @customSections.
  ///
  /// In de, this message translates to:
  /// **'Weitere'**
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
