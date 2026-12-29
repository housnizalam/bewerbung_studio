import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:bewerbung_studio/l10n/app_localizations.dart';
import 'package:bewerbung_studio/features/skills/models/skill.dart';
import 'package:bewerbung_studio/features/skills/models/skill_category.dart';
import 'package:bewerbung_studio/features/skills/models/skills_state.dart';
import 'package:bewerbung_studio/features/skills/widgets/skills_list.dart';

// ==================================================
// SECTION: Skills List Tests
// ==================================================

void main() {
  const languages = SkillCategory(id: 'cat-lang', name: 'Sprachen');
  const data = SkillCategory(id: 'cat-data', name: 'Daten');

  const dart = Skill(id: 's1', name: 'Dart', categoryId: 'cat-lang');
  const git = Skill(id: 's2', name: 'Git');

  Widget createTestWidget(Widget child) {
    return MaterialApp(
      locale: const Locale('de'),

      localizationsDelegates: AppLocalizations.localizationsDelegates,

      supportedLocales: AppLocalizations.supportedLocales,

      home: Scaffold(body: child),
    );
  }

  Widget list({
    required SkillsState state,
    ValueChanged<SkillCategory>? onRenameCategory,
    ValueChanged<SkillCategory>? onDeleteCategory,
    void Function(SkillCategory category, int delta)? onMoveCategory,
    VoidCallback? onAddCategory,
    SkillReorderCallback? reorder,
  }) {
    return createTestWidget(
      SkillsList(
        state: state,
        onToggle: (_) {},

        onReorder: reorder ?? (oldIndex, newIndex, {String? categoryId}) {},

        onRenameCategory: onRenameCategory,
        onDeleteCategory: onDeleteCategory,
        onMoveCategory: onMoveCategory,
        onAddCategory: onAddCategory,
      ),
    );
  }

  // ==================================================
  // SECTION: Flat Layout
  // ==================================================

  testWidgets('Profiles without categories keep the flat list', (tester) async {
    await tester.pumpWidget(
      list(state: SkillsState.initial(const [dart, git])),
    );

    await tester.pumpAndSettle();

    expect(find.text('Dart'), findsOneWidget);
    expect(find.text('Git'), findsOneWidget);

    expect(find.text('Ohne Kategorie'), findsNothing);
    expect(find.byTooltip('Kategorie bearbeiten'), findsNothing);
    expect(find.byType(ReorderableListView), findsOneWidget);
  });

  // ==================================================
  // SECTION: Grouped Layout
  // ==================================================

  testWidgets('Groups skills under their category headers', (tester) async {
    await tester.pumpWidget(
      list(
        state: SkillsState.initial(
          const [dart, git],
          categories: const [languages],
        ),
      ),
    );

    await tester.pumpAndSettle();

    expect(find.text('Sprachen'), findsOneWidget);
    expect(find.text('Ohne Kategorie'), findsOneWidget);

    expect(find.text('Dart'), findsOneWidget);
    expect(find.text('Git'), findsOneWidget);

    expect(
      tester.getTopLeft(find.text('Sprachen')).dy,
      lessThan(tester.getTopLeft(find.text('Dart')).dy),
    );
  });

  testWidgets('Keeps empty categories and hides an empty uncategorized group', (
    tester,
  ) async {
    await tester.pumpWidget(
      list(
        state: SkillsState.initial(
          const [Skill(id: 's3', name: 'SQL', categoryId: 'cat-data')],
          categories: const [languages, data],
        ),
      ),
    );

    await tester.pumpAndSettle();

    expect(find.text('Sprachen'), findsOneWidget);
    expect(find.text('Daten'), findsOneWidget);

    expect(
      find.text('Noch keine Kenntnisse in dieser Kategorie.'),
      findsOneWidget,
    );

    expect(find.text('Ohne Kategorie'), findsNothing);
  });

  // ==================================================
  // SECTION: Category Actions
  // ==================================================

  testWidgets('Routes category action buttons to their callbacks', (
    tester,
  ) async {
    SkillCategory? renamed;
    SkillCategory? deleted;
    final moves = <(String, int)>[];

    await tester.pumpWidget(
      list(
        state: SkillsState.initial(
          const [dart, git],
          categories: const [languages, data],
        ),
        onRenameCategory: (category) => renamed = category,
        onDeleteCategory: (category) => deleted = category,
        onMoveCategory: (category, delta) => moves.add((category.id, delta)),
      ),
    );

    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Kategorie bearbeiten').first);
    await tester.pumpAndSettle();

    expect(renamed?.id, 'cat-lang');

    await tester.tap(find.byTooltip('Nach unten').first);
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Nach oben').last);
    await tester.pumpAndSettle();

    expect(moves, [('cat-lang', 1), ('cat-data', -1)]);

    await tester.tap(find.byTooltip('Kategorie löschen').last);
    await tester.pumpAndSettle();

    expect(deleted?.id, 'cat-data');
  });

  testWidgets('Disables category actions while saving', (tester) async {
    var calls = 0;

    await tester.pumpWidget(
      list(
        state: SkillsState.initial(
          const [dart],
          categories: const [languages, data],
        ).copyWith(isSaving: true),
        onRenameCategory: (_) => calls++,
        onDeleteCategory: (_) => calls++,
        onMoveCategory: (_, _) => calls++,
      ),
    );

    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Kategorie bearbeiten').first);
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Nach unten').first);
    await tester.pumpAndSettle();

    expect(calls, 0);
  });

  // ==================================================
  // SECTION: Grouped Reorder
  // ==================================================

  testWidgets('Reports group positions when skills are reordered', (
    tester,
  ) async {
    final calls = <(int, int, String?)>[];

    await tester.pumpWidget(
      list(
        state: SkillsState.initial(
          const [
            Skill(id: 's1', name: 'Dart', categoryId: 'cat-lang'),
            Skill(id: 's2', name: 'SQL', categoryId: 'cat-lang'),
          ],
          categories: const [languages],
        ),
        reorder: (oldIndex, newIndex, {String? categoryId}) =>
            calls.add((oldIndex, newIndex, categoryId)),
      ),
    );

    await tester.pumpAndSettle();

    final reorderable = tester.widget<ReorderableListView>(
      find.byType(ReorderableListView),
    );

    reorderable.onReorderItem!(0, 1);

    expect(calls, [(0, 2, 'cat-lang')]);
  });

  // ==================================================
  // SECTION: Add Category Action
  // ==================================================

  testWidgets('Offers the add category action inside the list content', (
    tester,
  ) async {
    var calls = 0;

    await tester.pumpWidget(
      list(
        state: SkillsState.initial(const [dart, git]),
        onAddCategory: () => calls++,
      ),
    );

    await tester.pumpAndSettle();

    await tester.tap(find.text('Kategorie hinzufügen'));
    await tester.pumpAndSettle();

    expect(calls, 1);
  });

  testWidgets('Hides the add category action without a callback', (
    tester,
  ) async {
    await tester.pumpWidget(
      list(
        state: SkillsState.initial(
          const [dart, git],
          categories: const [languages],
        ),
      ),
    );

    await tester.pumpAndSettle();

    expect(find.text('Kategorie hinzufügen'), findsNothing);
  });

  testWidgets('Disables the add category action while saving', (tester) async {
    var calls = 0;

    await tester.pumpWidget(
      list(
        state: SkillsState.initial(const [dart]).copyWith(isSaving: true),
        onAddCategory: () => calls++,
      ),
    );

    await tester.pumpAndSettle();

    await tester.tap(find.text('Kategorie hinzufügen'));
    await tester.pumpAndSettle();

    expect(calls, 0);
  });
}
