import 'dart:typed_data';

import 'package:flutter/material.dart';

import '../../../core/theme/app_dimensions.dart';
import '../../../l10n/app_localizations.dart';
import '../../../shared/widgets/app_text_field.dart';

import '../models/project_entry.dart';
import '../models/project_image_format.dart';
import '../services/project_image_processor.dart';

import 'project_image_dialog.dart';
import 'project_image_section.dart';

// ==================================================
// SECTION: Project Dialog Result
// ==================================================

typedef ProjectDialogResult = ({
  String title,
  String description,
  String technologies,
  String projectUrl,
  String imagePath,
  ProjectImageFormat imageFormat,
  Uint8List? imageBytes,
});

// ==================================================
// SECTION: Project Dialog
// ==================================================

class ProjectDialog extends StatefulWidget {
  final ProjectEntry? project;

  final Uint8List? existingImageBytes;

  final Future<Uint8List?> Function() pickImage;

  final ProjectImageProcessor imageProcessor;

  const ProjectDialog({
    super.key,
    this.project,
    this.existingImageBytes,
    required this.pickImage,
    this.imageProcessor = const ProjectImageProcessor(),
  });

  @override
  State<ProjectDialog> createState() => _ProjectDialogState();
}

class _ProjectDialogState extends State<ProjectDialog> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _titleController;
  late final TextEditingController _descriptionController;
  late final TextEditingController _technologiesController;
  late final TextEditingController _urlController;

  late String _imagePath;
  late ProjectImageFormat _imageFormat;

  Uint8List? _previewBytes;
  Uint8List? _newImageBytes;

  bool _isPicking = false;
  bool _imagePickFailed = false;

  bool get _isEditing => widget.project != null;

  bool get _hasImage => _imagePath.isNotEmpty || _newImageBytes != null;

  // ==================================================
  // SECTION: Lifecycle
  // ==================================================

  @override
  void initState() {
    super.initState();

    final project = widget.project;

    _titleController = TextEditingController(text: project?.title ?? '');

    _descriptionController = TextEditingController(
      text: project?.description ?? '',
    );

    _technologiesController = TextEditingController(
      text: project?.technologies ?? '',
    );

    _urlController = TextEditingController(text: project?.projectUrl ?? '');

    _imagePath = project?.imagePath ?? '';

    _imageFormat = project?.imageFormat ?? ProjectImageFormat.landscape;

    _previewBytes = project?.hasImage == true
        ? widget.existingImageBytes
        : null;
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _technologiesController.dispose();
    _urlController.dispose();

    super.dispose();
  }

  // ==================================================
  // SECTION: Select Project Image
  // ==================================================

  Future<void> _selectImage() async {
    if (_isPicking) return;

    setState(() {
      _isPicking = true;
      _imagePickFailed = false;
    });

    try {
      final sourceBytes = await widget.pickImage();

      if (!mounted || sourceBytes == null) return;

      final result = await showDialog<ProjectImageDialogResult>(
        context: context,

        builder: (_) => ProjectImageDialog(
          sourceBytes: sourceBytes,
          initialFormat: _imageFormat,
          processor: widget.imageProcessor,
        ),
      );

      if (!mounted || result == null) return;

      setState(() {
        _newImageBytes = result.bytes;
        _previewBytes = result.bytes;
        _imageFormat = result.format;

        // A new image will receive its path after applying
        // the project dialog.

        _imagePath = '';
      });
    } catch (error) {
      debugPrint('Project image selection failed: $error');

      if (mounted) {
        setState(() {
          _imagePickFailed = true;
        });
      }
    } finally {
      if (mounted) {
        setState(() {
          _isPicking = false;
        });
      }
    }
  }

  // ==================================================
  // SECTION: Remove Image
  // ==================================================

  void _removeImage() {
    setState(() {
      _imagePath = '';
      _previewBytes = null;
      _newImageBytes = null;
      _imagePickFailed = false;
    });
  }

  // ==================================================
  // SECTION: Submit Dialog
  // ==================================================

  void _submit() {
    if (_isPicking) return;

    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }

    Navigator.of(context).pop<ProjectDialogResult>((
      title: _titleController.text.trim(),
      description: _descriptionController.text.trim(),
      technologies: _technologiesController.text.trim(),
      projectUrl: _urlController.text.trim(),
      imagePath: _imagePath,
      imageFormat: _imageFormat,
      imageBytes: _newImageBytes,
    ));
  }

  // ==================================================
  // SECTION: Dialog Layout
  // ==================================================

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return AlertDialog(
      scrollable: true,

      title: Text(_isEditing ? l10n.projectsEditTitle : l10n.projectsAddTitle),

      content: SizedBox(
        width: AppDimensions.formTwoColumnBreakpoint,

        child: Form(
          key: _formKey,

          autovalidateMode: AutovalidateMode.onUserInteraction,

          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,

            children: [
              ..._buildFields(l10n),

              const SizedBox(height: AppDimensions.spacingLg),

              const Divider(),

              const SizedBox(height: AppDimensions.spacingMd),

              ProjectImageSection(
                imageBytes: _previewBytes,
                hasImage: _hasImage,
                isPicking: _isPicking,
                onSelect: _selectImage,
                onRemove: _removeImage,
              ),

              if (_imagePickFailed) ...[
                const SizedBox(height: AppDimensions.spacingSm),

                Text(
                  l10n.projectImagePickError,

                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                ),
              ],
            ],
          ),
        ),
      ),

      // SECTION: Dialog Actions
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.dialogCancel),
        ),

        ElevatedButton(
          onPressed: _isPicking ? null : _submit,
          child: Text(l10n.dialogApply),
        ),
      ],
    );
  }

  // ==================================================
  // SECTION: Project Form Fields
  // ==================================================

  List<Widget> _buildFields(AppLocalizations l10n) {
    return [
      AppTextField(
        label: l10n.projectName,
        controller: _titleController,

        validator: (value) {
          if (value == null || value.trim().isEmpty) {
            return l10n.projectNameRequired;
          }

          return null;
        },
      ),

      const SizedBox(height: AppDimensions.spacingMd),

      AppTextField(
        label: l10n.projectDescription,
        controller: _descriptionController,
        maxLines: 4,
      ),

      const SizedBox(height: AppDimensions.spacingMd),

      AppTextField(
        label: l10n.projectTechnologies,
        controller: _technologiesController,
      ),

      const SizedBox(height: AppDimensions.spacingMd),

      AppTextField(
        label: l10n.projectUrl,
        controller: _urlController,
        keyboardType: TextInputType.url,
      ),
    ];
  }
}
