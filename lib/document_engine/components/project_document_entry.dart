import '../theme/document_style.dart';

import 'dart:math' as math;
import 'dart:typed_data';

import 'package:pdf/widgets.dart' as pw;

import '../../features/projects/models/project_entry.dart';

// ==================================================
// SECTION: Project Document Entry
// ==================================================

abstract final class ProjectDocumentEntry {
  // ==================================================
  // SECTION: Prototype Layout
  // ==================================================

  static const double maxImageWidth = 280;
  static const double maxImageHeight = 190;

  static const double entrySpacing = 24;
  static const double contentSpacing = 8;

  // ==================================================
  // SECTION: Build Project Entry
  // ==================================================

  static pw.Widget build({
    DocumentStyle style = const DocumentStyle(),
    required ProjectEntry project,
    Uint8List? imageBytes,
  }) {
    final image = imageFor(project, imageBytes);

    return pw.Container(
      margin: const pw.EdgeInsets.only(bottom: entrySpacing),

      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,

        children: [
          // SECTION: Project Title

          pw.Text(project.title, style: style.subheading),

          // SECTION: Project Description
          if (project.description.trim().isNotEmpty) ...[
            pw.SizedBox(height: contentSpacing),

            pw.Text(project.description, style: DocumentStyle.body),
          ],

          // SECTION: Project Technologies
          if (project.technologies.trim().isNotEmpty) ...[
            pw.SizedBox(height: contentSpacing),

            pw.Text(technologies(project, style), style: DocumentStyle.detail),
          ],

          // SECTION: Project Link
          if (project.projectUrl.trim().isNotEmpty) ...[
            pw.SizedBox(height: contentSpacing),

            _buildProjectLink(project.projectUrl, style),
          ],

          // SECTION: Project Image
          if (image != null) ...[
            pw.SizedBox(height: DocumentStyle.headingGap),

            image,
          ],
        ],
      ),
    );
  }

  // ==================================================
  // SECTION: Project Link
  // ==================================================

  static pw.Widget _buildProjectLink(String url, DocumentStyle style) {
    final text = pw.Text(url, style: style.link);
    return hasWebLink(url) ? pw.UrlLink(destination: url, child: text) : text;
  }

  static bool hasWebLink(String url) {
    final uri = Uri.tryParse(url);
    return uri != null &&
        uri.hasAuthority &&
        (uri.scheme == 'https' || uri.scheme == 'http');
  }

  static String technologies(ProjectEntry project, DocumentStyle style) =>
      '${style.label('Technologien', 'Technologies')}: ${project.technologies}';

  // ==================================================
  // SECTION: Create PDF Image
  // ==================================================

  static pw.Widget? imageFor(
    ProjectEntry project,
    Uint8List? bytes, {
    double heightLimit = maxImageHeight,
    double widthLimit = maxImageWidth,
  }) {
    if (bytes == null || bytes.isEmpty) {
      return null;
    }

    try {
      return _buildImage(
        image: pw.MemoryImage(bytes),
        heightLimit: heightLimit,
        widthLimit: widthLimit,
      );
    } catch (_) {
      // Invalid image data must not prevent text rendering.
      return null;
    }
  }

  // ==================================================
  // SECTION: Responsive Image Dimensions
  // ==================================================

  static pw.Widget _buildImage({
    required pw.ImageProvider image,
    required double heightLimit,
    required double widthLimit,
  }) {
    final aspectRatio = image.width! / image.height!;
    final resolutionWidth = image.width! * .75;
    final width = math.min(
      math.min(widthLimit, resolutionWidth),
      heightLimit * aspectRatio,
    );

    final height = width / aspectRatio;

    return pw.Center(
      child: pw.Image(
        image,

        width: width,
        height: height,

        fit: pw.BoxFit.contain,
      ),
    );
  }
}
