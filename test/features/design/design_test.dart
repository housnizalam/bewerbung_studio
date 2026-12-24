import 'package:bewerbung_studio/features/design/pages/design_page.dart';

import 'dart:io';
import 'dart:typed_data';

import 'package:bewerbung_studio/core/providers/storage_providers.dart';
import 'package:bewerbung_studio/core/storage/storage_paths.dart';
import 'package:bewerbung_studio/features/cover_letter/providers/cover_letter_provider.dart';
import 'package:bewerbung_studio/features/design/models/document_design.dart';
import 'package:bewerbung_studio/features/design/providers/design_provider.dart';
import 'package:bewerbung_studio/features/design/widgets/document_color_picker.dart';
import 'package:bewerbung_studio/document_engine/services/custom_cover_document.dart';
import 'package:bewerbung_studio/document_engine/templates/template_registry.dart';
import 'package:bewerbung_studio/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final image = img.Image(width: 20, height: 10);
  final png = img.encodePng(image);
  group('Design editor', () {
    late ProviderContainer container;
    late StoragePaths paths;
    late DesignNotifier notifier;
    DesignState current() => container.read(designProvider).requireValue;
    setUp(() async {
      paths = StoragePaths(await Directory.systemTemp.createTemp('design_'));
      await paths.createDirectories();
      container = ProviderContainer(
        overrides: [storagePathsProvider.overrideWithValue(paths)],
      );
      await container.read(designProvider.future);
      notifier = container.read(designProvider.notifier);
    });
    tearDown(() async {
      container.dispose();
      await paths.rootDirectory.delete(recursive: true);
    });
    test('Registry, RGB, reset, discard and concurrent letter save', () async {
      expect(TemplateRegistry.available.map((e) => e.id), ['classic']);
      expect(() => notifier.select('unknown'), throwsStateError);
      notifier
        ..select('classic')
        ..color(0x123abc)
        ..mode(CoverMode.template);
      expect(current().saved.mode, CoverMode.none);
      expect(current().draft.primary, 0xff123abc);
      notifier.resetColor();
      expect(current().draft.primary, DocumentDesign.classicColor);
      notifier.discard();
      expect(current().dirty, isFalse);
      notifier
        ..color(0xff002244)
        ..mode(CoverMode.template);
      await container.read(coverLetterProvider.future);
      final letter = container.read(coverLetterProvider.notifier);
      letter.edit('Saved letter');
      await Future.wait([notifier.save(), letter.save()]);
      container.invalidate(designProvider);
      final loaded = await container.read(designProvider.future);
      expect(loaded.saved.primary, 0xff002244);
      expect(loaded.saved.mode, CoverMode.template);
      expect(loaded.saved.templateId, 'classic');
      expect(
        await container.read(coverLetterRepositoryProvider).loadText(),
        'Saved letter',
      );
      expect(await paths.profileFile.exists(), isFalse);
    });
    test('Retain custom original through mode and color changes, discard replacement and remove', () async {
      notifier.mode(CoverMode.custom);
      expect(current().valid, isFalse);
      await expectLater(notifier.save(), throwsA(CoverError.unreadable));
      await notifier.importCover('original.PNG', png);
      expect(current().draft.cover!.pending, png);
      await notifier.save();
      final saved = current().saved;
      final key = saved.cover!.key!;
      File source(String key) =>
          File('${paths.mediaDirectory.path}/covers/$key/source');
      expect(await source(key).readAsBytes(), png);
      for (final mode in [
        CoverMode.none,
        CoverMode.template,
        CoverMode.custom,
      ]) {
        notifier
          ..select('classic')
          ..color(0xff0055aa)
          ..mode(mode);
        await notifier.save();
        expect(current().saved.cover!.key, key);
        expect(current().saved.mode, mode);
      }
      await notifier.importCover('new.jpeg', img.encodeJpg(image));
      notifier.discard();
      expect(current().draft.cover!.filename, 'original.PNG');
      notifier.remove();
      notifier.discard();
      expect(await source(key).exists(), isTrue);
      await notifier.importCover('new.jpg', img.encodeJpg(image));
      await notifier.save();
      expect(await source(key).exists(), isFalse);
      final replacement = current().saved.cover!.key!;
      notifier.remove();
      await notifier.save();
      expect(await source(replacement).exists(), isFalse);
      expect(current().saved.mode, CoverMode.none);
      expect(current().saved.cover, isNull);
    });
    test(
      'Invalid import and failed JSON commit cannot destroy the saved cover',
      () async {
        await notifier.importCover('a.png', png);
        await notifier.save();
        final saved = current().saved;
        await expectLater(
          notifier.importCover('bad.png', Uint8List(4)),
          throwsA(CoverError.unreadable),
        );
        expect(current().dirty, isFalse);
        await notifier.importCover('replacement.png', png);
        final previous = await paths.applicationFile.readAsString();
        await paths.applicationFile.writeAsString('{"schemaVersion": 99}');
        await expectLater(notifier.save(), throwsFormatException);
        expect(current().dirty, isTrue);
        expect(current().saving, isFalse);
        expect(current().saved, same(saved));
        final covers = Directory('${paths.mediaDirectory.path}/covers');
        expect(covers.listSync(), hasLength(1));
        await paths.applicationFile.writeAsString(previous);
        await notifier.save();
        expect(current().dirty, isFalse);
      },
    );
  });
  testWidgets(
    'Only registered template is offered and missing custom file disables Save',
    (tester) async {
      tester.view.physicalSize = const Size(1280, 920);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final paths = StoragePaths(
        await tester
            .runAsync(() => Directory.systemTemp.createTemp('design_widget_'))
            .then((dir) => dir!),
      );
      final container = ProviderContainer(
        overrides: [storagePathsProvider.overrideWithValue(paths)],
      );
      addTearDown(container.dispose);
      addTearDown(() => paths.rootDirectory.delete(recursive: true));
      await tester.runAsync(() => container.read(designProvider.future));
      container.read(designProvider.notifier).mode(CoverMode.custom);
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp(
            locale: const Locale('en'),
            supportedLocales: AppLocalizations.supportedLocales,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            home: const Scaffold(body: DesignPage()),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Classic'), findsOneWidget);
      expect(find.text('Select a cover file.'), findsOneWidget);
      expect(find.text('Select file'), findsOneWidget);
      expect(
        tester.widget<ElevatedButton>(find.byType(ElevatedButton)).onPressed,
        isNull,
      );
      await tester.tap(find.textContaining('Choose color'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), '223344');
      await tester.tap(find.text('Apply'));
      await tester.pumpAndSettle();
      expect(find.textContaining('#223344'), findsOneWidget);
      await tester.tap(find.text('Reset to default color'));
      await tester.pumpAndSettle();
      expect(find.textContaining('#17465B'), findsOneWidget);
    },
  );
  for (final lang in ['de', 'en']) {
    testWidgets('Hex picker validates and applies exact RGB ($lang)', (
      tester,
    ) async {
      int? result;
      await tester.pumpWidget(
        MaterialApp(
          locale: Locale(lang),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          home: Builder(
            builder: (context) => Scaffold(
              body: TextButton(
                onPressed: () async {
                  result = await showDialog<int>(
                    context: context,
                    builder: (_) =>
                        const DocumentColorPicker(initial: 0xff000000),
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
      await tester.enterText(find.byType(TextField), 'abc');
      await tester.pump();
      expect(
        tester.widget<ElevatedButton>(find.byType(ElevatedButton)).onPressed,
        isNull,
      );
      await tester.enterText(find.byType(TextField), '#FFA310');
      await tester.pump();
      await tester.tap(find.byType(ElevatedButton));
      await tester.pumpAndSettle();
      expect(result, 0xffffa310);
    });
  }
}
