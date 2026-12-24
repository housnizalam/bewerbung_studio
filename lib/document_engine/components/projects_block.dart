import 'dart:typed_data';

import 'package:pdf/widgets.dart' as pw;

import '../../features/projects/models/project_entry.dart';

import 'project_document_entry.dart';

// ==================================================
// SECTION: Projects Block
// ==================================================

abstract final class ProjectsBlock {
  static List<pw.Widget> build({
    required List<ProjectEntry> projects,
    Map<String, Uint8List> projectImages = const {},
  }) {
    final activeProjects = projects
        .where((project) => project.isActive)
        .toList();

    if (activeProjects.isEmpty) {
      return [];
    }

    return [
      // ==================================================
      // SECTION: Heading & First Project
      // ==================================================

      pw.Inseparable(
        canSpan: false,

        child: pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,

          children: [
            pw.SizedBox(height: 24),

            pw.Text(
              'Projekte',

              style: pw.TextStyle(fontSize: 18, fontWeight: pw.FontWeight.bold),
            ),

            pw.SizedBox(height: 16),

            ProjectDocumentEntry.build(
              project: activeProjects.first,

              imageBytes: projectImages[activeProjects.first.id],
            ),
          ],
        ),
      ),

      // ==================================================
      // SECTION: Remaining Projects
      // ==================================================
      ...activeProjects
          .skip(1)
          .map(
            (project) => pw.Inseparable(
              canSpan: false,

              child: ProjectDocumentEntry.build(
                project: project,

                imageBytes: projectImages[project.id],
              ),
            ),
          ),
    ];
  }
}
