import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:file_selector/file_selector.dart';
import 'package:path/path.dart' as p;
import 'package:printing/printing.dart';

import '../../../core/theme/app_dimensions.dart';
import '../../../document_engine/services/certificate_document.dart';
import '../../../l10n/app_localizations.dart';
import '../../../shared/widgets/app_text_field.dart';
import '../models/certificate.dart';
import '../providers/certificates_provider.dart';
import '../services/certificate_files.dart';

// SECTION: Certificate preview
Future<void> showCertificatePreview(
  BuildContext context,
  WidgetRef ref,
  Certificate item,
) async {
  final files = ref.read(certificateFilesProvider);
  final Uint8List bytes;
  try {
    final document = await CertificateDocument.prepare(
      item.filename,
      await files.read(item),
    );
    bytes = document.bytes;
  } catch (_) {
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppLocalizations.of(context)!.certificateError)),
      );
    }
    return;
  }
  if (!context.mounted) return;
  await showDialog<void>(
    context: context,
    builder: (context) => Dialog.fullscreen(
      child: Scaffold(
        appBar: AppBar(title: Text(item.displayTitle)),
        body: PdfPreview(build: (_) => bytes, useActions: false),
      ),
    ),
  );
}

// SECTION: Certificate editor
class CertificateDialog extends StatefulWidget {
  final Certificate? certificate;
  const CertificateDialog({super.key, this.certificate});
  @override
  State<CertificateDialog> createState() => _CertificateDialogState();
}

class _CertificateDialogState extends State<CertificateDialog> {
  late Certificate? item = widget.certificate;
  late final title = TextEditingController(text: widget.certificate?.title);
  late final issuer = TextEditingController(text: widget.certificate?.issuer);
  late DateTime? date = widget.certificate?.issueDate;
  bool busy = false, failed = false;
  @override
  void dispose() {
    title.dispose();
    issuer.dispose();
    super.dispose();
  }

  Future<void> pick() async {
    setState(() {
      busy = true;
      failed = false;
    });
    try {
      final file = await openFile(
        acceptedTypeGroups: [
          const XTypeGroup(
            label: 'PDF / JPEG / PNG',
            extensions: ['pdf', 'jpg', 'jpeg', 'png'],
          ),
        ],
      );
      if (file == null) return;
      final bytes = await file.readAsBytes();
      await CertificateDocument.prepare(file.name, bytes);
      if (!mounted) return;
      item = Certificate(
        id: item?.id ?? CertificateFiles.newId(),
        filename: file.name,
        fileKey:
            CertificateFiles.newId() + p.extension(file.name).toLowerCase(),
        pendingBytes: bytes,
        isActive: item?.isActive ?? true,
      );
    } catch (_) {
      failed = true;
    } finally {
      if (mounted) {
        setState(() {
          busy = false;
        });
      }
    }
  }

  void submit() {
    final source = item!;
    Navigator.pop(
      context,
      Certificate(
        id: source.id,
        filename: source.filename,
        fileKey: source.fileKey,
        pendingBytes: source.pendingBytes,
        isActive: source.isActive,
        title: title.text.trim(),
        issuer: issuer.text.trim(),
        issueDate: date,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    const gap = SizedBox(height: AppDimensions.spacingMd);
    return AlertDialog(
      scrollable: true,
      title: Text(
        widget.certificate == null
            ? l.certificatesAddTitle
            : l.certificatesEditTitle,
      ),
      content: SizedBox(
        width: AppDimensions.formTwoColumnBreakpoint,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            OutlinedButton.icon(
              onPressed: busy ? null : pick,
              icon: const Icon(Icons.attach_file),
              label: Text(l.certificateFile),
            ),
            if (busy) const LinearProgressIndicator(),
            if (item != null) Text(item!.filename),
            if (failed)
              Text(
                l.certificateError,
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            gap,
            AppTextField(label: l.certificateTitle, controller: title),
            gap,
            AppTextField(label: l.certificateIssuer, controller: issuer),
            gap,
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(l.certificateDate),
              subtitle: Text(
                date == null
                    ? l.selectDate
                    : MaterialLocalizations.of(context).formatMediumDate(date!),
              ),
              leading: const Icon(Icons.calendar_today_outlined),
              trailing: date == null
                  ? null
                  : IconButton(
                      tooltip: l.clearDate,
                      onPressed: () => setState(() => date = null),
                      icon: const Icon(Icons.clear),
                    ),
              onTap: () async {
                final value = await showDatePicker(
                  context: context,
                  initialDate: date ?? DateTime.now(),
                  firstDate: DateTime(1),
                  lastDate: DateTime(9999, 12, 31),
                );
                if (mounted && value != null) setState(() => date = value);
              },
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(l.dialogCancel),
        ),
        ElevatedButton(
          onPressed: busy || item == null ? null : submit,
          child: Text(l.dialogApply),
        ),
      ],
    );
  }
}
