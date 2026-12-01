import 'package:flutter/material.dart';

import '../core/theme/app_theme.dart';
import '../l10n/app_localizations.dart';
import 'app_shell.dart';

// ==================================================
// SECTION: Root Application
// ==================================================

class BewerbungStudioApp extends StatefulWidget {
  const BewerbungStudioApp({super.key});

  @override
  State<BewerbungStudioApp> createState() => _BewerbungStudioAppState();
}

class _BewerbungStudioAppState extends State<BewerbungStudioApp> {
  // ==================================================
  // SECTION: Application Locale State
  // ==================================================

  Locale _currentLocale = const Locale('de');

  void _changeLocale(Locale locale) {
    if (_currentLocale == locale) {
      return;
    }

    setState(() {
      _currentLocale = locale;
    });
  }

  // ==================================================
  // SECTION: Material Application
  // ==================================================

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,

      onGenerateTitle: (context) => AppLocalizations.of(context)!.appTitle,

      // ==================================================
      // SECTION: Application Theme
      // ==================================================
      theme: AppTheme.light,

      // ==================================================
      // SECTION: Localization
      // ==================================================
      localizationsDelegates: AppLocalizations.localizationsDelegates,

      supportedLocales: AppLocalizations.supportedLocales,

      locale: _currentLocale,

      // ==================================================
      // SECTION: Home
      // ==================================================
      home: AppShell(
        currentLocale: _currentLocale,
        onLocaleChanged: _changeLocale,
      ),
    );
  }
}
