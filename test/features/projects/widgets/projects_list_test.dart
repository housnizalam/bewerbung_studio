import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:bewerbung_studio/l10n/app_localizations.dart';

import 'package:bewerbung_studio/features/projects/models/project_entry.dart';
import 'package:bewerbung_studio/features/projects/widgets/projects_list.dart';

import 'package:bewerbung_studio/shared/widgets/app_list_item.dart';

// ==================================================
// SECTION: Projects List Tests
// ==================================================

void main() {
  final firstProject = ProjectEntry(
    id: 'project-001',
    title: 'Bewerbung Studio',
    technologies: 'Flutter, Dart',
  );

  final secondProject = ProjectEntry(
    id: 'project-002',
    title: 'Take With You',
    technologies: 'React, Node.js',
    isActive: false,
  );

  // ==================================================
  // SECTION: Test Environment
  // ==================================================

  Widget createTestWidget({
    required List<ProjectEntry> projects,
    bool enabled = true,
    ValueChanged<String>? onToggle,
    ValueChanged<ProjectEntry>? onEdit,
    ValueChanged<String>? onDelete,
    void Function(int, int)? onReorder,
  }) {
    return MaterialApp(
      locale: const Locale('de'),

      localizationsDelegates: AppLocalizations.localizationsDelegates,

      supportedLocales: AppLocalizations.supportedLocales,

      home: Scaffold(
        body: SingleChildScrollView(
          child: ProjectsList(
            projects: projects,

            enabled: enabled,

            onToggle: onToggle ?? (_) {},

            onEdit: onEdit ?? (_) {},

            onDelete: onDelete ?? (_) {},

            onReorder: onReorder ?? (_, _) {},
          ),
        ),
      ),
    );
  }

  // ==================================================
  // SECTION: Empty Projects
  // ==================================================

  testWidgets('Displays an empty projects message', (tester) async {
    await tester.pumpWidget(createTestWidget(projects: []));

    await tester.pumpAndSettle();

    expect(find.text('Noch keine Projekte vorhanden.'), findsOneWidget);

    expect(find.byType(AppListItem), findsNothing);
  });

  // ==================================================
  // SECTION: Project Information
  // ==================================================

  testWidgets('Displays project titles and technologies', (tester) async {
    await tester.pumpWidget(
      createTestWidget(projects: [firstProject, secondProject]),
    );

    await tester.pumpAndSettle();

    expect(find.text('Bewerbung Studio'), findsOneWidget);

    expect(find.text('Flutter, Dart'), findsOneWidget);

    expect(find.text('Take With You'), findsOneWidget);

    expect(find.text('React, Node.js'), findsOneWidget);

    expect(find.byType(AppListItem), findsNWidgets(2));
  });

  // ==================================================
  // SECTION: Active State
  // ==================================================

  testWidgets('Displays active and inactive project states', (tester) async {
    await tester.pumpWidget(
      createTestWidget(projects: [firstProject, secondProject]),
    );

    await tester.pumpAndSettle();

    expect(find.byIcon(Icons.toggle_on), findsOneWidget);

    expect(find.byIcon(Icons.toggle_off), findsOneWidget);

    expect(find.byTooltip('Aktivieren'), findsOneWidget);

    expect(find.byTooltip('Deaktivieren'), findsOneWidget);
  });

  // ==================================================
  // SECTION: Project Actions
  // ==================================================

  testWidgets('Invokes project action callbacks', (tester) async {
    String? toggledId;
    String? deletedId;

    ProjectEntry? editedProject;

    await tester.pumpWidget(
      createTestWidget(
        projects: [firstProject],

        onToggle: (id) => toggledId = id,

        onEdit: (project) => editedProject = project,

        onDelete: (id) => deletedId = id,
      ),
    );

    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Deaktivieren'));

    await tester.pumpAndSettle();

    expect(toggledId, firstProject.id);

    await tester.tap(find.byTooltip('Bearbeiten'));

    await tester.pumpAndSettle();

    expect(editedProject, same(firstProject));

    await tester.tap(find.byTooltip('Löschen'));

    await tester.pumpAndSettle();

    expect(deletedId, firstProject.id);
  });

  // ==================================================
  // SECTION: Disabled Projects List
  // ==================================================

  testWidgets('Disables project actions when editing is disabled', (
    tester,
  ) async {
    var callbackCount = 0;

    await tester.pumpWidget(
      createTestWidget(
        projects: [firstProject],

        enabled: false,

        onToggle: (_) => callbackCount++,

        onEdit: (_) => callbackCount++,

        onDelete: (_) => callbackCount++,
      ),
    );

    await tester.pumpAndSettle();

    final buttons = tester.widgetList<IconButton>(find.byType(IconButton));

    expect(buttons, hasLength(3));

    for (final button in buttons) {
      expect(button.onPressed, isNull);
    }

    final dragHandle = tester.widget<ReorderableDragStartListener>(
      find.byType(ReorderableDragStartListener),
    );

    expect(dragHandle.enabled, isFalse);

    expect(callbackCount, 0);
  });

  // ==================================================
  // SECTION: Project Reordering
  // ==================================================

  testWidgets('Converts reorder indices for the project notifier', (
    tester,
  ) async {
    int? receivedOldIndex;
    int? receivedNewIndex;

    await tester.pumpWidget(
      createTestWidget(
        projects: [firstProject, secondProject],

        onReorder: (oldIndex, newIndex) {
          receivedOldIndex = oldIndex;
          receivedNewIndex = newIndex;
        },
      ),
    );

    await tester.pumpAndSettle();

    final list = tester.widget<ReorderableListView>(
      find.byType(ReorderableListView),
    );

    list.onReorderItem!(0, 1);

    expect(receivedOldIndex, 0);
    expect(receivedNewIndex, 2);

    list.onReorderItem!(1, 0);

    expect(receivedOldIndex, 1);
    expect(receivedNewIndex, 0);
  });
}
