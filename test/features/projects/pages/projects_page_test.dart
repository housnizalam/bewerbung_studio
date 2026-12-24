import 'dart:io';
import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:bewerbung_studio/core/storage/json_storage_service.dart';
import 'package:bewerbung_studio/core/storage/profile_storage_service.dart';
import 'package:bewerbung_studio/core/storage/storage_paths.dart';

import 'package:bewerbung_studio/l10n/app_localizations.dart';

import 'package:bewerbung_studio/shared/widgets/app_save_toolbar.dart';
import 'package:bewerbung_studio/shared/widgets/app_delete_dialog.dart';

import 'package:bewerbung_studio/features/projects/models/project_entry.dart';
import 'package:bewerbung_studio/features/projects/models/project_image_format.dart';
import 'package:bewerbung_studio/features/projects/models/projects_state.dart';

import 'package:bewerbung_studio/features/projects/pages/projects_page.dart';
import 'package:bewerbung_studio/features/projects/providers/projects_provider.dart';
import 'package:bewerbung_studio/features/projects/repositories/projects_repository.dart';

import 'package:bewerbung_studio/features/projects/services/project_image_picker.dart';
import 'package:bewerbung_studio/features/projects/services/project_image_processor.dart';
import 'package:bewerbung_studio/features/projects/services/project_image_service.dart';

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
// SECTION: Projects Page Tests
// ==================================================

void main() {
  final project = ProjectEntry(
    id: 'project-001',
    title: 'Bewerbung Studio',
    technologies: 'Flutter, Dart',
  );

  late ProviderContainer container;
  late _TestProjectsRepository repository;
  late _TestImageService imageService;

  // ==================================================
  // SECTION: Test Helpers
  // ==================================================

  ProjectsState currentState() {
    return container.read(projectsProvider).asData!.value;
  }

  Future<void> pumpPage(
    WidgetTester tester, {
    List<ProjectEntry> projects = const [],
    bool failOnSave = false,
  }) async {
    tester.view.physicalSize = const Size(1200, 1000);

    tester.view.devicePixelRatio = 1;

    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    repository = _TestProjectsRepository(
      projects: projects,
      failOnSave: failOnSave,
    );

    imageService = _TestImageService();

    container = ProviderContainer(
      overrides: [
        projectsRepositoryProvider.overrideWithValue(repository),

        projectImageServiceProvider.overrideWithValue(imageService),
      ],
    );

    addTearDown(container.dispose);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,

        child: MaterialApp(
          locale: const Locale('de'),

          localizationsDelegates: AppLocalizations.localizationsDelegates,

          supportedLocales: AppLocalizations.supportedLocales,

          home: Scaffold(
            body: ProjectsPage(
              imagePicker: _TestImagePicker(),
              imageProcessor: _TestImageProcessor(),
            ),
          ),
        ),
      ),
    );

    await tester.pumpAndSettle();
  }

  // ==================================================
  // SECTION: Empty Page
  // ==================================================

  testWidgets('Displays the empty projects page', (tester) async {
    await pumpPage(tester);

    expect(find.text('Projekte'), findsOneWidget);

    expect(find.text('Noch keine Projekte vorhanden.'), findsOneWidget);

    expect(find.text('Hinzufügen'), findsOneWidget);

    expect(currentState().hasUnsavedChanges, isFalse);
  });

  // ==================================================
  // SECTION: Cancel Add Dialog
  // ==================================================

  testWidgets('Opens and cancels the add project dialog', (tester) async {
    await pumpPage(tester);

    await tester.tap(find.text('Hinzufügen'));
    await tester.pumpAndSettle();

    expect(find.byType(ProjectDialog), findsOneWidget);

    await tester.tap(find.text('Abbrechen'));
    await tester.pumpAndSettle();

    expect(find.byType(ProjectDialog), findsNothing);

    expect(currentState().draftProjects, isEmpty);
  });

  // ==================================================
  // SECTION: Add and Save Project
  // ==================================================

  testWidgets('Adds and saves a project without an image', (tester) async {
    await pumpPage(tester);

    await tester.tap(find.text('Hinzufügen'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextFormField).first, 'Gym Up');

    await tester.tap(find.text('Übernehmen'));
    await tester.pumpAndSettle();

    expect(currentState().draftProjects.single.title, 'Gym Up');

    expect(currentState().savedProjects, isEmpty);

    expect(currentState().hasUnsavedChanges, isTrue);

    await tester.tap(find.text('Speichern'));
    await tester.pumpAndSettle();

    expect(repository.savedProjects.single.title, 'Gym Up');

    expect(currentState().hasUnsavedChanges, isFalse);
  });

  // ==================================================
  // SECTION: Edit Project
  // ==================================================

  testWidgets('Edits an existing project in the draft', (tester) async {
    await pumpPage(tester, projects: [project]);

    await tester.tap(find.byTooltip('Bearbeiten'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextFormField).first, 'Updated Project');

    await tester.tap(find.text('Übernehmen'));
    await tester.pumpAndSettle();

    expect(currentState().draftProjects.single.title, 'Updated Project');

    expect(currentState().savedProjects.single.title, 'Bewerbung Studio');

    expect(currentState().hasUnsavedChanges, isTrue);
  });

  // ==================================================
  // SECTION: Delete Confirmation
  // ==================================================

  testWidgets('Requires confirmation before deleting a project', (
    tester,
  ) async {
    await pumpPage(tester, projects: [project]);

    await tester.tap(find.byTooltip('Löschen'));
    await tester.pumpAndSettle();

    expect(find.text('Projekt löschen?'), findsOneWidget);

    await tester.tap(find.text('Abbrechen'));
    await tester.pumpAndSettle();

    expect(currentState().draftProjects.length, 1);

    await tester.tap(find.byTooltip('Löschen'));
    await tester.pumpAndSettle();

    await tester.tap(
      find.descendant(
        of: find.byType(AppDeleteDialog),
        matching: find.text('Löschen'),
      ),
    );

    await tester.pumpAndSettle();

    expect(currentState().draftProjects, isEmpty);

    expect(currentState().savedProjects.length, 1);

    expect(currentState().hasUnsavedChanges, isTrue);
  });

  // ==================================================
  // SECTION: Discard Changes
  // ==================================================

  testWidgets('Discards unsaved project changes', (tester) async {
    await pumpPage(tester, projects: [project]);

    await tester.tap(find.byTooltip('Deaktivieren'));
    await tester.pumpAndSettle();

    expect(currentState().draftProjects.single.isActive, isFalse);

    final toolbar = tester.widget<AppSaveToolbar>(find.byType(AppSaveToolbar));

    toolbar.onDiscard!();

    await tester.pumpAndSettle();

    expect(find.text('Änderungen verwerfen?'), findsOneWidget);

    await tester.tap(
      find.descendant(
        of: find.byType(AppDeleteDialog),
        matching: find.text('Verwerfen'),
      ),
    );

    await tester.pumpAndSettle();

    expect(currentState().draftProjects.single.isActive, isTrue);

    expect(currentState().hasUnsavedChanges, isFalse);
  });

  // ==================================================
  // SECTION: Save Failure
  // ==================================================

  testWidgets('Preserves draft when saving fails', (tester) async {
    await pumpPage(tester, projects: [project], failOnSave: true);

    await tester.tap(find.byTooltip('Deaktivieren'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Speichern'));
    await tester.pumpAndSettle();

    expect(
      find.text('Die Projekte konnten nicht gespeichert werden.'),
      findsOneWidget,
    );

    expect(currentState().draftProjects.single.isActive, isFalse);

    expect(currentState().savedProjects.single.isActive, isTrue);

    expect(currentState().hasUnsavedChanges, isTrue);

    expect(currentState().isSaving, isFalse);
  });

  // ==================================================
  // SECTION: Project Image Integration
  // ==================================================

  testWidgets('Adds and saves a project with an image', (tester) async {
    await pumpPage(tester);

    await tester.tap(find.text('Hinzufügen'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextFormField).first, 'Take With You');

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

    // The image must not be stored yet.

    expect(imageService.images, isEmpty);

    await tester.tap(find.text('Übernehmen'));
    await tester.pumpAndSettle();

    final draft = currentState().draftProjects.single;

    expect(draft.hasImage, isTrue);

    expect(draft.imageFormat, ProjectImageFormat.square);

    expect(imageService.images.containsKey(draft.imagePath), isTrue);

    expect(currentState().savedProjects, isEmpty);

    await tester.tap(find.text('Speichern'));
    await tester.pumpAndSettle();

    expect(repository.savedProjects.single.imagePath, draft.imagePath);

    expect(currentState().hasUnsavedChanges, isFalse);

    expect(imageService.images.containsKey(draft.imagePath), isTrue);
  });
}

// ==================================================
// SECTION: Test Projects Repository
// ==================================================

class _TestProjectsRepository extends ProjectsRepository {
  List<ProjectEntry> savedProjects;

  final bool failOnSave;

  _TestProjectsRepository({
    required List<ProjectEntry> projects,
    this.failOnSave = false,
  }) : savedProjects = List.of(projects),
       super(
         profileStorage: ProfileStorageService(
           storagePaths: StoragePaths(Directory.systemTemp),
           jsonStorage: const JsonStorageService(),
         ),
       );

  @override
  Future<List<ProjectEntry>> load() async {
    return List.of(savedProjects);
  }

  @override
  Future<void> save(List<ProjectEntry> projects) async {
    if (failOnSave) {
      throw StateError('Test save failure');
    }

    savedProjects = List.of(projects);
  }
}

// ==================================================
// SECTION: Test Image Picker
// ==================================================

class _TestImagePicker extends ProjectImagePicker {
  @override
  Future<Uint8List?> pick() async {
    return _testImage;
  }
}

// ==================================================
// SECTION: Test Image Processor
// ==================================================

class _TestImageProcessor extends ProjectImageProcessor {
  @override
  Future<Uint8List> process({
    required Uint8List bytes,
    required ProjectImageFormat format,
  }) async {
    return _testImage;
  }
}

// ==================================================
// SECTION: Test Image Service
// ==================================================

class _TestImageService extends ProjectImageService {
  final Map<String, Uint8List> images = {};

  int _nextId = 0;

  _TestImageService() : super(storagePaths: StoragePaths(Directory.systemTemp));

  @override
  Future<String> saveImage({
    required Uint8List bytes,
    required String fileName,
  }) async {
    final path = 'media/projects/image_${_nextId++}/project.png';

    images[path] = bytes;

    return path;
  }

  @override
  Future<Uint8List> readImage(String relativePath) async {
    return images[relativePath]!;
  }

  @override
  Future<void> deleteImage(String relativePath) async {
    images.remove(relativePath);
  }
}
