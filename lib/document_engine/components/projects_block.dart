import '../theme/document_style.dart';

import 'dart:typed_data';

import 'package:pdf/widgets.dart' as pw;

import '../../features/projects/models/project_entry.dart';

import 'project_document_entry.dart';

// ==================================================
// SECTION: Projects Block
// ==================================================

abstract final class ProjectsBlock {
  static List<pw.Widget> build({
    DocumentStyle style = const DocumentStyle(),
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
            pw.SizedBox(height: DocumentStyle.sectionGap),

            pw.Text(style.label('Projekte', 'Projects'), style: style.heading),

            pw.SizedBox(height: 16),

            ProjectDocumentEntry.build(
              style: style,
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
                style: style,
                project: project,

                imageBytes: projectImages[project.id],
              ),
            ),
          ),
    ];
  }
}
