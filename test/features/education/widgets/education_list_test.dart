import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:bewerbung_studio/l10n/app_localizations.dart';
import 'package:bewerbung_studio/shared/models/year_month.dart';
import 'package:bewerbung_studio/shared/widgets/app_list_item.dart';
import 'package:bewerbung_studio/shared/widgets/app_list_statistics.dart';

import 'package:bewerbung_studio/features/education/models/education_entry.dart';
import 'package:bewerbung_studio/features/education/models/education_state.dart';
import 'package:bewerbung_studio/features/education/widgets/education_list.dart';

// ==================================================
// SECTION: Education List Tests
// ==================================================

void main() {
  final vocationalTraining = EducationEntry(
    id: 'education-001',
    title: 'Fachinformatiker',
    institution: 'IHK Kassel-Marburg',
    location: 'Kassel',
    startDate: YearMonth(year: 2023, month: 1),
    endDate: YearMonth(year: 2026, month: 1),
  );

  final webDevelopment = EducationEntry(
    id: 'education-002',
    title: 'Webentwicklung',
    institution: 'Muster Akademie',
    startDate: YearMonth(year: 2026, month: 2),
    isActive: false,
  );

  // ==================================================
  // SECTION: Test Helper
  // ==================================================

  Widget createTestWidget({
    required EducationState state,
    Locale locale = const Locale('de'),
    ValueChanged<String>? onToggle,
    ValueChanged<EducationEntry>? onEdit,
    ValueChanged<String>? onDelete,
    void Function(int, int)? onReorder,
  }) {
    return MaterialApp(
      locale: locale,

      localizationsDelegates: AppLocalizations.localizationsDelegates,

      supportedLocales: AppLocalizations.supportedLocales,

      home: Scaffold(
        body: EducationList(
          state: state,
          onToggle: onToggle ?? (_) {},
          onEdit: onEdit ?? (_) {},
          onDelete: onDelete ?? (_) {},
          onReorder: onReorder ?? (_, _) {},
        ),
      ),
    );
  }

  // ==================================================
  // SECTION: Empty List
  // ==================================================

  testWidgets('Displays an empty education list', (tester) async {
    await tester.pumpWidget(
      createTestWidget(state: EducationState.initial([])),
    );

    await tester.pumpAndSettle();

    expect(
      find.text('Noch keine Ausbildungseinträge vorhanden.'),
      findsOneWidget,
    );

    expect(find.byType(AppListStatistics), findsOneWidget);
    expect(find.byType(AppListItem), findsNothing);
  });

  // ==================================================
  // SECTION: Education Information
  // ==================================================

  testWidgets('Displays education entries and their periods', (tester) async {
    await tester.pumpWidget(
      createTestWidget(
        state: EducationState.initial([vocationalTraining, webDevelopment]),
      ),
    );

    await tester.pumpAndSettle();

    expect(find.text('Fachinformatiker'), findsOneWidget);
    expect(find.text('Webentwicklung'), findsOneWidget);

    expect(
      find.text('IHK Kassel-Marburg · Kassel\n01/2023 – 01/2026'),
      findsOneWidget,
    );

    expect(find.text('Muster Akademie\n02/2026 – Heute'), findsOneWidget);

    expect(find.byType(AppListItem), findsNWidgets(2));

    final statistics = tester.widget<AppListStatistics>(
      find.byType(AppListStatistics),
    );

    expect(statistics.totalCount, 2);
    expect(statistics.activeCount, 1);
    expect(statistics.inactiveCount, 1);
  });

  // ==================================================
  // SECTION: English Localization
  // ==================================================

  testWidgets('Displays ongoing education in English', (tester) async {
    await tester.pumpWidget(
      createTestWidget(
        locale: const Locale('en'),
        state: EducationState.initial([webDevelopment]),
      ),
    );

    await tester.pumpAndSettle();

    expect(find.text('Muster Akademie\n02/2026 – Present'), findsOneWidget);

    expect(find.text('Total'), findsOneWidget);
    expect(find.byTooltip('Activate'), findsOneWidget);
  });

  // ==================================================
  // SECTION: Toggle Action
  // ==================================================

  testWidgets('Invokes toggle callbacks with the correct IDs', (tester) async {
    final toggledIds = <String>[];

    await tester.pumpWidget(
      createTestWidget(
        state: EducationState.initial([vocationalTraining, webDevelopment]),

        onToggle: toggledIds.add,
      ),
    );

    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Deaktivieren'));

    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Aktivieren'));

    await tester.pumpAndSettle();

    expect(toggledIds, [vocationalTraining.id, webDevelopment.id]);
  });

  // ==================================================
  // SECTION: Edit and Delete Actions
  // ==================================================

  testWidgets('Invokes edit and delete callbacks', (tester) async {
    EducationEntry? editedEntry;
    String? deletedId;

    await tester.pumpWidget(
      createTestWidget(
        state: EducationState.initial([vocationalTraining]),

        onEdit: (entry) {
          editedEntry = entry;
        },

        onDelete: (id) {
          deletedId = id;
        },
      ),
    );

    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Bearbeiten'));

    await tester.pumpAndSettle();

    expect(editedEntry?.id, vocationalTraining.id);

    await tester.tap(find.byTooltip('Löschen'));

    await tester.pumpAndSettle();

    expect(deletedId, vocationalTraining.id);
  });

  // ==================================================
  // SECTION: Disabled Actions
  // ==================================================

  testWidgets('Disables item actions while saving', (tester) async {
    final state = EducationState.initial([vocationalTraining])
        .copyWith(isSaving: true);

    await tester.pumpWidget(createTestWidget(state: state));

    await tester.pumpAndSettle();

    final item = tester.widget<AppListItem>(find.byType(AppListItem));

    expect(item.enabled, isFalse);

    final buttons = tester.widgetList<IconButton>(find.byType(IconButton));

    expect(buttons.length, 3);

    for (final button in buttons) {
      expect(button.onPressed, isNull);
    }

    final dragHandle = tester.widget<ReorderableDragStartListener>(
      find.byType(ReorderableDragStartListener),
    );

    expect(dragHandle.enabled, isFalse);
  });

  // ==================================================
  // SECTION: Reorder Index Conversion
  // ==================================================

  testWidgets('Converts reorder indices for the notifier', (tester) async {
    int? receivedOldIndex;
    int? receivedNewIndex;

    await tester.pumpWidget(
      createTestWidget(
        state: EducationState.initial([vocationalTraining, webDevelopment]),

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
