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
    test(
      'Template-specific palettes survive restart and reset independently',
      () async {
        const secondary = DocumentColorRole.secondary;
        const cover = DocumentColorRole.coverText;
        const heading = DocumentColorRole.headingText;
        const body = DocumentColorRole.bodyText;
        notifier.color(0x102030, role: secondary);
        expect(current().dirty, isFalse);
        notifier
          ..select('creative')
          ..color(0x203040)
          ..color(0x102030, role: secondary)
          ..color(0x405060, role: cover)
          ..color(0x506070, role: heading)
          ..color(0x607080, role: body);
        await notifier.save();
        notifier
          ..select('elegant')
          ..color(0x334455, role: body)
          ..select('creative');
        expect(current().draft.primary, 0xff203040);
        expect(current().draft.colorOverride(secondary), 0xff102030);
        notifier.resetColor();
        expect(current().draft.colorOverride(secondary), isNull);
        notifier.discard();
        expect(current().draft.colorOverride(body), 0xff607080);
        notifier
          ..select('elegant')
          ..color(0x334455, role: body);
        await notifier.save();
        final restarted = ProviderContainer(
          overrides: [storagePathsProvider.overrideWithValue(paths)],
        );
        addTearDown(restarted.dispose);
        final loaded = await restarted.read(designProvider.future);
        expect(loaded.saved.colorOverride(body), 0xff334455);
        final restartedNotifier = restarted.read(designProvider.notifier);
        restartedNotifier.select('creative');
        final creative = restarted.read(designProvider).requireValue.draft;
        expect(creative.colorOverride(secondary), 0xff102030);
        expect(creative.colorOverride(cover), 0xff405060);
        expect(creative.colorOverride(heading), 0xff506070);
        restartedNotifier
          ..resetColor()
          ..select('elegant');
        final elegant = restarted.read(designProvider).requireValue.draft;
        expect(
          elegant.primary,
          TemplateRegistry.resolve('elegant').defaultColor,
        );
        expect(elegant.colorOverride(body), 0xff334455);
      },
    );

    test('Legacy designs load with automatic per-template colors', () {
      final old = DocumentDesign.fromJson({
        'template': 'executive',
        'primary': 0x123456,
        'coverMode': 'custom',
        'coverKey': 'cover_a',
        'filename': 'original.pdf',
      });
      expect(old.primary, 0xff123456);
      expect(old.cover!.key, 'cover_a');
      expect(old.templateColors, isEmpty);
      expect(old.toJson().containsKey('colors'), isFalse);
    });
    test('Registry, RGB, reset, discard and concurrent letter save', () async {
      expect(TemplateRegistry.available.map((e) => e.id), [
        'classic',
        'modern',
        'minimal',
        'executive',
        'creative',
        'technical',
        'elegant',
        'corporate',
        'academic',
        'bold',
      ]);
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
    test(
      'Template defaults, custom accent and saved draft preferences',
      () async {
        for (final (id, color) in [
          ('modern', 0xff2563eb),
          ('minimal', 0xff374151),
          ('executive', 0xff192d46),
          ('creative', 0xff087f83),
          ('technical', 0xff008e83),
          ('elegant', 0xff79566c),
          ('corporate', 0xff17483c),
          ('academic', 0xff7a293c),
          ('bold', 0xffd54a24),
        ]) {
          notifier
            ..mode(CoverMode.template)
            ..select(id);
          expect(current().draft.primary, color);
          expect(current().draft.mode, CoverMode.template);
          notifier.color(0xff703378);
          await notifier.save();
          container.invalidate(designProvider);
          final loaded = await container.read(designProvider.future);
          expect(loaded.saved.templateId, id);
          expect(loaded.saved.primary, 0xff703378);
          notifier = container.read(designProvider.notifier);
          notifier.select('classic');
          expect(current().draft.primary, 0xff703378);
          notifier.discard();
          expect(current().draft.templateId, id);
          notifier.resetColor();
          expect(current().draft.primary, color);
          await notifier.save();
        }
      },
    );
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
    'Registered templates are offered and missing custom file disables Save',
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
      await tester.tap(find.text('Classic'));
      await tester.pumpAndSettle();
      for (final name in ['Modern', 'Minimal', 'Executive']) {
        expect(find.text(name), findsOneWidget);
      }
      await tester.tap(find.text('Modern'));
      await tester.pumpAndSettle();
      expect(find.textContaining('#2563EB'), findsOneWidget);
      expect(find.text('Select a cover file.'), findsOneWidget);
      expect(find.text('Select file'), findsOneWidget);
      expect(
        tester.widget<ElevatedButton>(find.byType(ElevatedButton)).onPressed,
        isNull,
      );
      expect(
        find.byKey(const ValueKey(DocumentColorRole.secondary)),
        findsNothing,
      );
      await tester.tap(find.byKey(const ValueKey(DocumentColorRole.primary)));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), '223344');
      await tester.tap(find.text('Apply'));
      await tester.pumpAndSettle();
      expect(find.textContaining('#223344'), findsOneWidget);
      await tester.ensureVisible(find.text('Reset palette'));
      await tester.tap(find.text('Reset palette'));
      await tester.pumpAndSettle();
      expect(find.textContaining('#2563EB'), findsOneWidget);
      container.read(designProvider.notifier).select('creative');
      await tester.pumpAndSettle();
      expect(find.textContaining('#AF4736'), findsOneWidget);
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
      final hue = find.byType(Slider);
      final center = tester.getCenter(hue);
      final previous = tester.widget<Slider>(hue).value;
      await tester.tapAt(center);
      await tester.pump();
      expect(tester.widget<Slider>(hue).value, closeTo(180, 5));
      expect(tester.widget<Slider>(hue).value, isNot(previous));
      expect(
        tester
            .widget<SliderTheme>(
              find.ancestor(of: hue, matching: find.byType(SliderTheme)).first,
            )
            .data
            .trackShape,
        isNotNull,
      );
      await tester.enterText(find.byType(TextField), 'FFA310');
      await tester.pump();
      await tester.tap(find.byType(ElevatedButton));
      await tester.pumpAndSettle();
      expect(result, 0xffffa310);
    });
  }
}
