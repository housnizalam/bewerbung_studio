import 'package:flutter/material.dart';

import '../../../l10n/app_localizations.dart';
import '../../../shared/widgets/app_list_statistics.dart';

import '../models/custom_sections_state.dart';

// SECTION: Custom Sections Statistics

class CustomSectionsStatistics extends StatelessWidget {
  final CustomSectionsState state;

  const CustomSectionsStatistics({super.key, required this.state});

  // SECTION: Statistics Layout

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return AppListStatistics(
      totalCount: state.totalCount,
      activeCount: state.activeCount,
      inactiveCount: state.inactiveCount,

      totalLabel: l10n.customSectionsTotal,
      activeLabel: l10n.customSectionsActive,
      inactiveLabel: l10n.customSectionsInactive,
    );
  }
}
