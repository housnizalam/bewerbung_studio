import 'package:flutter/material.dart';

import '../../core/theme/app_dimensions.dart';

// ==================================================
// SECTION: Responsive Form Row
// ==================================================

class AppFormRow extends StatelessWidget {
  final Widget first;
  final Widget second;

  final int firstFlex;
  final int secondFlex;

  const AppFormRow({
    super.key,
    required this.first,
    required this.second,
    this.firstFlex = 1,
    this.secondFlex = 1,
  });

  // ==================================================
  // SECTION: Responsive Layout
  // ==================================================

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final useHorizontalLayout =
            constraints.maxWidth >= AppDimensions.formTwoColumnBreakpoint;

        if (!useHorizontalLayout) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              first,
              const SizedBox(height: AppDimensions.spacingMd),
              second,
            ],
          );
        }

        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(flex: firstFlex, child: first),

            const SizedBox(width: AppDimensions.spacingMd),

            Expanded(flex: secondFlex, child: second),
          ],
        );
      },
    );
  }
}
