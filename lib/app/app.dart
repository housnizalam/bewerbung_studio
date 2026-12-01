import 'package:flutter/material.dart';

import '../core/theme/app_theme.dart';
import '../l10n/app_localizations.dart';

// ==================================================
// SECTION: Root Application
// ==================================================

class BewerbungStudioApp extends StatelessWidget {
  const BewerbungStudioApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      // Application Configuration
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
      home: const _FoundationPage(),
    );
  }
}

// ==================================================
// SECTION: Foundation Preview
// ==================================================

class _FoundationPage extends StatelessWidget {
  const _FoundationPage();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);

    return Scaffold(
      body: Center(
        child: Text(l10n.appTitle, style: theme.textTheme.headlineLarge),
      ),
    );
  }
}
