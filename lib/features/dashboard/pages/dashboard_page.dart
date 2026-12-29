import 'package:flutter/material.dart';

import '../../../core/theme/app_dimensions.dart';
import '../../../l10n/app_localizations.dart';
import '../../personal_data/navigation/personal_data_section.dart';
import '../widgets/dashboard_data_overview.dart';
import '../widgets/dashboard_profile.dart';
import '../widgets/dashboard_design.dart';
import '../widgets/dashboard_panel.dart';

class DashboardPage extends StatelessWidget {
  final ValueChanged<PersonalDataSection> openDataSection;
  final VoidCallback openLetter, openDesign, openPreview, exportPdf;

  const DashboardPage({
    super.key,
    required this.openDataSection,
    required this.openLetter,
    required this.openDesign,
    required this.openPreview,
    required this.exportPdf,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    const spacing = AppDimensions.spacingMd;
    const actionStyle = ButtonStyle(
      minimumSize: WidgetStatePropertyAll(
        Size(0, AppDimensions.dashboardActionHeight),
      ),
    );
    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppDimensions.spacingLg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          LayoutBuilder(
            builder: (context, constraints) {
              final profile = DashboardProfile(
                onEdit: () => openDataSection(PersonalDataSection.personal),
              );
              final design = DashboardDesign(onEdit: openDesign);
              if (constraints.maxWidth <
                  AppDimensions.dashboardSplitBreakpoint) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    profile,
                    const SizedBox(height: spacing),
                    design,
                  ],
                );
              }
              return IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(child: profile),
                    const SizedBox(width: spacing),
                    Expanded(child: design),
                  ],
                ),
              );
            },
          ),
          const SizedBox(height: spacing),
          DashboardPanel(
            title: l10n.dashboardQuickActions,
            icon: Icons.bolt_outlined,
            child: LayoutBuilder(
              builder: (context, constraints) {
                const gap = AppDimensions.spacingSm;
                const cell = AppDimensions.dashboardActionWidth;
                final width = constraints.maxWidth;
                final columns = width >= cell * 4 + gap * 3
                    ? 4
                    : width >= cell * 2 + gap
                    ? 2
                    : 1;
                final buttonWidth = (width - (columns - 1) * gap) / columns;
                final actions = [
                  OutlinedButton.icon(
                    style: actionStyle,
                    onPressed: openLetter,
                    icon: const Icon(Icons.edit_note_outlined),
                    label: Text(l10n.dashboardEditLetter),
                  ),
                  OutlinedButton.icon(
                    style: actionStyle,
                    onPressed: openDesign,
                    icon: const Icon(Icons.palette_outlined),
                    label: Text(l10n.dashboardChangeDesign),
                  ),
                  OutlinedButton.icon(
                    style: actionStyle,
                    onPressed: openPreview,
                    icon: const Icon(Icons.preview_outlined),
                    label: Text(l10n.dashboardPreviewApplication),
                  ),
                  ElevatedButton.icon(
                    style: actionStyle,
                    onPressed: exportPdf,
                    icon: const Icon(Icons.download_outlined),
                    label: Text(l10n.exportPdf),
                  ),
                ];
                return Wrap(
                  spacing: gap,
                  runSpacing: gap,
                  children: [
                    for (final action in actions)
                      SizedBox(width: buttonWidth, child: action),
                  ],
                );
              },
            ),
          ),
          const SizedBox(height: spacing),
          DashboardDataOverview(onSection: openDataSection),
        ],
      ),
    );
  }
}
