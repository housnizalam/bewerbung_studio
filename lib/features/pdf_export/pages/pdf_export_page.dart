import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:pdf/pdf.dart';
import 'package:printing/printing.dart';

import '../../../core/theme/app_dimensions.dart';
import '../../../document_engine/services/pdf_service.dart';

// ==================================================
// SECTION: PDF Export Page
// ==================================================

class PdfExportPage extends StatelessWidget {
  const PdfExportPage({super.key});

  @override
  Widget build(BuildContext context) {
    final pdfService = PdfService();

    const pageFormat = PdfPageFormat.a4;
    const spacing = AppDimensions.spacingMd;

    // ==================================================
    // SECTION: Responsive PDF Preview
    // ==================================================

    return LayoutBuilder(
      builder: (context, constraints) {
        final availableHeight =
            constraints.maxHeight - (spacing * 2);

        final availableWidth =
            constraints.maxWidth - (spacing * 2);

        // Preserve the original A4 aspect ratio.
        final aspectRatio =
            pageFormat.width / pageFormat.height;

        final maxPageWidth = math.max(
          1.0,
          math.min(
            availableWidth,
            availableHeight * aspectRatio,
          ),
        );

        return PdfPreview(
          build: (format) =>
              pdfService.generatePrototype(),

          initialPageFormat: pageFormat,

          // ==================================================
          // SECTION: Fit Page Layout
          // ==================================================

          maxPageWidth: maxPageWidth,

          padding: EdgeInsets.zero,

          previewPageMargin: const EdgeInsets.all(
            spacing,
          ),

          useActions: false,
          canChangePageFormat: false,
          canChangeOrientation: false,
          canDebug: false,

          allowPrinting: false,
          allowSharing: false,
        );
      },
    );
  }
}