import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:bewerbung_studio/l10n/app_localizations.dart';

import 'package:bewerbung_studio/features/projects/models/project_entry.dart';
import 'package:bewerbung_studio/features/projects/models/project_image_format.dart';
import 'package:bewerbung_studio/features/projects/services/project_image_processor.dart';
import 'package:bewerbung_studio/features/projects/widgets/project_dialog.dart';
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
  @override
  Future<Uint8List> process({
    required Uint8List bytes,
    required ProjectImageFormat format,
  }) async {
    return _testImage;
  }
}

// ==================================================
// SECTION: Project Dialog Tests
// ==================================================

void main() {
  // ==================================================
  // SECTION: Test Environment
  // ==================================================

  Future<void> openDialog(
    WidgetTester tester, {
    ProjectEntry? project,
    Uint8List? existingImageBytes,
    Future<Uint8List?> Function()? pickImage,
    ValueChanged<ProjectDialogResult?>? onResult,
  }) async {
    tester.view.physicalSize = const Size(1200, 1000);
    tester.view.devicePixelRatio = 1;

    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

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
                  final result = await showDialog<ProjectDialogResult>(
                    context: context,

                    builder: (_) => ProjectDialog(
                      project: project,
                      existingImageBytes: existingImageBytes,
                      pickImage: pickImage ?? () async => null,
                      imageProcessor: _FakeImageProcessor(),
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

    await tester.pumpAndSettle();
  }

  // ==================================================
  // SECTION: Add Project
  // ==================================================

  testWidgets('Displays an empty project dialog', (tester) async {
    await openDialog(tester);

    expect(find.text('Projekt hinzufügen'), findsOneWidget);

    expect(find.byType(TextFormField), findsNWidgets(4));

    expect(find.text('Bild auswählen'), findsOneWidget);
  });

  // ==================================================
  // SECTION: Validation
  // ==================================================

  testWidgets('Rejects an empty project name', (tester) async {
    await openDialog(tester);

    await tester.tap(find.text('Übernehmen'));
    await tester.pumpAndSettle();

    expect(find.text('Bitte einen Projektnamen eingeben.'), findsOneWidget);
  });

  // ==================================================
  // SECTION: Submit Project
  // ==================================================

  testWidgets('Returns trimmed project information', (tester) async {
    ProjectDialogResult? result;

    await openDialog(tester, onResult: (value) => result = value);

    final fields = find.byType(TextFormField);

    await tester.enterText(fields.at(0), '  Bewerbung Studio  ');

    await tester.enterText(fields.at(1), '  Application builder  ');

    await tester.enterText(fields.at(2), '  Flutter, Dart  ');

    await tester.enterText(fields.at(3), '  https://example.com  ');

    await tester.tap(find.text('Übernehmen'));
    await tester.pumpAndSettle();

    expect(result, isNotNull);
    expect(result!.title, 'Bewerbung Studio');
    expect(result!.description, 'Application builder');
    expect(result!.technologies, 'Flutter, Dart');
    expect(result!.projectUrl, 'https://example.com');
    expect(result!.imageBytes, isNull);
    expect(result!.imagePath, isEmpty);
  });

  // ==================================================
  // SECTION: Edit Project
  // ==================================================

  testWidgets('Preserves the existing project image', (tester) async {
    ProjectDialogResult? result;

    final project = ProjectEntry(
      id: 'project-001',
      title: 'Gym Up',
      imagePath: 'media/projects/image_test/project.png',
      imageFormat: ProjectImageFormat.square,
    );

    await openDialog(
      tester,
      project: project,
      existingImageBytes: _testImage,
      onResult: (value) => result = value,
    );

    expect(find.text('Projekt bearbeiten'), findsOneWidget);

    expect(find.text('Gym Up'), findsOneWidget);
    expect(find.text('Bild ersetzen'), findsOneWidget);

    await tester.tap(find.text('Übernehmen'));
    await tester.pumpAndSettle();

    expect(result!.imagePath, project.imagePath);
    expect(result!.imageBytes, isNull);
    expect(result!.imageFormat, ProjectImageFormat.square);
  });

  // ==================================================
  // SECTION: Remove Project Image
  // ==================================================

  testWidgets('Clears the image reference when removing an image', (
    tester,
  ) async {
    ProjectDialogResult? result;

    await openDialog(
      tester,

      project: ProjectEntry(
        id: 'project-001',
        title: 'Gym Up',
        imagePath: 'media/projects/image_test/project.png',
      ),

      existingImageBytes: _testImage,
      onResult: (value) => result = value,
    );

    await tester.ensureVisible(find.text('Bild entfernen'));
    await tester.tap(find.text('Bild entfernen'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Übernehmen'));
    await tester.pumpAndSettle();

    expect(result!.imagePath, isEmpty);
    expect(result!.imageBytes, isNull);
  });

  // ==================================================
  // SECTION: Select New Image
  // ==================================================

  testWidgets('Returns the selected image and format', (tester) async {
    ProjectDialogResult? result;

    await openDialog(
      tester,
      pickImage: () async => _testImage,
      onResult: (value) => result = value,
    );

    await tester.enterText(find.byType(TextFormField).first, 'Test Project');

    await tester.ensureVisible(find.text('Bild auswählen'));
    await tester.tap(find.text('Bild auswählen'));
    await tester.pumpAndSettle();

    expect(find.byType(ProjectImageDialog), findsOneWidget);

    await tester.tap(find.text('Quadratisch'));
    await tester.pumpAndSettle();

    await tester.tap(
      find.descendant(
        of: find.byType(ProjectImageDialog),
        matching: find.text('Übernehmen'),
      ),
    );

    await tester.pumpAndSettle();

    await tester.tap(find.text('Übernehmen'));
    await tester.pumpAndSettle();

    expect(result!.imageBytes, equals(_testImage));
    expect(result!.imagePath, isEmpty);
    expect(result!.imageFormat, ProjectImageFormat.square);
  });

  // ==================================================
  // SECTION: Cancel Dialog
  // ==================================================

  testWidgets('Returns null when cancelling the project dialog', (
    tester,
  ) async {
    var callbackCalled = false;

    ProjectDialogResult? result;

    await openDialog(
      tester,

      onResult: (value) {
        callbackCalled = true;
        result = value;
      },
    );

    await tester.tap(find.text('Abbrechen'));
    await tester.pumpAndSettle();

    expect(callbackCalled, isTrue);
    expect(result, isNull);
  });
}
