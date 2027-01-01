import 'dart:io';

import 'package:file_selector/file_selector.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/providers/storage_providers.dart';
import '../../../core/storage/usable_directory.dart';
import '../../../core/theme/app_dimensions.dart';
import '../../../l10n/app_localizations.dart';
import '../../../shared/widgets/app_brand_icon.dart';
import '../../../shared/widgets/app_form_section.dart';
import '../models/app_settings.dart';
import '../providers/pending_changes.dart';
import '../services/backup_service.dart';

class SettingsPage extends ConsumerStatefulWidget {
  final AppSettings settings;
  final ValueChanged<Locale> onLocaleChanged;
  final Future<void> Function(AppSettings) saveSettings;
  final Future<void> Function() flushSettings;
  final ValueChanged<AppSettings> onRestored;
  final ValueChanged<bool> onBusyChanged;

  const SettingsPage({
    super.key,
    required this.settings,
    required this.onLocaleChanged,
    required this.saveSettings,
    required this.flushSettings,
    required this.onRestored,
    required this.onBusyChanged,
  });

  @override
  ConsumerState<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends ConsumerState<SettingsPage> {
  static const _zipType = XTypeGroup(label: 'ZIP', extensions: ['zip']);
  static final _repository = Uri.https(
    'github.com',
    '/housnizalam/bewerbung_studio',
  );

  late final _packageInfo = PackageInfo.fromPlatform();
  bool _busy = false;

  AppLocalizations get _l10n => AppLocalizations.of(context)!;
  BackupService get _backup => BackupService(ref.read(storagePathsProvider));

  void _message(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _run(Future<void> Function() operation, String failure) async {
    if (_busy) return;
    setState(() => _busy = true);
    widget.onBusyChanged(true);
    try {
      await operation();
    } catch (_) {
      _message(failure);
    } finally {
      if (mounted) {
        setState(() => _busy = false);
        widget.onBusyChanged(false);
      }
    }
  }

  Future<void> _chooseDirectory() => _run(() async {
    final path = await getDirectoryPath(
      initialDirectory: await usableDirectory(
        widget.settings.pdfExportDirectory,
      ),
    );
    if (!mounted || path == null) return;
    if (await usableDirectory(path) == null) {
      _message(_l10n.settingsDirectoryUnavailable);
      return;
    }
    await widget.saveSettings(
      widget.settings.copyWith(pdfExportDirectory: path),
    );
  }, _l10n.settingsSaveError);

  Future<void> _resetDirectory() => _run(
    () => widget.saveSettings(
      widget.settings.copyWith(resetExportDirectory: true),
    ),
    _l10n.settingsSaveError,
  );

  Future<void> _createBackup() => _run(() async {
    final now = DateTime.now();
    final selected = await getSaveLocation(
      suggestedName: BackupService.filename(now),
      acceptedTypeGroups: [_zipType],
    );
    if (!mounted || selected == null) return;
    if (hasPendingEditorChanges(ref, includeDrafts: false)) {
      _message(_l10n.settingsPendingChanges);
      return;
    }
    final path = selected.path;
    await widget.flushSettings();
    await _backup.create(
      File(path.toLowerCase().endsWith('.zip') ? path : '$path.zip'),
      now,
    );
    if (!mounted) return;
    try {
      await widget.saveSettings(widget.settings.copyWith(lastBackupAt: now));
      _message(_l10n.settingsBackupCreated);
    } catch (_) {
      _message(_l10n.settingsBackupTimestampError);
    }
  }, _l10n.settingsBackupError);

  Future<void> _restore() => _run(() async {
    if (hasPendingEditorChanges(ref)) {
      _message(_l10n.settingsPendingChanges);
      return;
    }
    final selection = await openFile(acceptedTypeGroups: [_zipType]);
    if (selection == null || !mounted) return;

    final service = _backup;
    late PreparedBackup backup;
    try {
      backup = await service.prepare(File(selection.path));
    } catch (_) {
      _message(_l10n.settingsInvalidBackup);
      return;
    }
    if (!mounted) return;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(_l10n.settingsRestoreConfirmTitle),
        content: Text(_l10n.settingsRestoreConfirmText),
        actions: [
          TextButton(
            autofocus: true,
            onPressed: () => Navigator.pop(context, false),
            child: Text(_l10n.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(_l10n.settingsRestore),
          ),
        ],
      ),
    );
    if (!mounted || confirmed != true) return;
    if (hasPendingEditorChanges(ref)) {
      _message(_l10n.settingsPendingChanges);
      return;
    }

    await widget.flushSettings();
    final safety = await service.restore(backup);
    if (!mounted) return;
    ref.invalidate(profileStorageProvider);
    ref.invalidate(applicationStorageProvider);
    widget.onRestored(backup.settings);
    await showDialog<void>(
      context: context,
      builder: (context) {
        final l10n = AppLocalizations.of(context)!;
        return AlertDialog(
          title: Text(l10n.settingsRestored),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(l10n.settingsSafetyLocation),
              const SizedBox(height: AppDimensions.spacingSm),
              SelectableText(safety.path),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('OK'),
            ),
          ],
        );
      },
    );
  }, _l10n.settingsRestoreError);

  @override
  Widget build(BuildContext context) {
    final l10n = _l10n;
    final timestamp = widget.settings.lastBackupAt?.toLocal();
    final material = MaterialLocalizations.of(context);
    return ListView(
      padding: const EdgeInsets.all(AppDimensions.spacingLg),
      children: [
        AppFormSection(
          title: l10n.settingsGeneral,
          icon: Icons.tune,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              DropdownButtonFormField<String>(
                key: ValueKey(widget.settings.languageCode),
                initialValue: widget.settings.languageCode,
                decoration: InputDecoration(labelText: l10n.settingsLanguage),
                items: const [
                  DropdownMenuItem(value: 'de', child: Text('Deutsch')),
                  DropdownMenuItem(value: 'en', child: Text('English')),
                ],
                onChanged: _busy
                    ? null
                    : (code) {
                        if (code != null) widget.onLocaleChanged(Locale(code));
                      },
              ),
              const SizedBox(height: AppDimensions.spacingLg),
              Text(
                l10n.settingsExportDirectory,
                style: Theme.of(context).textTheme.titleSmall,
              ),
              const SizedBox(height: AppDimensions.spacingSm),
              SelectableText(
                widget.settings.pdfExportDirectory ??
                    l10n.settingsSystemDefault,
              ),
              const SizedBox(height: AppDimensions.spacingMd),
              Wrap(
                spacing: AppDimensions.spacingSm,
                runSpacing: AppDimensions.spacingSm,
                children: [
                  OutlinedButton.icon(
                    onPressed: _busy ? null : _chooseDirectory,
                    icon: const Icon(Icons.folder_open_outlined),
                    label: Text(l10n.settingsChooseDirectory),
                  ),
                  if (widget.settings.pdfExportDirectory != null)
                    TextButton(
                      onPressed: _busy ? null : _resetDirectory,
                      child: Text(l10n.settingsResetDirectory),
                    ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: AppDimensions.spacingLg),
        AppFormSection(
          title: l10n.settingsBackupRestore,
          icon: Icons.backup_outlined,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(l10n.settingsBackupPrivacy),
              const SizedBox(height: AppDimensions.spacingSm),
              Text(
                l10n.settingsLastBackup(
                  timestamp == null
                      ? l10n.settingsNoBackup
                      : '${material.formatCompactDate(timestamp)} ${material.formatTimeOfDay(TimeOfDay.fromDateTime(timestamp))}',
                ),
              ),
              const SizedBox(height: AppDimensions.spacingMd),
              Wrap(
                spacing: AppDimensions.spacingSm,
                runSpacing: AppDimensions.spacingSm,
                children: [
                  FilledButton.icon(
                    onPressed: _busy ? null : _createBackup,
                    icon: const Icon(Icons.archive_outlined),
                    label: Text(l10n.settingsCreateBackup),
                  ),
                  OutlinedButton.icon(
                    onPressed: _busy ? null : _restore,
                    icon: const Icon(Icons.restore),
                    label: Text(l10n.settingsRestore),
                  ),
                ],
              ),
              if (_busy) ...[
                const SizedBox(height: AppDimensions.spacingMd),
                const LinearProgressIndicator(),
              ],
            ],
          ),
        ),
        const SizedBox(height: AppDimensions.spacingLg),
        AppFormSection(
          title: l10n.settingsAbout,
          icon: Icons.info_outline,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const AppBrandIcon(size: 48),
                  const SizedBox(width: AppDimensions.spacingMd),
                  Expanded(
                    child: Text(
                      l10n.appTitle,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppDimensions.spacingSm),
              FutureBuilder<PackageInfo>(
                future: _packageInfo,
                builder: (context, snapshot) {
                  final version = snapshot.data?.version;
                  return version == null
                      ? const SizedBox.shrink()
                      : Text(l10n.settingsVersion(version));
                },
              ),
              Text(l10n.settingsDeveloper),
              const Text('© 2027 Housni Zalam'),
              TextButton.icon(
                onPressed: _busy
                    ? null
                    : () => _run(() async {
                        if (!await launchUrl(
                          _repository,
                          mode: LaunchMode.externalApplication,
                        )) {
                          _message(l10n.settingsLinkError);
                        }
                      }, l10n.settingsLinkError),
                icon: const Icon(Icons.open_in_new),
                label: Text(l10n.settingsRepository),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
