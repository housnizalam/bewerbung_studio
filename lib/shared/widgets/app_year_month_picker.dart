import 'package:flutter/material.dart';

import '../../core/theme/app_dimensions.dart';
import '../../l10n/app_localizations.dart';

import '../models/year_month.dart';

// ==================================================
// SECTION: Shared Year Month Picker
// ==================================================

class AppYearMonthPicker extends StatefulWidget {
  final String label;
  final YearMonth? initialValue;
  final ValueChanged<YearMonth?> onChanged;

  final bool enabled;

  const AppYearMonthPicker({
    super.key,
    required this.label,
    required this.onChanged,
    this.initialValue,
    this.enabled = true,
  });

  @override
  State<AppYearMonthPicker> createState() => _AppYearMonthPickerState();
}

class _AppYearMonthPickerState extends State<AppYearMonthPicker> {
  static const int _minimumYear = 1924;

  late final int _maximumYear;

  int? _selectedMonth;
  int? _selectedYear;

  // ==================================================
  // SECTION: Lifecycle
  // ==================================================

  @override
  void initState() {
    super.initState();

    _maximumYear = DateTime.now().year;

    _selectedMonth = widget.initialValue?.month;

    final initialYear = widget.initialValue?.year;

    if (initialYear != null &&
        initialYear >= _minimumYear &&
        initialYear <= _maximumYear) {
      _selectedYear = initialYear;
    }
  }

  // ==================================================
  // SECTION: Notify Date Changes
  // ==================================================

  void _notifyChange() {
    final month = _selectedMonth;
    final year = _selectedYear;

    if (month == null || year == null) {
      widget.onChanged(null);
      return;
    }

    widget.onChanged(YearMonth(year: year, month: month));
  }

  // ==================================================
  // SECTION: Picker Layout
  // ==================================================

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,

      mainAxisSize: MainAxisSize.min,

      children: [
        Text(widget.label, style: theme.textTheme.titleSmall),

        const SizedBox(height: AppDimensions.spacingSm),

        Row(
          crossAxisAlignment: CrossAxisAlignment.start,

          children: [
            Expanded(child: _buildMonthSelector(context)),

            const SizedBox(width: AppDimensions.spacingMd),

            Expanded(child: _buildYearSelector(context)),
          ],
        ),
      ],
    );
  }

  // ==================================================
  // SECTION: Month Selector
  // ==================================================

  Widget _buildMonthSelector(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return DropdownButtonFormField<int>(
      // Recreate the form field when enabled changes
      // to remove previous validation errors.

      key: ValueKey('year-month-picker-month-${widget.enabled}'),

      initialValue: _selectedMonth,

      isExpanded: true,

      decoration: InputDecoration(
        labelText: l10n.yearMonthPickerMonth,
        enabled: widget.enabled,
      ),

      items: List.generate(12, (index) {
        final month = index + 1;

        return DropdownMenuItem<int>(
          value: month,

          child: Text(month.toString().padLeft(2, '0')),
        );
      }),

      onChanged: widget.enabled
          ? (value) {
              _selectedMonth = value;

              _notifyChange();
            }
          : null,

      validator: (value) {
        if (!widget.enabled) return null;

        if (value == null) {
          return l10n.yearMonthPickerMonthRequired;
        }

        return null;
      },
    );
  }

  // ==================================================
  // SECTION: Year Selector
  // ==================================================

  Widget _buildYearSelector(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return DropdownButtonFormField<int>(
      key: ValueKey('year-month-picker-year-${widget.enabled}'),

      initialValue: _selectedYear,

      isExpanded: true,

      decoration: InputDecoration(
        labelText: l10n.yearMonthPickerYear,
        enabled: widget.enabled,
      ),

      items: [
        for (var year = _maximumYear; year >= _minimumYear; year--)
          DropdownMenuItem<int>(value: year, child: Text(year.toString())),
      ],

      onChanged: widget.enabled
          ? (value) {
              _selectedYear = value;

              _notifyChange();
            }
          : null,

      validator: (value) {
        if (!widget.enabled) return null;

        if (value == null) {
          return l10n.yearMonthPickerYearRequired;
        }

        return null;
      },
    );
  }
}
