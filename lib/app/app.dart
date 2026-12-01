import 'package:flutter/material.dart';

import '../core/theme/app_theme.dart';
import '../l10n/app_localizations.dart';
import 'app_shell.dart';

// ==================================================
// SECTION: Root Application
// ==================================================

class BewerbungStudioApp extends StatelessWidget {
  const BewerbungStudioApp({super.key});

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

      locale: const Locale('de'),

      // ==================================================
      // SECTION: Home
      // ==================================================
      home: const AppShell(),
    );
  }
}
