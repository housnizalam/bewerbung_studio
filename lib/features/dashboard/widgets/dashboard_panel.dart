import 'package:flutter/material.dart';

import '../../../core/theme/app_dimensions.dart';
import '../../../shared/widgets/app_list_header.dart';

class DashboardPanel extends StatelessWidget {
  final String title;
  final IconData icon;
  final Widget child;

  const DashboardPanel({
    super.key,
    required this.title,
    required this.icon,
    required this.child,
  });

  @override
  Widget build(BuildContext context) => Card(
    clipBehavior: Clip.antiAlias,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppListHeader(title: title, icon: icon),
        Padding(
          padding: const EdgeInsets.all(AppDimensions.spacingMd),
          child: child,
        ),
      ],
    ),
  );
}
