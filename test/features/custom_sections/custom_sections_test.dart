import 'dart:io';

import 'package:bewerbung_studio/core/providers/storage_providers.dart';
import 'package:bewerbung_studio/core/storage/storage_paths.dart';
import 'package:bewerbung_studio/features/custom_sections/providers/custom_sections_provider.dart';
import 'package:bewerbung_studio/features/custom_sections/widgets/custom_section_dialog.dart';
import 'package:bewerbung_studio/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test(
    'Manual order, activation, edits and deletion respect Save and Discard',
    () async {
      final paths = StoragePaths(
        await Directory.systemTemp.createTemp('custom_sections_'),
      );
      addTearDown(() => paths.rootDirectory.delete(recursive: true));
      await paths.createDirectories();
      final container = ProviderContainer(
        overrides: [storagePathsProvider.overrideWithValue(paths)],
      );
      addTearDown(container.dispose);
      final profile = container.read(profileStorageProvider);
      await profile.writeSection(section: 'skills', value: ['existing']);
      final provider = customSectionsProvider;
      await container.read(provider.future);
      final notifier = container.read(provider.notifier);
      final repository = container.read(customSectionsRepositoryProvider);
      expect(() => notifier.addCustomSection(title: '  '), throwsArgumentError);
      notifier
        ..addCustomSection(title: ' A ')
        ..addCustomSection(title: 'B')
        ..addCustomSection(title: 'C', text: 'Über\n\n  Dart')
        ..reorderCustomSections(2, 0);
      final draft = container.read(provider).requireValue.draftCustomSections;
      notifier.toggleCustomSection(draft.last.id);
      expect(
        container.read(provider).requireValue.activeSavedCustomSections,
        isEmpty,
      );
      await notifier.save();
      final saved = await repository.load();
      expect(saved.map((e) => e.title), ['C', 'A', 'B']);
      expect(saved.first.text, 'Über\n\n  Dart');
      expect(saved.last.isActive, isFalse);
      expect(await profile.readSection('skills'), ['existing']);
      notifier.updateCustomSection(id: saved.first.id, title: 'C', text: 'new');
      expect(container.read(provider).requireValue.hasUnsavedChanges, isTrue);
      notifier
        ..deleteCustomSection(saved[1].id)
        ..toggleCustomSection(saved.last.id);
      expect(
        container
            .read(provider)
            .requireValue
            .activeSavedCustomSections
            .map((e) => e.title),
        ['C', 'A'],
      );
      notifier.discardChanges();
      expect(
        container.read(provider).requireValue.draftCustomSections.first.text,
        saved.first.text,
      );
      notifier
        ..deleteCustomSection(saved.first.id)
        ..updateCustomSection(
          id: saved.last.id,
          title: 'Changed',
          text: 'body',
        );
      await notifier.save();
      final updated = await repository.load();
      expect(updated.map((e) => e.title), ['A', 'Changed']);
      expect(updated.last.isActive, isFalse);
    },
  );
  for (final lang in ['de', 'en']) {
    testWidgets('Only title required, multiline plain text preserved ($lang)', (
      tester,
    ) async {
      ({String title, String text})? result;
      await tester.pumpWidget(
        MaterialApp(
          locale: Locale(lang),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Builder(
            builder: (context) => Scaffold(
              body: TextButton(
                onPressed: () async {
                  result = await showDialog<({String title, String text})>(
                    context: context,
                    builder: (_) => const CustomSectionDialog(),
                  );
                },
                child: const Text('Open'),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();
      final fields = find.byType(TextFormField);
      expect(fields, findsNWidgets(2));
      await tester.enterText(fields.first, '  ');
      await tester.tap(find.byType(ElevatedButton));
      await tester.pumpAndSettle();
      expect(
        find.text(
          AppLocalizations.of(tester.element(fields.first))!
              .customSectionTitleRequired,
        ),
        findsOneWidget,
      );
      await tester.enterText(fields.first, ' Title ');
      final text = lang == 'en' ? 'One\n\nTwo' : '';
      await tester.enterText(fields.last, text);
      await tester.tap(find.byType(ElevatedButton));
      await tester.pumpAndSettle();
      expect(result, (title: 'Title', text: text));
    });
  }
}
