import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:bewerbung_studio/l10n/app_localizations.dart';
import 'package:bewerbung_studio/features/languages/models/language.dart';
import 'package:bewerbung_studio/features/languages/models/language_level.dart';
import 'package:bewerbung_studio/features/languages/widgets/language_dialog.dart';

// ==================================================
// SECTION: Language Dialog Tests
// ==================================================

void main() {
  Widget createTestWidget(Widget child, {Locale locale = const Locale('de')}) {
    return MaterialApp(
      locale: locale,

      localizationsDelegates: AppLocalizations.localizationsDelegates,

      supportedLocales: AppLocalizations.supportedLocales,

      home: Scaffold(body: child),
    );
  }

  // ==================================================
  // SECTION: Add Dialog
  // ==================================================

  testWidgets('Displays an empty add language dialog', (tester) async {
    await tester.pumpWidget(createTestWidget(const LanguageDialog()));

    await tester.pumpAndSettle();

    expect(find.text('Sprache hinzufügen'), findsOneWidget);

    final field = tester.widget<TextFormField>(find.byType(TextFormField));

    expect(field.controller?.text, isEmpty);

    final dropdown = tester.state<FormFieldState<LanguageLevel>>(
      find.byType(DropdownButtonFormField<LanguageLevel>),
    );

    expect(dropdown.value, isNull);
  });

  // ==================================================
  // SECTION: Edit Dialog
  // ==================================================

  testWidgets('Displays existing language name and level', (tester) async {
    await tester.pumpWidget(
      createTestWidget(
        const LanguageDialog(
          language: Language(
            id: 'language-001',
            name: 'Deutsch',
            level: LanguageLevel.b2,
          ),
        ),
      ),
    );

    await tester.pumpAndSettle();

    expect(find.text('Sprache bearbeiten'), findsOneWidget);

    final field = tester.widget<TextFormField>(find.byType(TextFormField));

    expect(field.controller?.text, 'Deutsch');

    final dropdown = tester.state<FormFieldState<LanguageLevel>>(
      find.byType(DropdownButtonFormField<LanguageLevel>),
    );

    expect(dropdown.value, LanguageLevel.b2);
  });

  // ==================================================
  // SECTION: Validation
  // ==================================================

  testWidgets('Rejects an empty language name and level', (tester) async {
    await tester.pumpWidget(createTestWidget(const LanguageDialog()));

    await tester.pumpAndSettle();

    await tester.tap(find.text('Übernehmen'));
    await tester.pumpAndSettle();

    expect(find.text('Bitte eine Sprache eingeben.'), findsOneWidget);

    expect(find.text('Bitte ein Sprachniveau auswählen.'), findsOneWidget);
  });

  // ==================================================
  // SECTION: English Localization
  // ==================================================

  testWidgets('Displays English validation messages', (tester) async {
    await tester.pumpWidget(
      createTestWidget(const LanguageDialog(), locale: const Locale('en')),
    );

    await tester.pumpAndSettle();

    expect(find.text('Add Language'), findsOneWidget);

    final context = tester.element(find.byType(LanguageDialog));

    final l10n = AppLocalizations.of(context)!;

    await tester.tap(find.text(l10n.dialogApply));
    await tester.pumpAndSettle();

    expect(find.text('Please enter a language.'), findsOneWidget);

    expect(find.text('Please select a proficiency level.'), findsOneWidget);
  });

  // ==================================================
  // SECTION: Successful Submission
  // ==================================================

  testWidgets('Returns the selected language name and level', (tester) async {
    LanguageDialogResult? result;

    await tester.pumpWidget(
      createTestWidget(
        Builder(
          builder: (context) {
            return ElevatedButton(
              onPressed: () async {
                result = await showDialog<LanguageDialogResult>(
                  context: context,
                  builder: (_) => const LanguageDialog(),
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

    await tester.enterText(find.byType(TextFormField), '  Deutsch  ');

    await tester.tap(find.byType(DropdownButtonFormField<LanguageLevel>));

    await tester.pumpAndSettle();

    await tester.tap(find.text('B2').last);
    await tester.pumpAndSettle();

    await tester.tap(find.text('Übernehmen'));
    await tester.pumpAndSettle();

    expect(result?.name, 'Deutsch');
    expect(result?.level, LanguageLevel.b2);
  });

  // ==================================================
  // SECTION: Cancel Dialog
  // ==================================================

  testWidgets('Returns null when the dialog is cancelled', (tester) async {
    LanguageDialogResult? result;
    var completed = false;

    await tester.pumpWidget(
      createTestWidget(
        Builder(
          builder: (context) {
            return ElevatedButton(
              onPressed: () async {
                result = await showDialog<LanguageDialogResult>(
                  context: context,
                  builder: (_) => const LanguageDialog(),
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
    expect(find.byType(LanguageDialog), findsNothing);
  });
}
