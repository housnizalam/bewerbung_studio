import 'package:flutter_test/flutter_test.dart';

import 'package:bewerbung_studio/features/projects/models/project_entry.dart';
import 'package:bewerbung_studio/features/projects/models/project_image_format.dart';

// ==================================================
// SECTION: Project Entry Tests
// ==================================================

void main() {
  final project = ProjectEntry(
    id: 'project-001',
    title: 'Take With You',
    description: 'Transport platform',
    technologies: 'React, Node.js, CouchDB',
    projectUrl: 'https://example.com',
    imagePath: 'media/projects/project-001.jpg',
    imageFormat: ProjectImageFormat.landscape,
  );

  // ==================================================
  // SECTION: Default Values
  // ==================================================

  test('Creates a project with default values', () {
    final entry = ProjectEntry(id: 'project-002', title: 'Team Manager');

    expect(entry.description, isEmpty);
    expect(entry.technologies, isEmpty);
    expect(entry.projectUrl, isEmpty);
    expect(entry.imagePath, isEmpty);
    expect(entry.isActive, isTrue);

    expect(entry.imageFormat, ProjectImageFormat.landscape);
  });

  // ==================================================
  // SECTION: Title Validation
  // ==================================================

  test('Rejects an empty project title', () {
    expect(
      () => ProjectEntry(id: 'project-002', title: '   '),
      throwsArgumentError,
    );
  });

  // ==================================================
  // SECTION: Aspect Ratios
  // ==================================================

  test('Provides the correct aspect ratios', () {
    expect(ProjectImageFormat.landscape.aspectRatio, closeTo(16 / 9, 0.0001));

    expect(ProjectImageFormat.portrait.aspectRatio, closeTo(3 / 4, 0.0001));

    expect(ProjectImageFormat.square.aspectRatio, 1.0);
  });

  // ==================================================
  // SECTION: Image Availability
  // ==================================================

  test('Detects a project without an image', () {
    final entry = ProjectEntry(id: 'project-002', title: 'Team Manager');

    expect(entry.hasImage, isFalse);
  });

  test('Detects a project with an image', () {
    expect(project.hasImage, isTrue);
  });

  // ==================================================
  // SECTION: JSON Serialization
  // ==================================================

  test('Serializes and restores project data', () {
    final json = project.toJson();

    final restored = ProjectEntry.fromJson(json);

    expect(restored.toJson(), equals(project.toJson()));
  });

  // ==================================================
  // SECTION: Missing Optional Properties
  // ==================================================

  test('Supports JSON without optional properties', () {
    final restored = ProjectEntry.fromJson({
      'id': 'project-002',
      'title': 'Team Manager',
    });

    expect(restored.description, isEmpty);
    expect(restored.technologies, isEmpty);
    expect(restored.projectUrl, isEmpty);
    expect(restored.hasImage, isFalse);
    expect(restored.isActive, isTrue);

    expect(restored.imageFormat, ProjectImageFormat.landscape);
  });

  // ==================================================
  // SECTION: Invalid Image Format
  // ==================================================

  test('Rejects invalid stored image formats', () {
    final json = project.toJson();

    json['imageFormat'] = 'invalidFormat';

    expect(() => ProjectEntry.fromJson(json), throwsA(isA<FormatException>()));
  });

  // ==================================================
  // SECTION: Invalid JSON Properties
  // ==================================================

  test('Rejects invalid project data types', () {
    final json = project.toJson();

    json['title'] = 123;

    expect(() => ProjectEntry.fromJson(json), throwsA(isA<FormatException>()));
  });

  // ==================================================
  // SECTION: Immutable Update
  // ==================================================

  test('Updates a project without modifying the original', () {
    final updated = project.copyWith(
      title: 'Updated Project',
      description: 'Updated description',
      technologies: 'Flutter, Dart',
    );

    expect(updated.title, 'Updated Project');
    expect(updated.description, 'Updated description');
    expect(updated.technologies, 'Flutter, Dart');

    expect(updated.id, project.id);
    expect(updated.imagePath, project.imagePath);

    expect(project.title, 'Take With You');
  });

  // ==================================================
  // SECTION: Remove Project Image
  // ==================================================

  test('Supports removing a project image', () {
    final updated = project.copyWith(imagePath: '');

    expect(updated.hasImage, isFalse);
    expect(updated.imagePath, isEmpty);
    expect(project.hasImage, isTrue);
  });

  // ==================================================
  // SECTION: Update Image Format
  // ==================================================

  test('Supports changing the image format', () {
    final updated = project.copyWith(imageFormat: ProjectImageFormat.portrait);

    expect(updated.imageFormat, ProjectImageFormat.portrait);

    expect(project.imageFormat, ProjectImageFormat.landscape);

    expect(updated.imagePath, project.imagePath);
  });

  // ==================================================
  // SECTION: Active State Persistence
  // ==================================================

  test('Preserves the inactive state in JSON', () {
    final inactive = project.copyWith(isActive: false);

    final restored = ProjectEntry.fromJson(inactive.toJson());

    expect(restored.isActive, isFalse);
    expect(project.isActive, isTrue);
  });
}
