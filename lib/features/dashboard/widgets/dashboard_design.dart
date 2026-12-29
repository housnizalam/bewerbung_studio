import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_dimensions.dart';
import '../../../document_engine/templates/template_registry.dart';
import '../../../l10n/app_localizations.dart';
import '../../design/models/document_design.dart';
import '../../design/providers/design_provider.dart';
import '../../design/widgets/document_color_picker.dart' show colorHex;
import '../../personal_data/providers/personal_data_provider.dart';
import '../providers/dashboard_preview_provider.dart';
import 'dashboard_panel.dart';

class DashboardDesign extends ConsumerWidget {
  final VoidCallback onEdit;

  const DashboardDesign({super.key, required this.onEdit});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final saved = ref.watch(
      designProvider.select((state) => state.whenData((value) => value.saved)),
    );
    return DashboardPanel(
      title: l10n.dashboardDesign,
      icon: Icons.palette_outlined,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          saved.when(
            data: (design) => _SavedDesignDetails(design: design),
            loading: () => const LinearProgressIndicator(),
            error: (_, _) => Text(l10n.designLoadError),
          ),
          const SizedBox(height: AppDimensions.spacingSm),
          OutlinedButton.icon(
            onPressed: onEdit,
            icon: const Icon(Icons.palette_outlined),
            label: Text(l10n.dashboardChangeDesign),
          ),
        ],
      ),
    );
  }
}

class _SavedDesignDetails extends ConsumerWidget {
  final DocumentDesign design;
  const _SavedDesignDetails({required this.design});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final template = TemplateRegistry.resolve(design.templateId);
    final secondaryDefault = TemplateRegistry.palette(
      design.templateId,
    )[DocumentColorRole.secondary];
    final secondary = secondaryDefault == null
        ? null
        : design.colorOverride(DocumentColorRole.secondary) ?? secondaryDefault;
    final cover = switch (design.mode) {
      CoverMode.none => l10n.designNone,
      CoverMode.template => l10n.designGenerated,
      CoverMode.custom => l10n.designCustom,
    };
    final person = ref.watch(personalDataProvider).asData?.value;
    final preview = person == null
        ? null
        : ref.watch(
            dashboardTemplatePreviewProvider((
              design: design,
              person: person,
              language: Localizations.localeOf(context).languageCode,
            )),
          );
    final placeholder = const Center(
      child: Icon(Icons.description_outlined, color: AppColors.textSecondary),
    );
    final bytes = preview?.asData?.value;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Tooltip(
          message: l10n.dashboardTemplateSample,
          child: Container(
            width: AppDimensions.dashboardPreviewWidth,
            height: AppDimensions.dashboardPreviewHeight,
            clipBehavior: Clip.antiAlias,
            decoration: BoxDecoration(
              color: AppColors.fieldSurface,
              border: Border.all(color: AppColors.border),
              borderRadius: BorderRadius.circular(AppDimensions.radiusSm),
            ),
            child: bytes != null
                ? Image.memory(
                    bytes,
                    fit: BoxFit.contain,
                    semanticLabel: l10n.dashboardTemplateSample,
                    errorBuilder: (_, _, _) => placeholder,
                  )
                : placeholder,
          ),
        ),
        const SizedBox(width: AppDimensions.spacingMd),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                template.name,
                style: Theme.of(context).textTheme.headlineMedium,
              ),
              Text(cover, style: Theme.of(context).textTheme.bodySmall),
              if (design.mode == CoverMode.custom && design.cover != null)
                Text(
                  design.cover!.filename,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              const SizedBox(height: AppDimensions.spacingSm),
              _Swatch(label: l10n.designPrimary, value: design.primary),
              if (secondary != null)
                _Swatch(label: l10n.designSecondary, value: secondary),
            ],
          ),
        ),
      ],
    );
  }
}

class _Swatch extends StatelessWidget {
  final String label;
  final int value;
  const _Swatch({required this.label, required this.value});

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: AppDimensions.spacingXs),
    child: Row(
      children: [
        Container(
          width: AppDimensions.spacingMd,
          height: AppDimensions.spacingMd,
          decoration: BoxDecoration(
            color: Color(value),
            border: Border.all(color: AppColors.border),
            borderRadius: BorderRadius.circular(AppDimensions.radiusSm),
          ),
        ),
        const SizedBox(width: AppDimensions.spacingSm),
        Expanded(
          child: Text(
            '$label · #${colorHex(value)}',
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ),
      ],
    ),
  );
}
