import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:bewerbung_studio/l10n/app_localizations.dart';

import 'package:bewerbung_studio/features/projects/models/project_image_format.dart';
import 'package:bewerbung_studio/features/projects/services/project_image_processor.dart';
import 'package:bewerbung_studio/features/projects/widgets/project_image_dialog.dart';

// ==================================================
// SECTION: Test Image
// ==================================================

final _testImage = base64Decode(
  'iVBORw0KGgoAAAANSUhEUgAAAAIAAAACCAIAAAD91Jpz'
  'AAAAEElEQVR4nGMwSpkGRAwQCgAfTgSx02E+DwAAAABJRU5ErkJggg==',
);

// ==================================================
// SECTION: Fake Image Processor
// ==================================================

class _FakeImageProcessor extends ProjectImageProcessor {
  final formats = <ProjectImageFormat>[];
  final receivedImages = <Uint8List>[];

  final Future<Uint8List> Function()? response;

  _FakeImageProcessor({this.response});

  @override
  Future<Uint8List> process({
    required Uint8List bytes,
    required ProjectImageFormat format,
  }) {
    formats.add(format);
    receivedImages.add(bytes);

    return response?.call() ?? Future.value(_testImage);
  }
}

// ==================================================
// SECTION: Project Image Dialog Tests
// ==================================================

void main() {
  // ==================================================
  // SECTION: Test Environment
  // ==================================================

  Future<void> openDialog(
    WidgetTester tester, {
    required ProjectImageProcessor processor,
    ProjectImageFormat initialFormat = ProjectImageFormat.landscape,
    ValueChanged<ProjectImageDialogResult?>? onResult,
  }) async {
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('de'),

        localizationsDelegates: AppLocalizations.localizationsDelegates,

        supportedLocales: AppLocalizations.supportedLocales,

        home: Builder(
          builder: (context) {
            return Scaffold(
              body: ElevatedButton(
                onPressed: () async {
                  final result = await showDialog<ProjectImageDialogResult>(
                    context: context,

                    builder: (_) => ProjectImageDialog(
                      sourceBytes: _testImage,
                      initialFormat: initialFormat,
                      processor: processor,
                    ),
                  );

                  onResult?.call(result);
                },

                child: const Text('Open'),
              ),
            );
          },
        ),
      ),
    );

    await tester.pumpAndSettle();

    await tester.tap(find.text('Open'));

    await tester.pump();

    await tester.pump(const Duration(milliseconds: 300));
  }

  // ==================================================
  // SECTION: Default Format
  // ==================================================

  testWidgets('Displays landscape format by default', (tester) async {
    final processor = _FakeImageProcessor();

    await openDialog(tester, processor: processor);

    await tester.pumpAndSettle();

    expect(find.text('Projektbild anpassen'), findsOneWidget);

    expect(find.text('Querformat'), findsOneWidget);
    expect(find.text('Hochformat'), findsOneWidget);
    expect(find.text('Quadratisch'), findsOneWidget);

    expect(processor.formats, [ProjectImageFormat.landscape]);
  });

  // ==================================================
  // SECTION: Initial Format
  // ==================================================

  testWidgets('Supports an initial portrait format', (tester) async {
    final processor = _FakeImageProcessor();

    await openDialog(
      tester,
      processor: processor,
      initialFormat: ProjectImageFormat.portrait,
    );

    await tester.pumpAndSettle();

    expect(processor.formats, [ProjectImageFormat.portrait]);
  });

  // ==================================================
  // SECTION: Change Image Format
  // ==================================================

  testWidgets('Processes the original image on format change', (tester) async {
    final processor = _FakeImageProcessor();

    await openDialog(tester, processor: processor);

    await tester.pumpAndSettle();

    await tester.tap(find.text('Hochformat'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Quadratisch'));
    await tester.pumpAndSettle();

    expect(processor.formats, [
      ProjectImageFormat.landscape,
      ProjectImageFormat.portrait,
      ProjectImageFormat.square,
    ]);

    for (final image in processor.receivedImages) {
      expect(image, same(_testImage));
    }

    expect(find.byType(Image), findsOneWidget);
  });

  // ==================================================
  // SECTION: Apply Result
  // ==================================================

  testWidgets('Returns processed bytes and selected format', (tester) async {
    ProjectImageDialogResult? result;

    await openDialog(
      tester,
      processor: _FakeImageProcessor(),
      onResult: (value) => result = value,
    );

    await tester.pumpAndSettle();

    await tester.tap(find.text('Quadratisch'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Übernehmen'));
    await tester.pumpAndSettle();

    expect(result, isNotNull);
    expect(result!.bytes, equals(_testImage));
    expect(result!.format, ProjectImageFormat.square);
  });

  // ==================================================
  // SECTION: Cancel Dialog
  // ==================================================

  testWidgets('Returns null when cancelled', (tester) async {
    var callbackCalled = false;

    ProjectImageDialogResult? result;

    await openDialog(
      tester,
      processor: _FakeImageProcessor(),

      onResult: (value) {
        callbackCalled = true;
        result = value;
      },
    );

    await tester.pumpAndSettle();

    await tester.tap(find.text('Abbrechen'));
    await tester.pumpAndSettle();

    expect(callbackCalled, isTrue);
    expect(result, isNull);
  });

  // ==================================================
  // SECTION: Processing State
  // ==================================================

  testWidgets('Disables apply while processing the image', (tester) async {
    final completer = Completer<Uint8List>();

    await openDialog(
      tester,

      processor: _FakeImageProcessor(response: () => completer.future),
    );

    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    final button = tester.widget<ElevatedButton>(
      find.widgetWithText(ElevatedButton, 'Übernehmen'),
    );

    expect(button.onPressed, isNull);

    completer.complete(_testImage);

    await tester.pumpAndSettle();

    final enabledButton = tester.widget<ElevatedButton>(
      find.widgetWithText(ElevatedButton, 'Übernehmen'),
    );

    expect(enabledButton.onPressed, isNotNull);
  });

  // ==================================================
  // SECTION: Processing Error
  // ==================================================

  testWidgets('Displays an error when processing fails', (tester) async {
    await openDialog(
      tester,

      processor: _FakeImageProcessor(
        response: () =>
            Future<Uint8List>.error(const FormatException('Invalid image.')),
      ),
    );

    await tester.pumpAndSettle();

    expect(
      find.text('Das Bild konnte nicht verarbeitet werden.'),
      findsOneWidget,
    );

    final button = tester.widget<ElevatedButton>(
      find.widgetWithText(ElevatedButton, 'Übernehmen'),
    );

    expect(button.onPressed, isNull);
  });
}
