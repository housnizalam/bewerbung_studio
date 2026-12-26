import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pdf/pdf.dart';
import 'package:printing/printing.dart';

import '../../../core/theme/app_dimensions.dart';
import '../../../document_engine/services/pdf_service.dart';
import '../../../document_engine/services/custom_cover_document.dart';
import '../../../l10n/app_localizations.dart';
import '../../pdf_export/services/saved_document.dart';
import '../../cover_letter/models/cover_letter.dart';
import '../models/document_design.dart';
import '../providers/design_provider.dart';
import 'cover_error_message.dart';

// SECTION: Real PDF preview with draft design and saved content
class DesignPreview extends ConsumerStatefulWidget {
  final DocumentDesign design;
  final String language;
  const DesignPreview({
    super.key,
    required this.design,
    required this.language,
  });
  @override
  ConsumerState<DesignPreview> createState() => _DesignPreviewState();
}

class _DesignPreviewState extends ConsumerState<DesignPreview> {
  late Future<GeneratedPdf> preview = _render();
  @override
  void didUpdateWidget(DesignPreview old) {
    super.didUpdateWidget(old);
    if (widget.design.mode == CoverMode.custom && widget.design.cover == null) {
      return;
    }
    if (!widget.design.matches(old.design) || widget.language != old.language) {
      preview = _render();
    }
  }

  Future<GeneratedPdf> _render() async {
    final design = widget.design;
    final repo = ref.read(designRepositoryProvider);
    final data = await loadSavedDocument(ref, widget.language);
    final custom = design.mode == CoverMode.custom
        ? await repo.prepare(design.cover!)
        : null;
    return PdfService().generate(data, design, customPage: custom);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    if (widget.design.mode == CoverMode.custom && widget.design.cover == null) {
      return Center(child: Text(l.designMissing));
    }
    return FutureBuilder<GeneratedPdf>(
      key: ObjectKey(widget.design),
      future: preview,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          final error = snapshot.error;
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(AppDimensions.spacingMd),
              child: Text(
                error is CoverError
                    ? coverErrorMessage(l, error)
                    : error is SignatureUnavailable
                    ? l.signatureMissing
                    : l.pdfLoadError,
              ),
            ),
          );
        }
        if (!snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }
        final result = snapshot.requireData;
        return Column(
          children: [
            if (result.lowContrast)
              Padding(
                padding: const EdgeInsets.all(AppDimensions.spacingSm),
                child: Text(
                  l.designContrastWarning,
                  textAlign: TextAlign.center,
                ),
              ),
            Expanded(
              child: PdfPreview(
                key: ObjectKey(result.bytes),
                build: (_) => result.bytes,
                initialPageFormat: PdfPageFormat.a4,
                useActions: false,
                canDebug: false,
                allowPrinting: false,
                allowSharing: false,
                canChangeOrientation: false,
                canChangePageFormat: false,
                dpi: 110,
              ),
            ),
          ],
        );
      },
    );
  }
}
