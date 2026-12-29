import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;

import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import 'package:bewerbung_studio/features/projects/models/project_entry.dart';
import 'package:bewerbung_studio/features/projects/models/project_image_format.dart';

import 'package:bewerbung_studio/document_engine/components/projects_block.dart';
import 'package:bewerbung_studio/document_engine/components/project_document_entry.dart';
import 'package:bewerbung_studio/document_engine/theme/document_theme.dart';

// ==================================================
// SECTION: Projects Block Tests
// ==================================================

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final testImage = base64Decode(
    'iVBORw0KGgoAAAANSUhEUgAAAAIAAAACCAIAAAD91Jpz'
    'AAAAEElEQVR4nGMwSpkGRAwQCgAfTgSx02E+DwAAAABJRU5ErkJggg==',
  );

  final firstProject = ProjectEntry(
    id: 'project-001',
    title: 'Bewerbung Studio',
    description: 'Desktop-Anwendung für Bewerbungsunterlagen.',
    technologies: 'Flutter, Dart, Riverpod',
    projectUrl: 'https://example.com',
  );

  final secondProject = ProjectEntry(
    id: 'project-002',
    title: 'Take With You',
    imageFormat: ProjectImageFormat.landscape,
    imagePath: 'media/projects/image_test/project.png',
  );

  final inactiveProject = ProjectEntry(
    id: 'project-003',
    title: 'Inactive Project',
    isActive: false,
  );

  test('Full-width project image boxes grow and retain each format ratio', () {
    for (final format in ProjectImageFormat.values) {
      final project = ProjectEntry(
        id: 'image',
        title: 'Image',
        imageFormat: format,
      );
      final source = img.encodePng(
        img.Image(width: (720 * format.aspectRatio).round(), height: 720),
      );
      final legacy =
          ProjectDocumentEntry.imageFor(project, source)! as pw.Center;
      final enlarged =
          ProjectDocumentEntry.imageFor(
                project,
                source,
                widthLimit: 450,
                heightLimit: 295,
              )!
              as pw.Center;
      final before = legacy.child! as pw.Image;
      final after = enlarged.child! as pw.Image;
      expect(after.width!, greaterThan(before.width!));
      expect(after.width!, lessThanOrEqualTo(450));
      expect(after.height!, lessThanOrEqualTo(295));
      expect(after.width! / after.height!, closeTo(format.aspectRatio, .001));
    }
  });

  // ==================================================
  // SECTION: Test PDF Generator
  // ==================================================

  Future<Uint8List> generatePdf({
    required List<ProjectEntry> projects,
    Map<String, Uint8List> images = const {},
    Set<int>? pageNumbers,
    double initialSpacing = 0,
  }) async {
    final theme = await DocumentTheme.create();

    final document = pw.Document();

    document.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,

        theme: theme,

        margin: const pw.EdgeInsets.all(2 * PdfPageFormat.cm),

        maxPages: 30,

        footer: (context) {
          pageNumbers?.add(context.pageNumber);

          return pw.SizedBox(height: 10);
        },

        build: (context) {
          return [
            if (initialSpacing > 0) pw.SizedBox(height: initialSpacing),

            ...ProjectsBlock.build(projects: projects, projectImages: images),
          ];
        },
      ),
    );

    return document.save();
  }

  // ==================================================
  // SECTION: Empty Projects
  // ==================================================

  test('Returns no widgets when projects are empty', () {
    final widgets = ProjectsBlock.build(projects: []);

    expect(widgets, isEmpty);
  });

  // ==================================================
  // SECTION: Inactive Projects
  // ==================================================

  test('Returns no widgets when all projects are inactive', () {
    final widgets = ProjectsBlock.build(projects: [inactiveProject]);

    expect(widgets, isEmpty);
  });

  // ==================================================
  // SECTION: Active Project Filtering
  // ==================================================

  test('Includes only active projects', () {
    final widgets = ProjectsBlock.build(
      projects: [firstProject, inactiveProject, secondProject],
    );

    expect(widgets.length, 2);
  });

  // ==================================================
  // SECTION: Pagination Protection
  // ==================================================

  test('Wraps projects in inseparable widgets', () {
    final widgets = ProjectsBlock.build(
      projects: [firstProject, secondProject],
    );

    expect(widgets.length, 2);

    for (final widget in widgets) {
      expect(widget, isA<pw.Inseparable>());
    }
  });

  // ==================================================
  // SECTION: PDF Without Image
  // ==================================================

  test('Generates a project PDF without images', () async {
    final bytes = await generatePdf(projects: [firstProject]);

    expect(bytes, isNotEmpty);

    expect(String.fromCharCodes(bytes.take(4)), '%PDF');
  });

  // ==================================================
  // SECTION: PDF With Images
  // ==================================================

  test('Generates a project PDF with all image formats', () async {
    final projects = [
      ProjectEntry(
        id: 'landscape',
        title: 'Landscape Project',
        imageFormat: ProjectImageFormat.landscape,
      ),

      ProjectEntry(
        id: 'portrait',
        title: 'Portrait Project',
        imageFormat: ProjectImageFormat.portrait,
      ),

      ProjectEntry(
        id: 'square',
        title: 'Square Project',
        imageFormat: ProjectImageFormat.square,
      ),
    ];

    final bytes = await generatePdf(
      projects: projects,

      images: {
        'landscape': testImage,
        'portrait': testImage,
        'square': testImage,
      },
    );

    expect(bytes, isNotEmpty);

    expect(String.fromCharCodes(bytes.take(4)), '%PDF');
  });

  // ==================================================
  // SECTION: Missing Image
  // ==================================================

  test('Generates a project PDF when an image is missing', () async {
    final bytes = await generatePdf(projects: [secondProject]);

    expect(bytes, isNotEmpty);

    expect(String.fromCharCodes(bytes.take(4)), '%PDF');
  });

  // ==================================================
  // SECTION: Invalid Image
  // ==================================================

  test('Generates a project PDF when image data is invalid', () async {
    final bytes = await generatePdf(
      projects: [secondProject],

      images: {
        secondProject.id: Uint8List.fromList([1, 2, 3]),
      },
    );

    expect(bytes, isNotEmpty);

    expect(String.fromCharCodes(bytes.take(4)), '%PDF');
  });

  // ==================================================
  // SECTION: Multi-Page PDF
  // ==================================================

  test('Generates multiple pages with many projects', () async {
    final pageNumbers = <int>{};

    final projects = List.generate(
      20,
      (index) => firstProject.copyWith(
        id: 'project-$index',

        title: 'Project ${index + 1}',
      ),
    );

    final bytes = await generatePdf(
      projects: projects,
      pageNumbers: pageNumbers,
    );

    expect(bytes, isNotEmpty);

    expect(pageNumbers.length, greaterThan(1));
  });

  // ==================================================
  // SECTION: Move Project To Next Page
  // ==================================================

  test('Moves the first project to the next page when needed', () async {
    final pageNumbers = <int>{};

    final bytes = await generatePdf(
      projects: [secondProject],

      images: {secondProject.id: testImage},

      pageNumbers: pageNumbers,

      initialSpacing: 600,
    );

    expect(bytes, isNotEmpty);

    expect(pageNumbers.length, 2);
  });
}
