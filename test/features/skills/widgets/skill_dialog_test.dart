import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:bewerbung_studio/l10n/app_localizations.dart';
import 'package:bewerbung_studio/features/skills/models/skill.dart';
import 'package:bewerbung_studio/features/skills/models/skill_category.dart';
import 'package:bewerbung_studio/features/skills/widgets/skill_dialog.dart';
import 'package:bewerbung_studio/shared/widgets/app_delete_dialog.dart';

// ==================================================
// SECTION: Skill Dialog Tests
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

  String? selectedCategoryKey(WidgetTester tester) {
    return tester
        .state<FormFieldState<String>>(
          find.byType(DropdownButtonFormField<String>),
        )
        .value;
  }

  Future<void> selectCategory(WidgetTester tester, String label) async {
    await tester.tap(find.byType(DropdownButtonFormField<String>));

    await tester.pumpAndSettle();

    await tester.tap(find.text(label).last);

    await tester.pumpAndSettle();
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
  // SECTION: Category Selection
  // ==================================================

  testWidgets('Defaults to no category when adding', (tester) async {
    await tester.pumpWidget(createTestWidget(const SkillDialog()));

    await tester.pumpAndSettle();

    expect(selectedCategoryKey(tester), '');

    expect(find.text('Ohne Kategorie'), findsOneWidget);

    expect(find.text('Kategoriename'), findsNothing);
  });

  testWidgets('Lists configured categories in the dropdown', (tester) async {
    await tester.pumpWidget(
      createTestWidget(const SkillDialog(categories: [languages, data])),
    );

    await tester.pumpAndSettle();

    await tester.tap(find.byType(DropdownButtonFormField<String>));

    await tester.pumpAndSettle();

    expect(find.text('Sprachen'), findsOneWidget);

    expect(find.text('Daten'), findsOneWidget);

    expect(find.text('Neue Kategorie …'), findsOneWidget);
  });

  testWidgets('Preselects the stored category when editing', (tester) async {
    await tester.pumpWidget(
      createTestWidget(
        const SkillDialog(
          skill: Skill(id: 'skill-001', name: 'Dart', categoryId: 'cat-lang'),
          categories: [languages, data],
        ),
      ),
    );

    await tester.pumpAndSettle();

    expect(selectedCategoryKey(tester), 'cat-lang');

    expect(find.text('Sprachen'), findsOneWidget);
  });

  testWidgets('Treats unknown categories as uncategorized', (tester) async {
    await tester.pumpWidget(
      createTestWidget(
        const SkillDialog(
          skill: Skill(
            id: 'skill-001',
            name: 'Dart',
            categoryId: 'cat-missing',
          ),
          categories: [languages],
        ),
      ),
    );

    await tester.pumpAndSettle();

    expect(selectedCategoryKey(tester), '');

    expect(find.text('Ohne Kategorie'), findsOneWidget);
  });

  // ==================================================
  // SECTION: Inline Category Creation
  // ==================================================

  testWidgets('Reveals a category name field for new categories', (
    tester,
  ) async {
    await tester.pumpWidget(
      createTestWidget(const SkillDialog(categories: [languages])),
    );

    await tester.pumpAndSettle();

    await selectCategory(tester, 'Neue Kategorie …');

    expect(find.text('Kategoriename'), findsOneWidget);

    expect(find.byType(TextFormField), findsNWidgets(2));
  });

  testWidgets('Rejects empty and duplicate new category names', (tester) async {
    await tester.pumpWidget(
      createTestWidget(const SkillDialog(categories: [languages])),
    );

    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextFormField).first, 'Dart');

    await selectCategory(tester, 'Neue Kategorie …');

    await tester.tap(find.text('Übernehmen'));
    await tester.pumpAndSettle();

    expect(find.text('Bitte einen Kategorienamen eingeben.'), findsOneWidget);

    await tester.enterText(find.byType(TextFormField).last, 'sprachen');

    await tester.pumpAndSettle();

    expect(find.text('Diese Kategorie existiert bereits.'), findsOneWidget);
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

  // ==================================================
  // SECTION: Successful Submission
  // ==================================================

  testWidgets('Returns the selected category ID', (tester) async {
    SkillDialogResult? result;

    await tester.pumpWidget(
      createTestWidget(
        Builder(
          builder: (context) {
            return ElevatedButton(
              onPressed: () async {
                result = await showDialog<SkillDialogResult>(
                  context: context,
                  builder: (_) =>
                      const SkillDialog(categories: [languages, data]),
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

    await tester.enterText(find.byType(TextFormField).first, '  Dart  ');

    await selectCategory(tester, 'Daten');

    await tester.tap(find.text('Übernehmen'));
    await tester.pumpAndSettle();

    expect(result?.name, 'Dart');
    expect(result?.categoryId, 'cat-data');
    expect(result?.newCategoryName, isNull);
  });

  testWidgets('Returns a new category name without a category ID', (
    tester,
  ) async {
    SkillDialogResult? result;

    await tester.pumpWidget(
      createTestWidget(
        Builder(
          builder: (context) {
            return ElevatedButton(
              onPressed: () async {
                result = await showDialog<SkillDialogResult>(
                  context: context,
                  builder: (_) => const SkillDialog(categories: [languages]),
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

    await tester.enterText(find.byType(TextFormField).first, 'Dart');

    await selectCategory(tester, 'Neue Kategorie …');

    await tester.enterText(find.byType(TextFormField).last, '  Tools  ');

    await tester.tap(find.text('Übernehmen'));
    await tester.pumpAndSettle();

    expect(result?.name, 'Dart');
    expect(result?.categoryId, isNull);
    expect(result?.newCategoryName, 'Tools');
  });

  testWidgets('Returns no category for uncategorized skills', (tester) async {
    SkillDialogResult? result;

    await tester.pumpWidget(
      createTestWidget(
        Builder(
          builder: (context) {
            return ElevatedButton(
              onPressed: () async {
                result = await showDialog<SkillDialogResult>(
                  context: context,
                  builder: (_) => const SkillDialog(categories: [languages]),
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

    await tester.enterText(find.byType(TextFormField).first, 'Git');

    await tester.tap(find.text('Übernehmen'));
    await tester.pumpAndSettle();

    expect(result?.name, 'Git');
    expect(result?.categoryId, '');
    expect(result?.newCategoryName, isNull);
  });

  // ==================================================
  // SECTION: Cancel Dialog
  // ==================================================

  testWidgets('Returns null when the dialog is cancelled', (tester) async {
    SkillDialogResult? result;
    var completed = false;

    await tester.pumpWidget(
      createTestWidget(
        Builder(
          builder: (context) {
            return ElevatedButton(
              onPressed: () async {
                result = await showDialog<SkillDialogResult>(
                  context: context,
                  builder: (_) => const SkillDialog(categories: [languages]),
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
    expect(find.byType(SkillDialog), findsNothing);
  });
}
