import 'package:flutter/material.dart';

import '../../core/theme/app_dimensions.dart';
import 'app_list_header.dart';

// ==================================================
// SECTION: Shared Form Section
// ==================================================

class AppFormSection extends StatelessWidget {
  final String title;
  final IconData? icon;
  final Widget child;

  const AppFormSection({
    super.key,
    required this.title,
    required this.child,
    this.icon,
  });

  // ==================================================
  // SECTION: Section Layout
  // ==================================================

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,

      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,

        children: [
          // ==================================================
          // SECTION: Section Header
          // ==================================================

          AppListHeader(title: title, icon: icon),

          // ==================================================
          // SECTION: Section Content
          // ==================================================
          Padding(
            padding: const EdgeInsets.all(AppDimensions.spacingLg),
            child: child,
          ),
        ],
      ),
    );
  }
}
