import 'package:file_selector/file_selector.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_dimensions.dart';
import '../../../document_engine/services/custom_cover_document.dart';
import '../../../document_engine/templates/template_registry.dart';
import '../../../l10n/app_localizations.dart';
import '../../../shared/widgets/app_delete_dialog.dart';
import '../../../shared/widgets/app_list_header.dart';
import '../../../shared/widgets/app_save_toolbar.dart';
import '../models/document_design.dart';
import '../providers/design_provider.dart';
import '../widgets/design_preview.dart';
import '../widgets/document_color_picker.dart';
import '../widgets/cover_error_message.dart';

// SECTION: Template, accent and cover controls
class DesignPage extends ConsumerStatefulWidget {
  const DesignPage({super.key});
  @override
  ConsumerState<DesignPage> createState() => _DesignPageState();
}

class _DesignPageState extends ConsumerState<DesignPage> {
  bool importing = false;
  DesignNotifier get notifier => ref.read(designProvider.notifier);
  AppLocalizations get l => AppLocalizations.of(context)!;
  void message(String text) =>
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  Future<void> pick() async {
    setState(() => importing = true);
    try {
      final file = await openFile(
        acceptedTypeGroups: [
          XTypeGroup(
            label: l.designCover,
            extensions: const ['pdf', 'jpg', 'jpeg', 'png'],
          ),
        ],
      );
      if (!mounted || file == null) return;
      final bytes = await file.readAsBytes();
      if (mounted) await notifier.importCover(file.name, bytes);
    } catch (error) {
      if (mounted) {
        message(
          error is CoverError ? coverErrorMessage(l, error) : l.designBadFile,
        );
      }
    } finally {
      if (mounted) setState(() => importing = false);
    }
  }

  Future<void> save() async {
    try {
      await notifier.save();
      if (mounted) message(l.designSaved);
    } catch (error) {
      if (mounted) {
        message(
          error is CoverError ? coverErrorMessage(l, error) : l.designSaveError,
        );
      }
    }
  }

  Future<void> discard() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (_) => AppDeleteDialog(
        title: l.discardChangesTitle,
        message: l.discardChangesMessage,
        confirmLabel: l.discardChanges,
      ),
    );
    if (mounted && confirmed == true) notifier.discard();
  }

  Future<void> color(DocumentColorRole role, int initial) async {
    final value = await showDialog<int>(
      context: context,
      builder: (_) => DocumentColorPicker(initial: initial),
    );
    if (mounted && value != null) notifier.color(value, role: role);
  }

  @override
  Widget build(BuildContext context) {
    return ref
        .watch(designProvider)
        .when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (_, _) => Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(l.designLoadError),
                TextButton(
                  onPressed: () => ref.invalidate(designProvider),
                  child: Text(l.retry),
                ),
              ],
            ),
          ),
          data: (state) {
            final draft = state.draft;
            final busy = state.saving || importing;
            final controls = _controls(draft, busy);
            final preview = _preview(draft);
            return Padding(
              padding: const EdgeInsets.all(AppDimensions.spacingLg),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(
                    child: LayoutBuilder(
                      builder: (_, constraints) =>
                          constraints.maxWidth >=
                              AppDimensions.designSplitBreakpoint
                          ? Row(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                SizedBox(
                                  width: AppDimensions.designControlsWidth,
                                  child: controls,
                                ),
                                const SizedBox(width: AppDimensions.spacingMd),
                                Expanded(child: preview),
                              ],
                            )
                          : Column(
                              children: [
                                Expanded(child: controls),
                                const SizedBox(height: AppDimensions.spacingSm),
                                Expanded(child: preview),
                              ],
                            ),
                    ),
                  ),
                  const SizedBox(height: AppDimensions.spacingMd),
                  AppSaveToolbar(
                    hasUnsavedChanges: state.dirty,
                    isSaving: busy,
                    unsavedChangesLabel: l.designUnsaved,
                    onSave: state.valid ? save : null,
                    onDiscard: discard,
                  ),
                ],
              ),
            );
          },
        );
  }

  // SECTION: Registered templates and color
  List<Widget> _templateAndColor(DocumentDesign draft) => [
    DropdownButtonFormField<String>(
      key: ValueKey(draft.templateId),
      initialValue: draft.templateId,
      decoration: InputDecoration(labelText: l.designTemplate),
      items: [
        for (final template in TemplateRegistry.available)
          DropdownMenuItem(value: template.id, child: Text(template.name)),
      ],
      onChanged: (id) {
        if (id != null) notifier.select(id);
      },
    ),
    const SizedBox(height: AppDimensions.spacingLg),
    Text(l.designColor, style: Theme.of(context).textTheme.titleMedium),
    const SizedBox(height: AppDimensions.spacingSm),
    for (final entry in TemplateRegistry.palette(draft.templateId).entries)
      _colorControl(draft, entry.key, entry.value),
    TextButton.icon(
      onPressed: notifier.resetColor,
      icon: const Icon(Icons.restart_alt),
      label: Text(l.designReset),
    ),
  ];

  Widget _colorControl(
    DocumentDesign draft,
    DocumentColorRole role,
    int fallback,
  ) {
    final chosen = role == DocumentColorRole.primary
        ? draft.primary
        : draft.colorOverride(role);
    final value = chosen ?? fallback;
    final label = switch (role) {
      DocumentColorRole.primary => l.designPrimary,
      DocumentColorRole.secondary => l.designSecondary,
      DocumentColorRole.coverText => l.designCoverText,
      DocumentColorRole.headingText => l.designHeadingText,
      DocumentColorRole.bodyText => l.designBodyText,
    };
    final automatic = chosen == null && role != DocumentColorRole.secondary;
    return Padding(
      padding: const EdgeInsets.only(bottom: AppDimensions.spacingXs),
      child: OutlinedButton.icon(
        key: ValueKey(role),
        onPressed: () => color(role, value),
        icon: CircleAvatar(radius: 10, backgroundColor: Color(value)),
        label: Text(
          [
            '$label  #${colorHex(value)}',
            if (automatic) l.designAutomatic,
          ].join('\n'),
        ),
      ),
    );
  }

  // SECTION: Independent cover selection
  Widget _controls(DocumentDesign draft, bool busy) {
    return Card(
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          AppListHeader(title: l.design, icon: Icons.palette_outlined),
          if (importing) const LinearProgressIndicator(),
          Expanded(
            child: AbsorbPointer(
              absorbing: busy,
              child: ListView(
                padding: const EdgeInsets.all(AppDimensions.spacingMd),
                children: [
                  ..._templateAndColor(draft),
                  const Divider(),
                  Text(
                    l.designCover,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  RadioGroup<CoverMode>(
                    groupValue: draft.mode,
                    onChanged: (mode) {
                      if (mode != null) notifier.mode(mode);
                    },
                    child: Column(
                      children: [
                        for (final mode in [
                          CoverMode.template,
                          CoverMode.custom,
                          CoverMode.none,
                        ])
                          RadioListTile<CoverMode>(
                            value: mode,
                            contentPadding: EdgeInsets.zero,
                            title: Text(switch (mode) {
                              CoverMode.template => l.designGenerated,
                              CoverMode.custom => l.designCustom,
                              CoverMode.none => l.designNone,
                            }),
                          ),
                      ],
                    ),
                  ),
                  if (draft.mode == CoverMode.custom ||
                      draft.cover != null) ...[
                    const Divider(),
                    if (draft.cover != null)
                      Text(
                        draft.cover!.filename,
                        style: Theme.of(context).textTheme.titleSmall,
                      ),
                    Text(
                      l.designTypes,
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                    const SizedBox(height: AppDimensions.spacingSm),
                    Wrap(
                      spacing: AppDimensions.spacingSm,
                      children: [
                        OutlinedButton.icon(
                          onPressed: pick,
                          icon: const Icon(Icons.upload_file),
                          label: Text(
                            draft.cover == null
                                ? l.designImport
                                : l.designReplace,
                          ),
                        ),
                        if (draft.cover != null)
                          TextButton.icon(
                            onPressed: notifier.remove,
                            icon: const Icon(Icons.delete_outline),
                            label: Text(l.designRemove),
                          ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _preview(DocumentDesign draft) {
    return Card(
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          AppListHeader(title: l.designPreview, icon: Icons.preview_outlined),
          Expanded(
            child: DesignPreview(
              design: draft,
              language: Localizations.localeOf(context).languageCode,
            ),
          ),
        ],
      ),
    );
  }
}
