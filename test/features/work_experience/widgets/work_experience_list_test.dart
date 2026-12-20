import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:bewerbung_studio/l10n/app_localizations.dart';
import 'package:bewerbung_studio/shared/models/year_month.dart';

import 'package:bewerbung_studio/shared/widgets/app_list_item.dart';
import 'package:bewerbung_studio/shared/widgets/app_list_statistics.dart';

import 'package:bewerbung_studio/features/work_experience/models/work_experience.dart';
import 'package:bewerbung_studio/features/work_experience/models/work_experience_state.dart';
import 'package:bewerbung_studio/features/work_experience/widgets/work_experience_list.dart';

// ==================================================
// SECTION: Work Experience List Tests
// ==================================================

void main() {
  final developer = WorkExperience(
    id: 'experience-001',
    jobTitle: 'Softwareentwickler',
    company: 'Muster GmbH',
    location: 'Kassel',
    startDate: YearMonth(year: 2023, month: 1),
    endDate: YearMonth(year: 2025, month: 3),
  );

  final teacher = WorkExperience(
    id: 'experience-002',
    jobTitle: 'Dozent',
    company: 'Bildungszentrum',
    startDate: YearMonth(year: 2025, month: 4),
    isActive: false,
  );

  // ==================================================
  // SECTION: Test Environment
  // ==================================================

  Widget createTestWidget(Widget child, {Locale locale = const Locale('de')}) {
    return MaterialApp(
      locale: locale,

      localizationsDelegates: AppLocalizations.localizationsDelegates,

      supportedLocales: AppLocalizations.supportedLocales,

      home: Scaffold(body: child),
    );
  }

  // ==================================================
  // SECTION: Empty List
  // ==================================================

  testWidgets('Displays empty state and statistics', (tester) async {
    await tester.pumpWidget(
      createTestWidget(
        WorkExperienceList(
          state: WorkExperienceState.initial([]),
          onToggle: (_) {},
          onReorder: (_, _) {},
        ),
      ),
    );

    await tester.pumpAndSettle();

    expect(
      find.text('Noch keine Berufserfahrungen vorhanden.'),
      findsOneWidget,
    );

    expect(find.byType(AppListStatistics), findsOneWidget);

    expect(find.byType(AppListItem), findsNothing);

    expect(find.text('0'), findsNWidgets(3));
  });

  // ==================================================
  // SECTION: Experience Information
  // ==================================================

  testWidgets('Displays job titles, companies and periods', (tester) async {
    await tester.pumpWidget(
      createTestWidget(
        WorkExperienceList(
          state: WorkExperienceState.initial([developer, teacher]),

          onToggle: (_) {},
          onReorder: (_, _) {},
        ),
      ),
    );

    await tester.pumpAndSettle();

    expect(find.text('Softwareentwickler'), findsOneWidget);

    expect(
      find.text('Muster GmbH · Kassel\n01/2023 – 03/2025'),
      findsOneWidget,
    );

    expect(find.text('Dozent'), findsOneWidget);

    expect(find.text('Bildungszentrum\n04/2025 – Heute'), findsOneWidget);

    final statistics = tester.widget<AppListStatistics>(
      find.byType(AppListStatistics),
    );

    expect(statistics.totalCount, 2);
    expect(statistics.activeCount, 1);
    expect(statistics.inactiveCount, 1);
  });

  // ==================================================
  // SECTION: Item Actions
  // ==================================================

  testWidgets('Invokes toggle, edit and delete callbacks', (tester) async {
    String? toggledId;
    WorkExperience? editedExperience;
    WorkExperience? deletedExperience;

    await tester.pumpWidget(
      createTestWidget(
        WorkExperienceList(
          state: WorkExperienceState.initial([developer]),

          onToggle: (id) {
            toggledId = id;
          },

          onReorder: (_, _) {},

          onEdit: (experience) {
            editedExperience = experience;
          },

          onDelete: (experience) {
            deletedExperience = experience;
          },
        ),
      ),
    );

    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Deaktivieren'));
    await tester.tap(find.byTooltip('Bearbeiten'));
    await tester.tap(find.byTooltip('Löschen'));

    expect(toggledId, developer.id);
    expect(editedExperience?.id, developer.id);
    expect(deletedExperience?.id, developer.id);
  });

  // ==================================================
  // SECTION: Reorder Index Compatibility
  // ==================================================

  testWidgets('Passes compatible reorder indices', (tester) async {
    int? oldPosition;
    int? newPosition;

    await tester.pumpWidget(
      createTestWidget(
        WorkExperienceList(
          state: WorkExperienceState.initial([developer, teacher]),

          onToggle: (_) {},

          onReorder: (oldIndex, newIndex) {
            oldPosition = oldIndex;
            newPosition = newIndex;
          },
        ),
      ),
    );

    await tester.pumpAndSettle();

    final list = tester.widget<ReorderableListView>(
      find.byType(ReorderableListView),
    );

    list.onReorderItem!(0, 1);

    expect(oldPosition, 0);
    expect(newPosition, 2);
  });

  // ==================================================
  // SECTION: Disabled Actions During Save
  // ==================================================

  testWidgets('Disables item actions while saving', (tester) async {
    await tester.pumpWidget(
      createTestWidget(
        WorkExperienceList(
          state: WorkExperienceState.initial([developer])
              .copyWith(isSaving: true),

          onToggle: (_) {},
          onReorder: (_, _) {},
          onEdit: (_) {},
          onDelete: (_) {},
        ),
      ),
    );

    await tester.pumpAndSettle();

    final item = tester.widget<AppListItem>(find.byType(AppListItem));

    expect(item.enabled, isFalse);

    final buttons = tester.widgetList<IconButton>(find.byType(IconButton));

    expect(buttons.length, 3);

    for (final button in buttons) {
      expect(button.onPressed, isNull);
    }
  });

  // ==================================================
  // SECTION: English Localization
  // ==================================================

  testWidgets('Displays current employment in English', (tester) async {
    await tester.pumpWidget(
      createTestWidget(
        WorkExperienceList(
          state: WorkExperienceState.initial([teacher]),
          onToggle: (_) {},
          onReorder: (_, _) {},
        ),

        locale: const Locale('en'),
      ),
    );

    await tester.pumpAndSettle();

    expect(find.text('Bildungszentrum\n04/2025 – Present'), findsOneWidget);

    expect(find.byTooltip('Activate'), findsOneWidget);
  });
}
