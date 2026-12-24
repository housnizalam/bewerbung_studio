import 'package:flutter/material.dart';

import '../../../l10n/app_localizations.dart';
import '../../../shared/widgets/app_list_statistics.dart';

import '../models/certificates_state.dart';

// SECTION: Certificates Statistics

class CertificatesStatistics extends StatelessWidget {
  final CertificatesState state;

  const CertificatesStatistics({super.key, required this.state});

  // SECTION: Statistics Layout

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return AppListStatistics(
      totalCount: state.totalCount,
      activeCount: state.activeCount,
      inactiveCount: state.inactiveCount,

      totalLabel: l10n.certificatesTotal,
      activeLabel: l10n.certificatesActive,
      inactiveLabel: l10n.certificatesInactive,
    );
  }
}
