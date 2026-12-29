import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:bewerbung_studio/l10n/app_localizations.dart';
import 'package:bewerbung_studio/features/skills/models/skill_category.dart';
import 'package:bewerbung_studio/features/skills/widgets/skill_category_dialog.dart';

// ==================================================
// SECTION: Skill Category Dialog Tests
// ==================================================

void main() {
  const languages = SkillCategory(id: 'cat-lang', name: 'Sprachen');
  const data = SkillCategory(id: 'cat-data', name: 'Daten');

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

  testWidgets('Displays an empty add category dialog', (tester) async {
    await tester.pumpWidget(createTestWidget(const SkillCategoryDialog()));

    await tester.pumpAndSettle();

    expect(find.text('Kategorie hinzufügen'), findsOneWidget);

    final field = tester.widget<TextFormField>(find.byType(TextFormField));

    expect(field.controller?.text, isEmpty);
  });

  // ==================================================
  // SECTION: Edit Dialog
  // ==================================================

  testWidgets('Displays the existing category name when editing', (
    tester,
  ) async {
    await tester.pumpWidget(
      createTestWidget(
        const SkillCategoryDialog(
          category: languages,
          categories: [languages, data],
        ),
      ),
    );

    await tester.pumpAndSettle();

    expect(find.text('Kategorie bearbeiten'), findsOneWidget);

    final field = tester.widget<TextFormField>(find.byType(TextFormField));

    expect(field.controller?.text, 'Sprachen');
  });

  // ==================================================
  // SECTION: Name Validation
  // ==================================================

  testWidgets('Rejects empty category names', (tester) async {
    await tester.pumpWidget(createTestWidget(const SkillCategoryDialog()));

    await tester.pumpAndSettle();

    await tester.tap(find.text('Übernehmen'));
    await tester.pumpAndSettle();

    expect(find.text('Bitte einen Kategorienamen eingeben.'), findsOneWidget);
  });

  testWidgets('Rejects names of other categories', (tester) async {
    await tester.pumpWidget(
      createTestWidget(
        const SkillCategoryDialog(categories: [languages, data]),
      ),
    );

    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextFormField), '  sprachen  ');

    await tester.pumpAndSettle();

    expect(find.text('Diese Kategorie existiert bereits.'), findsOneWidget);
  });

  // ==================================================
  // SECTION: Successful Submission
  // ==================================================

  testWidgets('Returns the trimmed category name', (tester) async {
    String? result;

    await tester.pumpWidget(
      createTestWidget(
        Builder(
          builder: (context) {
            return ElevatedButton(
              onPressed: () async {
                result = await showDialog<String>(
                  context: context,
                  builder: (_) =>
                      const SkillCategoryDialog(categories: [languages]),
                );
              },
              child: const Text('Open Dialog'),
            );
          },
        ),
      ),
    );

    await tester.tap(find.text('Open Dialog'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextFormField), '  Tools  ');

    await tester.tap(find.text('Übernehmen'));
    await tester.pumpAndSettle();

    expect(result, 'Tools');
  });

  testWidgets('Allows keeping the own name while editing', (tester) async {
    String? result;

    await tester.pumpWidget(
      createTestWidget(
        Builder(
          builder: (context) {
            return ElevatedButton(
              onPressed: () async {
                result = await showDialog<String>(
                  context: context,
                  builder: (_) => const SkillCategoryDialog(
                    category: languages,
                    categories: [languages, data],
                  ),
                );
              },
              child: const Text('Open Dialog'),
            );
          },
        ),
      ),
    );

    await tester.tap(find.text('Open Dialog'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Übernehmen'));
    await tester.pumpAndSettle();

    expect(result, 'Sprachen');
    expect(find.text('Diese Kategorie existiert bereits.'), findsNothing);
  });

  // ==================================================
  // SECTION: Cancel Dialog
  // ==================================================

  testWidgets('Returns null when the dialog is cancelled', (tester) async {
    String? result;
    var completed = false;

    await tester.pumpWidget(
      createTestWidget(
        Builder(
          builder: (context) {
            return ElevatedButton(
              onPressed: () async {
                result = await showDialog<String>(
                  context: context,
                  builder: (_) => const SkillCategoryDialog(),
                );

                completed = true;
              },
              child: const Text('Open Dialog'),
            );
          },
        ),
      ),
    );

    await tester.tap(find.text('Open Dialog'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Abbrechen'));
    await tester.pumpAndSettle();

    expect(completed, isTrue);
    expect(result, isNull);
    expect(find.byType(SkillCategoryDialog), findsNothing);
  });
}
