import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_dimensions.dart';
import '../../../core/theme/app_colors.dart';
import '../../../l10n/app_localizations.dart';
import '../../../shared/widgets/app_text_field.dart';
import '../../personal_data/services/profile_photo_picker.dart';
import '../models/cover_letter.dart';
import '../providers/cover_letter_provider.dart';
import '../services/signature_processor.dart';

// SECTION: Edit a copy until the independent signature save succeeds
class SignatureDialog extends ConsumerStatefulWidget {
  final LetterSignature saved;
  const SignatureDialog({super.key, required this.saved});
  @override
  ConsumerState<SignatureDialog> createState() => _SignatureDialogState();
}

class _SignatureDialogState extends ConsumerState<SignatureDialog> {
  late final name = TextEditingController(text: widget.saved.name);
  late Uint8List? original = widget.saved.original;
  late Uint8List? preview = widget.saved.png;
  late int threshold = widget.saved.threshold;
  late bool missing = widget.saved.missing;
  bool busy = false, invalid = false, saveError = false;

  @override
  void dispose() {
    name.dispose();
    super.dispose();
  }

  Future<void> process({bool pick = false}) async {
    setState(() {
      busy = true;
      saveError = false;
    });
    try {
      if (pick) {
        final selected = await const ProfilePhotoPicker().pick();
        if (selected == null) return;
        original = selected.bytes;
        missing = false;
      }
      final bytes = original!;
      final cutoff = threshold;
      preview = await compute(_process, (bytes, cutoff));
      invalid = false;
    } catch (_) {
      preview = null;
      invalid = true;
    } finally {
      if (mounted) {
        setState(() {
          busy = false;
        });
      }
    }
  }

  static Uint8List _process((Uint8List, int) input) =>
      SignatureProcessor.process(input.$1, input.$2);

  Future<void> save() async {
    setState(() {
      busy = true;
      saveError = false;
    });
    try {
      await ref
          .read(signatureProvider.notifier)
          .save(
            LetterSignature(
              name: name.text.trim(),
              original: original,
              png: preview,
              threshold: threshold,
            ),
          );
      if (mounted) Navigator.pop(context, true);
    } catch (_) {
      if (mounted) {
        setState(() {
          busy = false;
          saveError = true;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    const gap = SizedBox(height: AppDimensions.spacingMd);
    final hasImage = original != null || missing || invalid;
    return PopScope(
      canPop: !busy,
      child: AlertDialog(
        scrollable: true,
        title: Text(l.signatureSettings),
        content: SizedBox(
          width: AppDimensions.formTwoColumnBreakpoint,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(l.signatureHint),
              gap,
              AppTextField(
                label: l.signatureName,
                controller: name,
                enabled: !busy,
              ),
              gap,
              if (preview != null)
                Container(
                  height: AppDimensions.projectDialogImagePreviewHeight,
                  color: AppColors.background,
                  padding: const EdgeInsets.all(AppDimensions.spacingMd),
                  child: Image.memory(
                    preview!,
                    fit: BoxFit.contain,
                    errorBuilder: (_, _, _) => Text(l.signatureMissing),
                  ),
                ),
              if (busy) const LinearProgressIndicator(),
              if (original != null) ...[
                gap,
                Text('${l.signatureThreshold} · $threshold'),
                Slider(
                  min: LetterSignature.minThreshold.toDouble(),
                  max: LetterSignature.maxThreshold.toDouble(),
                  divisions:
                      LetterSignature.maxThreshold -
                      LetterSignature.minThreshold,
                  value: threshold.toDouble(),
                  label: '$threshold',
                  onChanged: busy
                      ? null
                      : (v) => setState(() => threshold = v.round()),
                  onChangeEnd: busy ? null : (_) => process(),
                ),
              ],
              if (saveError || missing || invalid)
                Text(
                  saveError
                      ? l.letterSaveError
                      : missing
                      ? l.signatureMissing
                      : l.signatureError,
                  style: const TextStyle(color: AppColors.error),
                ),
              gap,
              Wrap(
                spacing: AppDimensions.spacingSm,
                children: [
                  OutlinedButton.icon(
                    onPressed: busy ? null : () => process(pick: true),
                    icon: const Icon(Icons.upload_file),
                    label: Text(
                      hasImage ? l.signatureReplace : l.signatureImport,
                    ),
                  ),
                  if (hasImage)
                    TextButton.icon(
                      onPressed: busy
                          ? null
                          : () => setState(() {
                              original = null;
                              preview = null;
                              missing = false;
                              invalid = false;
                            }),
                      icon: const Icon(Icons.delete_outline),
                      label: Text(l.signatureRemove),
                    ),
                ],
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: busy ? null : () => Navigator.pop(context),
            child: Text(l.discardChanges),
          ),
          ElevatedButton(
            onPressed: busy || invalid || missing ? null : save,
            child: Text(l.save),
          ),
        ],
      ),
    );
  }
}
