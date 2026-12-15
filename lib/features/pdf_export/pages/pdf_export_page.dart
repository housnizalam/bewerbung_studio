import 'dart:math' as math;
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:pdf/pdf.dart';
import 'package:printing/printing.dart';

import '../../../core/theme/app_dimensions.dart';
import '../../../document_engine/services/pdf_service.dart';
import '../../../document_engine/services/pdf_merge_service.dart';
import '../../../document_engine/services/pdf_export_service.dart';
import '../../../l10n/app_localizations.dart';

// ==================================================
// SECTION: PDF Export Page
// ==================================================

class PdfExportPage extends StatefulWidget {
  const PdfExportPage({super.key});

  @override
  State<PdfExportPage> createState() => _PdfExportPageState();
}

class _PdfExportPageState extends State<PdfExportPage> {
  final _exportService = PdfExportService();

  late final Future<Uint8List> _documentFuture;

  bool _isSaving = false;

  // ==================================================
  // SECTION: Lifecycle
  // ==================================================

  @override
  void initState() {
    super.initState();

    _documentFuture = _generateMergedPrototype();
  }

  // ==================================================
  // SECTION: Merged PDF Prototype
  // ==================================================

  Future<Uint8List> _generateMergedPrototype() async {
    final pdfService = PdfService();
    final mergeService = PdfMergeService();

    final mainDocument = await pdfService.generatePrototype();

    final attachments = <Uint8List>[];

    const attachmentPaths = [
      'assets/documents/prototype_certificate_1.pdf',
      'assets/documents/prototype_certificate_2.pdf',
    ];

    for (final path in attachmentPaths) {
      final data = await rootBundle.load(path);

      attachments.add(
        data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes),
      );
    }

    return mergeService.merge(
      mainDocument: mainDocument,
      attachments: attachments,
    );
  }

  // ==================================================
  // SECTION: Save PDF
  // ==================================================

  Future<void> _savePdf(Uint8List bytes) async {
    if (_isSaving) return;

    setState(() {
      _isSaving = true;
    });

    try {
      final filePath = await _exportService.savePdf(
        bytes: bytes,
        suggestedName: 'Bewerbung.pdf',
      );

      if (!mounted || filePath == null) return;

      final l10n = AppLocalizations.of(context)!;

      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(l10n.pdfSaved)));
    } catch (error) {
      debugPrint('PDF export failed: $error');

      if (!mounted) return;

      final l10n = AppLocalizations.of(context)!;

      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(l10n.pdfSaveError)));
    } finally {
      if (mounted) {
        setState(() {
          _isSaving = false;
        });
      }
    }
  }

  // ==================================================
  // SECTION: Page Content
  // ==================================================

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return FutureBuilder<Uint8List>(
      future: _documentFuture,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return Center(child: Text(l10n.pdfLoadError));
        }

        if (!snapshot.hasData) {
          return Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const CircularProgressIndicator(),
                const SizedBox(height: AppDimensions.spacingMd),
                Text(l10n.pdfLoading),
              ],
            ),
          );
        }

        final bytes = snapshot.data!;

        return Column(
          children: [
            Expanded(child: _buildPreview(bytes)),

            _buildExportToolbar(context, bytes),
          ],
        );
      },
    );
  }

  // ==================================================
  // SECTION: Export Toolbar
  // ==================================================

  Widget _buildExportToolbar(BuildContext context, Uint8List bytes) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);

    return Container(
      color: theme.colorScheme.surface,
      padding: const EdgeInsets.all(AppDimensions.spacingMd),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          ElevatedButton.icon(
            onPressed: _isSaving ? null : () => _savePdf(bytes),

            icon: const Icon(Icons.save_outlined),

            label: Text(l10n.savePdf),
          ),
        ],
      ),
    );
  }

  // ==================================================
  // SECTION: Responsive PDF Preview
  // ==================================================

  Widget _buildPreview(Uint8List bytes) {
    const pageFormat = PdfPageFormat.a4;
    const spacing = AppDimensions.spacingMd;

    return LayoutBuilder(
      builder: (context, constraints) {
        final availableHeight = constraints.maxHeight - (spacing * 2);

        final availableWidth = constraints.maxWidth - (spacing * 2);

        final aspectRatio = pageFormat.width / pageFormat.height;

        final maxPageWidth = math.max(
          1.0,
          math.min(availableWidth, availableHeight * aspectRatio),
        );

        return PdfPreview(
          build: (format) async => bytes,

          initialPageFormat: pageFormat,

          // ==================================================
          // SECTION: Fit Page Layout
          // ==================================================
          maxPageWidth: maxPageWidth,
          dpi: 200,

          padding: EdgeInsets.zero,

          previewPageMargin: const EdgeInsets.all(spacing),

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
