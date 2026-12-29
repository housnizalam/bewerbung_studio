import 'dart:io';

import 'package:bewerbung_studio/app/app.dart';
import 'package:bewerbung_studio/core/providers/storage_providers.dart';
import 'package:bewerbung_studio/core/storage/json_storage_service.dart';
import 'package:bewerbung_studio/core/storage/storage_paths.dart';
import 'package:bewerbung_studio/document_engine/services/pdf_export_service.dart';
import 'package:bewerbung_studio/features/cover_letter/providers/cover_letter_provider.dart';
import 'package:bewerbung_studio/features/personal_data/providers/personal_data_provider.dart';
import 'package:bewerbung_studio/features/settings/models/app_settings.dart';
import 'package:bewerbung_studio/features/settings/repositories/settings_repository.dart';
import 'package:bewerbung_studio/features/settings/services/backup_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:path/path.dart' as p;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const channel = MethodChannel('plugins.flutter.io/file_selector');
  const json = JsonStorageService();

  testWidgets(
    'Settings uses saved data, confirms restore and refreshes the profile and language',
    (tester) async {
      final sandbox = (await tester.runAsync(
        () => Directory.systemTemp.createTemp('bs_settings_ui_'),
      ))!;
      final paths = StoragePaths(Directory(p.join(sandbox.path, 'storage')));
      final incoming = StoragePaths(
        Directory(p.join(sandbox.path, 'incoming')),
      );
      final imported = File(p.join(sandbox.path, 'incoming.zip'));
      final exported = File(p.join(sandbox.path, 'outgoing.zip'));
      final repository = SettingsRepository(
        storagePaths: paths,
        jsonStorage: json,
      );
      final container = ProviderContainer(
        overrides: [storagePathsProvider.overrideWithValue(paths)],
      );
      final messenger = tester.binding.defaultBinaryMessenger;
      var filePickerCalls = 0;
      var cancelPicker = true;
      messenger.setMockMethodCallHandler(channel, (call) async {
        switch (call.method) {
          case 'openFile':
            filePickerCalls++;
            return cancelPicker ? null : [imported.path];
          case 'getDirectoryPath':
            return sandbox.path;
          case 'getSavePath':
            expect(
              call.arguments['suggestedName'],
              startsWith('BewerbungStudio_Backup_'),
            );
            return exported.path;
        }
        fail('Unexpected file dialog method ${call.method}');
      });
      addTearDown(() async {
        messenger.setMockMethodCallHandler(channel, null);
        await tester.pumpWidget(const SizedBox());
        container.dispose();
        await tester.runAsync(() => sandbox.delete(recursive: true));
      });
      PackageInfo.setMockInitialValues(
        appName: 'Bewerbung Studio',
        packageName: 'bewerbung_studio',
        version: '7.8.9',
        buildNumber: '10',
        buildSignature: '',
      );
      tester.view.physicalSize = const Size(1400, 1000);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.runAsync(() async {
        await paths.createDirectories();
        await incoming.createDirectories();
        await json.write(paths.profileFile, {
          'schemaVersion': 1,
          'personalData': {'firstName': 'Current'},
        });
        await json.write(incoming.profileFile, {
          'schemaVersion': 1,
          'personalData': {'firstName': 'Restored'},
        });
        await BackupService(incoming).create(imported, DateTime.now());
      });

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: BewerbungStudioApp(
            initialSettings: const AppSettings(languageCode: 'en'),
            settingsRepository: repository,
          ),
        ),
      );
      Future<void> waitFor(Finder finder) async {
        for (var attempt = 0; attempt < 160; attempt++) {
          if (finder.evaluate().isNotEmpty) return;
          await tester.runAsync(
            () => Future<void>.delayed(const Duration(milliseconds: 12)),
          );
          await tester.pump(const Duration(milliseconds: 20));
        }
        expect(finder, findsWidgets);
      }

      Future<void> tap(Finder finder) async {
        await waitFor(finder);
        await tester.ensureVisible(finder);
        await tester.tap(finder);
        await tester.pump(const Duration(milliseconds: 200));
      }

      await tap(find.widgetWithText(ListTile, 'Settings'));
      await waitFor(find.text('Version 7.8.9'));
      await tap(find.text('Choose folder'));
      await waitFor(find.text(sandbox.path));
      expect(
        (await tester.runAsync(repository.load))?.pdfExportDirectory,
        sandbox.path,
      );
      await tap(find.text('Reset folder'));
      await waitFor(find.text('Use system default'));
      expect(
        (await tester.runAsync(repository.load))?.pdfExportDirectory,
        isNull,
      );

      await tap(find.text('Create backup'));
      await waitFor(find.text('Backup created.'));
      expect(await tester.runAsync(exported.exists), isTrue);
      expect((await tester.runAsync(repository.load))?.lastBackupAt, isNotNull);

      final restore = find.widgetWithText(OutlinedButton, 'Restore');
      await tap(restore);
      expect(filePickerCalls, 1);
      expect(find.byType(AlertDialog), findsNothing);

      cancelPicker = false;
      await tap(restore);
      await tap(find.text('Cancel'));
      expect(
        (await tester.runAsync(
          () => json.read(paths.profileFile),
        ))?['personalData'],
        {'firstName': 'Current'},
      );

      await tester.runAsync(() => container.read(coverLetterProvider.future));
      container
          .read(coverLetterProvider.notifier)
          .edit('Unsaved synthetic letter');
      await tap(restore);
      expect(filePickerCalls, 2);
      expect(
        container.read(coverLetterProvider).requireValue.draft,
        'Unsaved synthetic letter',
      );
      container.read(coverLetterProvider.notifier).discard();

      await tap(restore);
      await tap(find.widgetWithText(FilledButton, 'Restore'));
      await waitFor(find.text('Sicherung wiederhergestellt'));
      await tap(find.text('OK'));
      await tester.runAsync(() => container.read(personalDataProvider.future));
      expect(
        container.read(personalDataProvider).requireValue.firstName,
        'Restored',
      );
      expect((await tester.runAsync(repository.load))?.languageCode, 'de');
    },
  );

  test('PDF export starts in the configured folder and uses the actual picker result', () async {
    final sandbox = await Directory.systemTemp.createTemp('bs_export_ui_');
    final preferred = await sandbox.createTemp('preferred_');
    final selected = File(p.join(sandbox.path, 'user-selection.pdf'));
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    String? initial;
    messenger.setMockMethodCallHandler(channel, (call) async {
      initial = call.arguments['initialDirectory'] as String?;
      return selected.path;
    });
    addTearDown(() async {
      messenger.setMockMethodCallHandler(channel, null);
      await sandbox.delete(recursive: true);
    });

    final service = PdfExportService();
    final bytes = Uint8List.fromList([1, 2, 3]);
    expect(
      await service.savePdf(bytes: bytes, initialDirectory: preferred.path),
      selected.path,
    );
    expect(initial, preferred.path);
    expect(await selected.readAsBytes(), bytes);
    await service.savePdf(
      bytes: bytes,
      initialDirectory: p.join(sandbox.path, 'missing'),
    );
    expect(initial, isNull);
  });
}
