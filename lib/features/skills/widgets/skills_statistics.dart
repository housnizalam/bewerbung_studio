import 'package:flutter/material.dart';

import '../../../l10n/app_localizations.dart';
import '../../../shared/widgets/app_list_statistics.dart';

import '../models/skills_state.dart';

// ==================================================
// SECTION: Skills Statistics
// ==================================================

class SkillsStatistics extends StatelessWidget {
  final SkillsState state;

  const SkillsStatistics({super.key, required this.state});

  // ==================================================
  // SECTION: Statistics Layout
  // ==================================================

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return AppListStatistics(
      totalCount: state.totalCount,
      activeCount: state.activeCount,
      inactiveCount: state.inactiveCount,

      totalLabel: l10n.skillsTotal,
      activeLabel: l10n.skillsActive,
      inactiveLabel: l10n.skillsInactive,
    );
  }
}
