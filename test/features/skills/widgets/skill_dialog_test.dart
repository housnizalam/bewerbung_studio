import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:bewerbung_studio/l10n/app_localizations.dart';
import 'package:bewerbung_studio/features/skills/models/skill.dart';
import 'package:bewerbung_studio/features/skills/widgets/skill_dialog.dart';
import 'package:bewerbung_studio/shared/widgets/app_delete_dialog.dart';

// ==================================================
// SECTION: Skill Dialog Tests
// ==================================================

void main() {
  Widget createTestWidget(Widget child) {
    return MaterialApp(
      locale: const Locale('de'),

      localizationsDelegates: AppLocalizations.localizationsDelegates,

      supportedLocales: AppLocalizations.supportedLocales,

      home: Scaffold(body: child),
    );
  }

  // ==================================================
  // SECTION: Add Dialog
  // ==================================================

  testWidgets('Displays an empty add skill dialog', (tester) async {
    await tester.pumpWidget(createTestWidget(const SkillDialog()));

    await tester.pumpAndSettle();

    expect(find.text('Kenntnis hinzufügen'), findsOneWidget);

    final field = tester.widget<TextFormField>(find.byType(TextFormField));

    expect(field.controller?.text, isEmpty);
  });

  // ==================================================
  // SECTION: Edit Dialog
  // ==================================================

  testWidgets('Displays the existing skill name when editing', (tester) async {
    await tester.pumpWidget(
      createTestWidget(
        const SkillDialog(
          skill: Skill(id: 'skill-001', name: 'Flutter'),
        ),
      ),
    );

    await tester.pumpAndSettle();

    expect(find.text('Kenntnis bearbeiten'), findsOneWidget);

    final field = tester.widget<TextFormField>(find.byType(TextFormField));

    expect(field.controller?.text, 'Flutter');
  });

  // ==================================================
  // SECTION: Name Validation
  // ==================================================

  testWidgets('Rejects empty skill names', (tester) async {
    await tester.pumpWidget(createTestWidget(const SkillDialog()));

    await tester.pumpAndSettle();

    await tester.tap(find.text('Übernehmen'));
    await tester.pumpAndSettle();

    expect(find.text('Bitte eine Bezeichnung eingeben.'), findsOneWidget);
  });

  // ==================================================
  // SECTION: Delete Confirmation
  // ==================================================

  testWidgets('Displays delete confirmation actions', (tester) async {
    await tester.pumpWidget(
      createTestWidget(
        const AppDeleteDialog(
          title: 'Kenntnis löschen?',
          message: 'Flutter löschen?',
        ),
      ),
    );

    await tester.pumpAndSettle();

    expect(find.text('Kenntnis löschen?'), findsOneWidget);

    expect(find.text('Flutter löschen?'), findsOneWidget);

    expect(find.text('Abbrechen'), findsOneWidget);

    expect(find.text('Löschen'), findsOneWidget);
  });
}
