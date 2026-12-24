import 'dart:typed_data';

import 'package:flutter/material.dart';

import '../../../core/theme/app_dimensions.dart';
import '../../../l10n/app_localizations.dart';

import '../models/project_image_format.dart';
import '../services/project_image_processor.dart';

// ==================================================
// SECTION: Image Dialog Result
// ==================================================

typedef ProjectImageDialogResult = ({
  Uint8List bytes,
  ProjectImageFormat format,
});

// ==================================================
// SECTION: Project Image Dialog
// ==================================================

class ProjectImageDialog extends StatefulWidget {
  final Uint8List sourceBytes;
  final ProjectImageFormat initialFormat;
  final ProjectImageProcessor processor;

  const ProjectImageDialog({
    super.key,
    required this.sourceBytes,
    this.initialFormat = ProjectImageFormat.landscape,
    this.processor = const ProjectImageProcessor(),
  });

  @override
  State<ProjectImageDialog> createState() => _ProjectImageDialogState();
}

class _ProjectImageDialogState extends State<ProjectImageDialog> {
  late ProjectImageFormat _format;
  late Future<Uint8List> _previewFuture;

  // ==================================================
  // SECTION: Lifecycle
  // ==================================================

  @override
  void initState() {
    super.initState();

    _format = widget.initialFormat;

    _previewFuture = _processImage();
  }

  // ==================================================
  // SECTION: Image Processing
  // ==================================================

  Future<Uint8List> _processImage() {
    return widget.processor.process(bytes: widget.sourceBytes, format: _format);
  }

  void _changeFormat(ProjectImageFormat format) {
    if (_format == format) return;

    setState(() {
      _format = format;

      _previewFuture = _processImage();
    });
  }

  // ==================================================
  // SECTION: Submit Result
  // ==================================================

  void _submit(Uint8List bytes) {
    Navigator.of(context)
        .pop<ProjectImageDialogResult>((bytes: bytes, format: _format));
  }

  // ==================================================
  // SECTION: Dialog Layout
  // ==================================================

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);

    return FutureBuilder<Uint8List>(
      future: _previewFuture,

      builder: (context, snapshot) {
        final isProcessing = snapshot.connectionState != ConnectionState.done;

        final canApply =
            !isProcessing && snapshot.hasData && !snapshot.hasError;

        return AlertDialog(
          scrollable: true,

          title: Text(l10n.projectImageDialogTitle),

          content: SizedBox(
            width: AppDimensions.formTwoColumnBreakpoint,

            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,

              children: [
                _buildFormatSelector(l10n, enabled: !isProcessing),

                const SizedBox(height: AppDimensions.spacingLg),

                _buildPreview(snapshot),

                const SizedBox(height: AppDimensions.spacingMd),

                Text(
                  l10n.projectImageCropHint,
                  style: theme.textTheme.bodySmall,
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),

          // SECTION: Dialog Actions
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text(l10n.dialogCancel),
            ),

            ElevatedButton(
              onPressed: canApply ? () => _submit(snapshot.data!) : null,

              child: Text(l10n.dialogApply),
            ),
          ],
        );
      },
    );
  }

  // ==================================================
  // SECTION: Image Format Selector
  // ==================================================

  Widget _buildFormatSelector(AppLocalizations l10n, {required bool enabled}) {
    return SegmentedButton<ProjectImageFormat>(
      segments: [
        ButtonSegment(
          value: ProjectImageFormat.landscape,
          label: Text(l10n.projectImageLandscape),
          icon: const Icon(Icons.crop_landscape),
        ),

        ButtonSegment(
          value: ProjectImageFormat.portrait,
          label: Text(l10n.projectImagePortrait),
          icon: const Icon(Icons.crop_portrait),
        ),

        ButtonSegment(
          value: ProjectImageFormat.square,
          label: Text(l10n.projectImageSquare),
          icon: const Icon(Icons.crop_square),
        ),
      ],

      selected: {_format},

      showSelectedIcon: false,

      onSelectionChanged: enabled
          ? (selection) => _changeFormat(selection.first)
          : null,
    );
  }

  // ==================================================
  // SECTION: Image Preview
  // ==================================================

  Widget _buildPreview(AsyncSnapshot<Uint8List> snapshot) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;

    return Container(
      height: AppDimensions.projectImagePreviewHeight,

      padding: const EdgeInsets.all(AppDimensions.spacingMd),

      decoration: BoxDecoration(
        color: theme.scaffoldBackgroundColor,

        borderRadius: BorderRadius.circular(AppDimensions.radiusMd),

        border: Border.all(color: theme.colorScheme.outline),
      ),

      child: Center(child: _buildPreviewContent(snapshot, l10n)),
    );
  }

  // ==================================================
  // SECTION: Preview Content States
  // ==================================================

  Widget _buildPreviewContent(
    AsyncSnapshot<Uint8List> snapshot,
    AppLocalizations l10n,
  ) {
    if (snapshot.connectionState != ConnectionState.done) {
      return const CircularProgressIndicator();
    }

    if (snapshot.hasError || !snapshot.hasData) {
      return Text(
        l10n.projectImageProcessError,
        textAlign: TextAlign.center,
        style: TextStyle(color: Theme.of(context).colorScheme.error),
      );
    }

    return AspectRatio(
      aspectRatio: _format.aspectRatio,

      child: ClipRRect(
        borderRadius: BorderRadius.circular(AppDimensions.radiusSm),

        child: Image.memory(snapshot.data!, fit: BoxFit.contain),
      ),
    );
  }
}
