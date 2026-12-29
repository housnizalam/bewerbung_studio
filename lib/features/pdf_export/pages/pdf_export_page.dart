import 'dart:async';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:flutter/material.dart';

import '../../../document_engine/services/certificate_document.dart';

import 'package:pdf/pdf.dart';
import 'package:printing/printing.dart';

import '../../../core/theme/app_dimensions.dart';
import '../../cover_letter/models/cover_letter.dart';
import '../../../document_engine/services/pdf_service.dart';
import '../../../document_engine/services/custom_cover_document.dart';
import '../../design/providers/design_provider.dart';
import '../../design/models/document_design.dart';
import '../../design/widgets/cover_error_message.dart';
import '../services/saved_document.dart';
import '../services/export_filename.dart';
import '../../cover_letter/providers/cover_letter_provider.dart';
import '../../../document_engine/services/pdf_export_service.dart';
import '../../../l10n/app_localizations.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';

// ==================================================
// SECTION: PDF Export Page
// ==================================================

class PdfExportPage extends ConsumerStatefulWidget {
  final bool saveOnOpen;
  final String? initialDirectory;
  const PdfExportPage({
    super.key,
    this.saveOnOpen = false,
    this.initialDirectory,
  });

  @override
  ConsumerState<PdfExportPage> createState() => _PdfExportPageState();
}

final pdfExportServiceProvider = Provider((ref) => PdfExportService());

class _PdfExportPageState extends ConsumerState<PdfExportPage> {
  late bool _savePending = widget.saveOnOpen;

  late Future<GeneratedPdf> _documentFuture;
  String? _pdfLanguage;
  String _suggestedName = 'Bewerbung.pdf';

  bool _isSaving = false;

  // ==================================================
  // SECTION: Lifecycle
  // ==================================================

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final language = Localizations.localeOf(context).languageCode;
    if (_pdfLanguage != language) {
      _pdfLanguage = language;
      _documentFuture = _generateDocument(language);
      if (_savePending) unawaited(_saveWhenReady(_documentFuture));
    }
  }

  // ==================================================
  // SECTION: Saved document export
  // ==================================================

  Future<GeneratedPdf> _generateDocument(String language) async {
    final repo = ref.read(designRepositoryProvider);
    final design = (await ref.read(designProvider.future)).saved;
    if (!mounted) throw StateError('Export closed');
    final data = await loadSavedDocument(ref, language);
    if (!mounted) throw StateError('Export closed');
    final company = (await ref.read(coverLetterProvider.future)).savedCompany;
    if (!mounted) throw StateError('Export closed');
    final certificates = await loadSavedCertificates(ref);
    if (mounted && _pdfLanguage == language) {
      _suggestedName = applicationFilename(
        language: language,
        applicant: data.personalData.fullName,
        company: company,
      );
    }
    final custom = design.mode == CoverMode.custom && design.cover != null
        ? await repo.prepare(design.cover!)
        : null;
    return PdfService().generate(
      data,
      design,
      customPage: custom,
      certificates: certificates,
    );
  }

  // ==================================================
  // SECTION: Save PDF
  // ==================================================
  Future<void> _saveWhenReady(Future<GeneratedPdf> pending) async {
    final GeneratedPdf document;
    try {
      document = await pending;
    } catch (_) {
      // FutureBuilder presents generation errors.
      return;
    }
    if (!mounted || !_savePending || pending != _documentFuture) return;
    _savePending = false;
    await _savePdf(document.bytes);
  }

  Future<void> _savePdf(Uint8List bytes) async {
    if (_isSaving) return;

    setState(() {
      _isSaving = true;
    });

    try {
      final filePath = await ref
          .read(pdfExportServiceProvider)
          .savePdf(
            bytes: bytes,
            suggestedName: _suggestedName,
            initialDirectory: widget.initialDirectory,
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

    return FutureBuilder<GeneratedPdf>(
      key: ValueKey(_pdfLanguage),
      future: _documentFuture,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          final error = snapshot.error;
          if (error is CoverError) {
            return Center(child: Text(coverErrorMessage(l10n, error)));
          }
          if (error is SignatureUnavailable) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(AppDimensions.spacingLg),
                child: Text(l10n.signatureMissing, textAlign: TextAlign.center),
              ),
            );
          }
          return Center(
            child: Text(
              error is CertificateReadException
                  ? '${error.title}\n${l10n.certificateError}'
                  : l10n.pdfLoadError,
            ),
          );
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

        final bytes = snapshot.requireData.bytes;

        return Column(
          children: [
            if (snapshot.requireData.multiple)
              Padding(
                padding: const EdgeInsets.all(AppDimensions.spacingSm),
                child: Text(l10n.letterOverflow, textAlign: TextAlign.center),
              ),
            if (snapshot.requireData.lowContrast)
              Padding(
                padding: const EdgeInsets.all(AppDimensions.spacingSm),
                child: Text(
                  l10n.designContrastWarning,
                  textAlign: TextAlign.center,
                ),
              ),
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
