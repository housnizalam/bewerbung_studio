import '../../../l10n/app_localizations.dart';
import '../models/language_level.dart';

// ==================================================
// SECTION: Localized Language Level Labels
// ==================================================

extension LanguageLevelLabels on LanguageLevel {
  String label(AppLocalizations l10n) {
    return switch (this) {
      LanguageLevel.a1 => 'A1',
      LanguageLevel.a2 => 'A2',
      LanguageLevel.b1 => 'B1',
      LanguageLevel.b2 => 'B2',
      LanguageLevel.c1 => 'C1',
      LanguageLevel.c2 => 'C2',
      LanguageLevel.native => l10n.languageLevelNative,
    };
  }
}
