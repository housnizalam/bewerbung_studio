import 'dart:math' as math;
import 'dart:typed_data';

import 'package:pdf/pdf.dart';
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
    required ProjectEntry project,
    Uint8List? imageBytes,
  }) {
    final image = _createImage(imageBytes);

    return pw.Container(
      margin: const pw.EdgeInsets.only(bottom: entrySpacing),

      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,

        children: [
          // SECTION: Project Title

          pw.Text(
            project.title,

            style: pw.TextStyle(
              fontSize: 14,
              fontWeight: pw.FontWeight.bold,
              color: PdfColors.blue800,
            ),
          ),

          // SECTION: Project Description
          if (project.description.trim().isNotEmpty) ...[
            pw.SizedBox(height: contentSpacing),

            pw.Text(
              project.description,

              style: const pw.TextStyle(fontSize: 11, lineSpacing: 3),
            ),
          ],

          // SECTION: Project Technologies
          if (project.technologies.trim().isNotEmpty) ...[
            pw.SizedBox(height: contentSpacing),

            pw.Text(
              'Technologien: ${project.technologies}',

              style: const pw.TextStyle(fontSize: 10, color: PdfColors.grey700),
            ),
          ],

          // SECTION: Project Link
          if (project.projectUrl.trim().isNotEmpty) ...[
            pw.SizedBox(height: contentSpacing),

            _buildProjectLink(project.projectUrl),
          ],

          // SECTION: Project Image
          if (image != null) ...[
            pw.SizedBox(height: 12),

            _buildImage(project: project, image: image),
          ],
        ],
      ),
    );
  }

  // ==================================================
  // SECTION: Project Link
  // ==================================================

  static pw.Widget _buildProjectLink(String url) {
    final uri = Uri.tryParse(url);

    final text = pw.Text(
      url,

      style: const pw.TextStyle(fontSize: 10, color: PdfColors.blue800),
    );

    if (uri == null ||
        !uri.hasAuthority ||
        (uri.scheme != 'https' && uri.scheme != 'http')) {
      return text;
    }

    return pw.UrlLink(destination: url, child: text);
  }

  // ==================================================
  // SECTION: Create PDF Image
  // ==================================================

  static pw.MemoryImage? _createImage(Uint8List? bytes) {
    if (bytes == null || bytes.isEmpty) {
      return null;
    }

    try {
      return pw.MemoryImage(bytes);
    } catch (_) {
      // Invalid image data must not prevent text rendering.
      return null;
    }
  }

  // ==================================================
  // SECTION: Responsive Image Dimensions
  // ==================================================

  static pw.Widget _buildImage({
    required ProjectEntry project,
    required pw.ImageProvider image,
  }) {
    final aspectRatio = project.imageFormat.aspectRatio;

    final width = math.min(maxImageWidth, maxImageHeight * aspectRatio);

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
