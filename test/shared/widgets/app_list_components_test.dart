import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:bewerbung_studio/l10n/app_localizations.dart';
import 'package:bewerbung_studio/shared/widgets/app_list_header.dart';
import 'package:bewerbung_studio/shared/widgets/app_list_item.dart';
import 'package:bewerbung_studio/shared/widgets/app_save_toolbar.dart';

// ==================================================
// SECTION: Shared List Components Tests
// ==================================================

void main() {
  // ==================================================
  // SECTION: Test Environment
  // ==================================================

  Widget createTestWidget(Widget child) {
    return MaterialApp(
      locale: const Locale('de'),

      localizationsDelegates: AppLocalizations.localizationsDelegates,

      supportedLocales: AppLocalizations.supportedLocales,

      home: Scaffold(body: child),
    );
  }

  // ==================================================
  // SECTION: Header Test
  // ==================================================

  testWidgets('Displays header title and optional action', (tester) async {
    bool actionCalled = false;

    await tester.pumpWidget(
      createTestWidget(
        AppListHeader(
          title: 'Kenntnisse',
          icon: Icons.list,

          action: TextButton(
            onPressed: () {
              actionCalled = true;
            },
            child: const Text('Hinzufügen'),
          ),
        ),
      ),
    );

    expect(find.text('Kenntnisse'), findsOneWidget);

    await tester.tap(find.text('Hinzufügen'));

    expect(actionCalled, isTrue);
  });

  // ==================================================
  // SECTION: List Item Actions Test
  // ==================================================

  testWidgets('Executes toggle, edit and delete callbacks', (tester) async {
    bool toggleCalled = false;
    bool editCalled = false;
    bool deleteCalled = false;

    await tester.pumpWidget(
      createTestWidget(
        AppListItem(
          title: 'Flutter',

          toggleTooltip: 'Deaktivieren',
          editTooltip: 'Bearbeiten',
          deleteTooltip: 'Löschen',

          onToggle: () {
            toggleCalled = true;
          },

          onEdit: () {
            editCalled = true;
          },

          onDelete: () {
            deleteCalled = true;
          },
        ),
      ),
    );

    await tester.tap(find.byTooltip('Deaktivieren'));

    await tester.tap(find.byTooltip('Bearbeiten'));

    await tester.tap(find.byTooltip('Löschen'));

    expect(toggleCalled, isTrue);
    expect(editCalled, isTrue);
    expect(deleteCalled, isTrue);
  });

  // ==================================================
  // SECTION: Inactive Item Test
  // ==================================================

  testWidgets('Displays inactive items with toggle off icon', (tester) async {
    await tester.pumpWidget(
      createTestWidget(
        AppListItem(
          title: 'WordPress',
          isActive: false,

          toggleTooltip: 'Aktivieren',
          editTooltip: 'Bearbeiten',
          deleteTooltip: 'Löschen',

          onToggle: () {},
          onEdit: () {},
          onDelete: () {},
        ),
      ),
    );

    expect(find.byIcon(Icons.toggle_off), findsOneWidget);

    expect(find.byIcon(Icons.toggle_on), findsNothing);

    expect(find.text('WordPress'), findsOneWidget);
  });

  // ==================================================
  // SECTION: Disabled Save Test
  // ==================================================

  testWidgets('Disables saving when there are no changes', (tester) async {
    await tester.pumpWidget(
      createTestWidget(
        AppSaveToolbar(
          hasUnsavedChanges: false,
          isSaving: false,

          unsavedChangesLabel: 'Nicht gespeicherte Änderungen',

          onSave: () {},
        ),
      ),
    );

    await tester.pumpAndSettle();

    final button = tester.widget<ElevatedButton>(find.byType(ElevatedButton));

    expect(button.onPressed, isNull);
  });

  // ==================================================
  // SECTION: Enabled Save Test
  // ==================================================

  testWidgets('Enables saving when unsaved changes exist', (tester) async {
    bool saveCalled = false;

    await tester.pumpWidget(
      createTestWidget(
        AppSaveToolbar(
          hasUnsavedChanges: true,
          isSaving: false,

          unsavedChangesLabel: 'Nicht gespeicherte Änderungen',

          onSave: () {
            saveCalled = true;
          },
        ),
      ),
    );

    await tester.pumpAndSettle();

    expect(find.text('Nicht gespeicherte Änderungen'), findsOneWidget);

    await tester.tap(find.text('Speichern'));

    expect(saveCalled, isTrue);
  });

  // ==================================================
  // SECTION: Discard Changes Tests
  // ==================================================

  testWidgets('Displays discard button when callback is provided', (
    tester,
  ) async {
    bool discardCalled = false;

    await tester.pumpWidget(
      createTestWidget(
        AppSaveToolbar(
          hasUnsavedChanges: true,
          isSaving: false,

          unsavedChangesLabel: 'Nicht gespeicherte Änderungen',

          onSave: () {},

          onDiscard: () {
            discardCalled = true;
          },
        ),
      ),
    );

    await tester.pumpAndSettle();

    expect(find.text('Verwerfen'), findsOneWidget);

    await tester.tap(find.text('Verwerfen'));

    expect(discardCalled, isTrue);
  });

  testWidgets('Disables discard button when no changes exist', (tester) async {
    await tester.pumpWidget(
      createTestWidget(
        AppSaveToolbar(
          hasUnsavedChanges: false,
          isSaving: false,

          unsavedChangesLabel: 'Nicht gespeicherte Änderungen',

          onSave: () {},
          onDiscard: () {},
        ),
      ),
    );

    await tester.pumpAndSettle();

    final button = tester.widget<OutlinedButton>(find.byType(OutlinedButton));

    expect(button.onPressed, isNull);
  });
}
