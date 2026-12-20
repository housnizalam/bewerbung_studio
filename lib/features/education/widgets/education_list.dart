import 'package:flutter/material.dart';

import '../../../core/theme/app_dimensions.dart';
import '../../../l10n/app_localizations.dart';
import '../../../shared/formatters/year_month_formatter.dart';
import '../../../shared/widgets/app_list_item.dart';
import '../../../shared/widgets/app_list_statistics.dart';

import '../models/education_entry.dart';
import '../models/education_state.dart';

// ==================================================
// SECTION: Education List
// ==================================================

class EducationList extends StatelessWidget {
  final EducationState state;

  final ValueChanged<String> onToggle;
  final ValueChanged<EducationEntry> onEdit;
  final ValueChanged<String> onDelete;
  final void Function(int oldIndex, int newIndex) onReorder;

  const EducationList({
    super.key,
    required this.state,
    required this.onToggle,
    required this.onEdit,
    required this.onDelete,
    required this.onReorder,
  });

  // ==================================================
  // SECTION: List Layout
  // ==================================================

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final entries = state.draftEntries;

    return ReorderableListView.builder(
      buildDefaultDragHandles: false,

      itemCount: entries.length,

      header: _buildHeader(context),

      // SECTION: Reorder Index Conversion
      onReorderItem: (oldIndex, newIndex) {
        if (state.isSaving) return;

        final originalIndex = newIndex > oldIndex ? newIndex + 1 : newIndex;

        onReorder(oldIndex, originalIndex);
      },

      // SECTION: Drag Cursor
      proxyDecorator: (child, index, animation) {
        return MouseRegion(
          cursor: SystemMouseCursors.grabbing,

          child: Material(color: Colors.transparent, child: child),
        );
      },

      // SECTION: Education Entries
      itemBuilder: (context, index) {
        final entry = entries[index];

        return AppListItem(
          key: ValueKey(entry.id),

          title: entry.title,

          subtitle: _buildSubtitle(entry, l10n),

          isActive: entry.isActive,

          enabled: !state.isSaving,

          reorderIndex: index,

          onToggle: () => onToggle(entry.id),

          onEdit: () => onEdit(entry),

          onDelete: () => onDelete(entry.id),

          toggleTooltip: entry.isActive
              ? l10n.educationDeactivate
              : l10n.educationActivate,

          editTooltip: l10n.educationEdit,

          deleteTooltip: l10n.educationDelete,
        );
      },
    );
  }

  // ==================================================
  // SECTION: List Header & Statistics
  // ==================================================

  Widget _buildHeader(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,

      children: [
        AppListStatistics(
          totalCount: state.totalCount,
          activeCount: state.activeCount,
          inactiveCount: state.inactiveCount,

          totalLabel: l10n.educationTotal,
          activeLabel: l10n.educationActive,
          inactiveLabel: l10n.educationInactive,
        ),

        const SizedBox(height: AppDimensions.spacingLg),

        if (state.draftEntries.isEmpty)
          Padding(
            padding: const EdgeInsets.all(AppDimensions.spacingLg),

            child: Text(
              l10n.educationEmpty,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium,
            ),
          ),
      ],
    );
  }

  // ==================================================
  // SECTION: Education Subtitle
  // ==================================================

  String _buildSubtitle(EducationEntry entry, AppLocalizations l10n) {
    final institutionLine = [
      entry.institution,
      if (entry.location.trim().isNotEmpty) entry.location,
    ].join(' · ');

    final start = entry.startDate.toDisplayString();

    final end = entry.endDate?.toDisplayString() ?? l10n.educationPresent;

    final period = '$start – $end';

    return '$institutionLine\n$period';
  }
}
