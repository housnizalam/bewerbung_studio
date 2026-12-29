import 'package:flutter/material.dart';

import '../core/theme/app_theme.dart';
import '../features/settings/models/app_settings.dart';
import '../features/settings/repositories/settings_repository.dart';
import '../l10n/app_localizations.dart';
import 'app_shell.dart';

// ==================================================
// SECTION: Root Application
// ==================================================

class BewerbungStudioApp extends StatefulWidget {
  final AppSettings initialSettings;
  final SettingsRepository? settingsRepository;

  const BewerbungStudioApp({
    super.key,
    this.initialSettings = const AppSettings(),
    this.settingsRepository,
  });

  @override
  State<BewerbungStudioApp> createState() => _BewerbungStudioAppState();
}

class _BewerbungStudioAppState extends State<BewerbungStudioApp> {
  late AppSettings _settings;

  Future<void> _pendingSave = Future<void>.value();

  Future<void> _updateSettings(AppSettings settings) async {
    await _pendingSave;
    final repository = widget.settingsRepository;
    if (repository == null) {
      throw StateError('Settings storage is unavailable.');
    }
    await repository.save(settings);
    _applySettings(settings);
  }

  void _applySettings(AppSettings settings) {
    if (mounted) setState(() => _settings = settings);
  }

  // ==================================================
  // SECTION: Lifecycle
  // ==================================================

  @override
  void initState() {
    super.initState();
    _settings = widget.initialSettings;
  }

  // ==================================================
  // SECTION: Application Locale State
  // ==================================================

  Locale get _currentLocale => Locale(_settings.languageCode);

  void _changeLocale(Locale locale) {
    if (_currentLocale == locale) return;

    final updatedSettings = _settings.copyWith(
      languageCode: locale.languageCode,
    );

    setState(() {
      _settings = updatedSettings;
    });

    _saveSettings(updatedSettings);
  }

  // ==================================================
  // SECTION: Settings Persistence
  // ==================================================

  void _saveSettings(AppSettings settings) {
    final repository = widget.settingsRepository;

    if (repository == null) return;

    // Serialize writes to prevent overlapping saves.
    _pendingSave = _pendingSave.then((_) async {
      try {
        await repository.save(settings);
      } catch (error) {
        debugPrint('Failed to save settings: $error');
      }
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
        settings: _settings,
        saveSettings: _updateSettings,
        flushSettings: () => _pendingSave,
        onRestored: _applySettings,
      ),
    );
  }
}
