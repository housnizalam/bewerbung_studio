import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_dimensions.dart';
import '../../../document_engine/components/cover_letter_document.dart';
import '../../../l10n/app_localizations.dart';
import '../../../shared/widgets/app_delete_dialog.dart';
import '../../../shared/widgets/app_list_header.dart';
import '../../../shared/widgets/app_save_toolbar.dart';
import '../models/cover_letter.dart';
import '../providers/cover_letter_provider.dart';
import '../widgets/signature_dialog.dart';

// SECTION: Current cover letter
class CoverLetterPage extends ConsumerWidget {
  const CoverLetterPage({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final letter = ref.watch(coverLetterProvider);
    final signature = ref.watch(signatureProvider);
    final l = AppLocalizations.of(context)!;
    if (letter.hasError || signature.hasError) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(l.letterLoadError),
            TextButton(
              onPressed: () {
                if (letter.hasError) ref.invalidate(coverLetterProvider);
                if (signature.hasError) ref.invalidate(signatureProvider);
              },
              child: Text(l.retry),
            ),
          ],
        ),
      );
    }
    if (!letter.hasValue || !signature.hasValue) {
      return const Center(child: CircularProgressIndicator());
    }
    return _Editor(letter.requireValue, signature.requireValue);
  }
}

class _Editor extends ConsumerStatefulWidget {
  final CoverLetterState letter;
  final LetterSignature signature;
  const _Editor(this.letter, this.signature);
  @override
  ConsumerState<_Editor> createState() => _EditorState();
}

class _EditorState extends ConsumerState<_Editor> {
  late final controller = TextEditingController(text: widget.letter.draft);
  late final company = TextEditingController(text: widget.letter.draftCompany);
  Timer? _timer;
  bool overflow = false;
  bool measurementError = false;

  @override
  void initState() {
    super.initState();
    _check();
  }

  @override
  void didUpdateWidget(_Editor oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (controller.text != widget.letter.draft) {
      controller.text = widget.letter.draft;
    }
    if (company.text != widget.letter.draftCompany) {
      company.text = widget.letter.draftCompany;
    }
    if (oldWidget.letter.draft != widget.letter.draft ||
        oldWidget.signature != widget.signature) {
      _check();
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    controller.dispose();
    company.dispose();
    super.dispose();
  }

  // SECTION: Debounced A4 validation
  void _check() {
    _timer?.cancel();
    final text = widget.letter.draft;
    final signature = widget.signature;
    overflow = false;
    measurementError = false;
    if (text.trim().isEmpty) return;
    _timer = Timer(const Duration(milliseconds: 450), () async {
      bool failed = false, fits = true;
      try {
        fits = await CoverLetterDocument.fits(
          text: text,
          name: signature.name,
          signature: signature.png,
        );
      } catch (_) {
        failed = true;
      }
      if (mounted &&
          text == widget.letter.draft &&
          signature == widget.signature) {
        setState(() {
          overflow = !fits;
          measurementError = failed;
        });
      }
    });
  }

  Future<void> _save() async {
    final l = AppLocalizations.of(context)!;
    try {
      await ref.read(coverLetterProvider.notifier).save();
      if (mounted) _message(l.letterSaved);
    } catch (_) {
      if (mounted) _message(l.letterSaveError);
    }
  }

  void _message(String text) =>
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  Future<void> _discard() async {
    final l = AppLocalizations.of(context)!;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (_) => AppDeleteDialog(
        title: l.discardChangesTitle,
        message: l.discardChangesMessage,
        confirmLabel: l.discardChanges,
      ),
    );
    if (mounted && confirmed == true) {
      ref.read(coverLetterProvider.notifier).discard();
    }
  }

  Future<void> _signature() async {
    final saved = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (_) => SignatureDialog(saved: widget.signature),
    );
    if (mounted && saved == true) {
      _message(AppLocalizations.of(context)!.signatureSaved);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final state = widget.letter;
    final signature = widget.signature;
    const gap = SizedBox(height: AppDimensions.spacingMd);
    return Padding(
      padding: const EdgeInsets.all(AppDimensions.spacingLg),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            maxWidth: AppDimensions.formMaxWidth,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: Card(
                  margin: EdgeInsets.zero,
                  clipBehavior: Clip.antiAlias,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      AppListHeader(
                        title: l.application,
                        icon: Icons.description_outlined,
                      ),
                      Padding(
                        padding: const EdgeInsets.fromLTRB(
                          AppDimensions.spacingMd,
                          AppDimensions.spacingMd,
                          AppDimensions.spacingMd,
                          0,
                        ),
                        child: TextField(
                          controller: company,
                          enabled: !state.saving,
                          decoration: InputDecoration(labelText: l.companyName),
                          onChanged: ref
                              .read(coverLetterProvider.notifier)
                              .editCompany,
                        ),
                      ),
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.all(
                            AppDimensions.spacingMd,
                          ),
                          child: TextField(
                            controller: controller,
                            enabled: !state.saving,
                            expands: true,
                            minLines: null,
                            maxLines: null,
                            keyboardType: TextInputType.multiline,
                            textAlignVertical: TextAlignVertical.top,
                            style: Theme.of(context).textTheme.bodyLarge
                                ?.copyWith(height: 1.5),
                            decoration: InputDecoration(
                              hintText: l.letterHint,
                              hintMaxLines: 4,
                            ),
                            onChanged: ref
                                .read(coverLetterProvider.notifier)
                                .edit,
                          ),
                        ),
                      ),
                      if (signature.missing || overflow || measurementError)
                        Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppDimensions.spacingMd,
                          ),
                          child: Text(
                            signature.missing
                                ? l.signatureMissing
                                : overflow
                                ? l.letterOverflow
                                : l.pdfLoadError,
                            style: TextStyle(
                              color: overflow && !signature.missing
                                  ? AppColors.warning
                                  : AppColors.error,
                            ),
                          ),
                        ),
                      Padding(
                        padding: const EdgeInsets.all(AppDimensions.spacingMd),
                        child: Row(
                          children: [
                            if (signature.png != null) ...[
                              Image.memory(
                                signature.png!,
                                width: AppDimensions.profilePhotoWidth,
                                height: AppDimensions.inputHeight,
                                fit: BoxFit.contain,
                                errorBuilder: (_, _, _) =>
                                    const Icon(Icons.broken_image_outlined),
                              ),
                              const SizedBox(width: AppDimensions.spacingSm),
                            ],
                            Expanded(
                              child: Text(
                                signature.name,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            OutlinedButton.icon(
                              onPressed: _signature,
                              icon: const Icon(Icons.draw_outlined),
                              label: Text(l.signatureSettings),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              gap,
              AppSaveToolbar(
                hasUnsavedChanges: state.dirty,
                isSaving: state.saving,
                unsavedChangesLabel: l.letterUnsaved,
                onSave: _save,
                onDiscard: _discard,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
