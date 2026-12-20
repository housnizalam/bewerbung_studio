import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:bewerbung_studio/l10n/app_localizations.dart';
import 'package:bewerbung_studio/features/languages/models/language.dart';
import 'package:bewerbung_studio/features/languages/models/language_level.dart';
import 'package:bewerbung_studio/features/languages/models/languages_state.dart';
import 'package:bewerbung_studio/features/languages/widgets/languages_list.dart';
import 'package:bewerbung_studio/shared/widgets/app_list_item.dart';
import 'package:bewerbung_studio/shared/widgets/app_list_statistics.dart';

// ==================================================
// SECTION: Languages List Tests
// ==================================================

void main() {
  const german = Language(
    id: 'language-001',
    name: 'Deutsch',
    level: LanguageLevel.b2,
  );

  const arabic = Language(
    id: 'language-002',
    name: 'Arabisch',
    level: LanguageLevel.native,
    isActive: false,
  );

  Widget createTestWidget(Widget child) {
    return MaterialApp(
      locale: const Locale('de'),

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
        LanguagesList(
          state: LanguagesState.initial([]),
          onToggle: (_) {},
          onReorder: (_, _) {},
        ),
      ),
    );

    await tester.pumpAndSettle();

    expect(find.text('Noch keine Sprachen vorhanden.'), findsOneWidget);

    expect(find.byType(AppListStatistics), findsOneWidget);

    expect(find.byType(AppListItem), findsNothing);

    expect(find.text('0'), findsNWidgets(3));
  });

  // ==================================================
  // SECTION: Language Information
  // ==================================================

  testWidgets('Displays language names and localized levels', (tester) async {
    await tester.pumpWidget(
      createTestWidget(
        LanguagesList(
          state: LanguagesState.initial([german, arabic]),
          onToggle: (_) {},
          onReorder: (_, _) {},
        ),
      ),
    );

    await tester.pumpAndSettle();

    expect(find.text('Deutsch'), findsOneWidget);
    expect(find.text('B2'), findsOneWidget);
    expect(find.text('Arabisch'), findsOneWidget);
    expect(find.text('Muttersprache'), findsOneWidget);

    expect(find.byType(AppListItem), findsNWidgets(2));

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
    Language? editedLanguage;
    Language? deletedLanguage;

    await tester.pumpWidget(
      createTestWidget(
        LanguagesList(
          state: LanguagesState.initial([german]),

          onToggle: (id) => toggledId = id,
          onReorder: (_, _) {},

          onEdit: (language) {
            editedLanguage = language;
          },

          onDelete: (language) {
            deletedLanguage = language;
          },
        ),
      ),
    );

    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Deaktivieren'));
    await tester.tap(find.byTooltip('Bearbeiten'));
    await tester.tap(find.byTooltip('Löschen'));

    expect(toggledId, german.id);
    expect(editedLanguage?.id, german.id);
    expect(deletedLanguage?.id, german.id);
  });

  // ==================================================
  // SECTION: Reorder Index Compatibility
  // ==================================================

  testWidgets('Passes compatible reorder indices', (tester) async {
    int? oldPosition;
    int? newPosition;

    await tester.pumpWidget(
      createTestWidget(
        LanguagesList(
          state: LanguagesState.initial([german, arabic]),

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
        LanguagesList(
          state: LanguagesState.initial([german]).copyWith(isSaving: true),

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
}
