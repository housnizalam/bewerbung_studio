import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:bewerbung_studio/l10n/app_localizations.dart';
import 'package:bewerbung_studio/shared/models/year_month.dart';
import 'package:bewerbung_studio/shared/widgets/app_year_month_picker.dart';

// ==================================================
// SECTION: App Year Month Picker Tests
// ==================================================

void main() {
  final monthFinder = find.byKey(
    const ValueKey('year-month-picker-month-true'),
  );

  final yearFinder = find.byKey(const ValueKey('year-month-picker-year-true'));

  Widget createTestWidget(Widget child, {Locale locale = const Locale('de')}) {
    return MaterialApp(
      locale: locale,

      localizationsDelegates: AppLocalizations.localizationsDelegates,

      supportedLocales: AppLocalizations.supportedLocales,

      home: Scaffold(body: child),
    );
  }

  // ==================================================
  // SECTION: Empty Picker
  // ==================================================

  testWidgets('Displays an empty year month picker', (tester) async {
    await tester.pumpWidget(
      createTestWidget(AppYearMonthPicker(label: 'Beginn', onChanged: (_) {})),
    );

    await tester.pumpAndSettle();

    expect(find.text('Beginn'), findsOneWidget);
    expect(find.text('Monat'), findsOneWidget);
    expect(find.text('Jahr'), findsOneWidget);

    expect(tester.state<FormFieldState<int>>(monthFinder).value, isNull);

    expect(tester.state<FormFieldState<int>>(yearFinder).value, isNull);
  });

  // ==================================================
  // SECTION: Initial Date
  // ==================================================

  testWidgets('Displays the initial month and year', (tester) async {
    await tester.pumpWidget(
      createTestWidget(
        AppYearMonthPicker(
          label: 'Beginn',

          initialValue: YearMonth(year: 2025, month: 3),

          onChanged: (_) {},
        ),
      ),
    );

    await tester.pumpAndSettle();

    expect(tester.state<FormFieldState<int>>(monthFinder).value, 3);

    expect(tester.state<FormFieldState<int>>(yearFinder).value, 2025);
  });

  // ==================================================
  // SECTION: Date Selection
  // ==================================================

  testWidgets('Returns a valid year month after selection', (tester) async {
    YearMonth? result;

    final currentYear = DateTime.now().year;

    await tester.pumpWidget(
      createTestWidget(
        AppYearMonthPicker(
          label: 'Beginn',
          onChanged: (value) => result = value,
        ),
      ),
    );

    await tester.tap(monthFinder);
    await tester.pumpAndSettle();

    await tester.tap(find.text('03').last);
    await tester.pumpAndSettle();

    await tester.tap(yearFinder);
    await tester.pumpAndSettle();

    await tester.tap(find.text(currentYear.toString()).last);

    await tester.pumpAndSettle();

    expect(result, YearMonth(year: currentYear, month: 3));
  });

  // ==================================================
  // SECTION: Required Field Validation
  // ==================================================

  testWidgets('Rejects an empty month and year', (tester) async {
    final formKey = GlobalKey<FormState>();

    await tester.pumpWidget(
      createTestWidget(
        Form(
          key: formKey,

          child: AppYearMonthPicker(label: 'Beginn', onChanged: (_) {}),
        ),
      ),
    );

    expect(formKey.currentState!.validate(), isFalse);

    await tester.pumpAndSettle();

    expect(find.text('Bitte einen Monat auswählen.'), findsOneWidget);

    expect(find.text('Bitte ein Jahr auswählen.'), findsOneWidget);
  });

  // ==================================================
  // SECTION: Year Range Protection
  // ==================================================

  testWidgets('Does not offer future years', (tester) async {
    await tester.pumpWidget(
      createTestWidget(AppYearMonthPicker(label: 'Beginn', onChanged: (_) {})),
    );

    final dropdown = tester.widget<DropdownButton<int>>(
      find.descendant(
        of: yearFinder,
        matching: find.byType(DropdownButton<int>),
      ),
    );

    final years = dropdown.items!.map((item) => item.value).toList();

    final currentYear = DateTime.now().year;

    expect(years.first, currentYear);
    expect(years.last, 1924);

    expect(years, isNot(contains(currentYear + 1)));
  });

  // ==================================================
  // SECTION: Incomplete Date
  // ==================================================

  testWidgets('Returns null while the date is incomplete', (tester) async {
    YearMonth? result;
    var callbackCalled = false;

    await tester.pumpWidget(
      createTestWidget(
        AppYearMonthPicker(
          label: 'Beginn',

          onChanged: (value) {
            callbackCalled = true;
            result = value;
          },
        ),
      ),
    );

    await tester.tap(monthFinder);
    await tester.pumpAndSettle();

    await tester.tap(find.text('03').last);
    await tester.pumpAndSettle();

    expect(callbackCalled, isTrue);
    expect(result, isNull);
  });

  // ==================================================
  // SECTION: Disabled Picker
  // ==================================================

  testWidgets('Skips validation when the picker is disabled', (tester) async {
    final formKey = GlobalKey<FormState>();

    await tester.pumpWidget(
      createTestWidget(
        Form(
          key: formKey,

          child: AppYearMonthPicker(
            label: 'Ende',
            enabled: false,
            onChanged: (_) {},
          ),
        ),
      ),
    );

    expect(formKey.currentState!.validate(), isTrue);

    final dropdowns = tester.widgetList<DropdownButton<int>>(
      find.byType(DropdownButton<int>),
    );

    expect(dropdowns.length, 2);

    for (final dropdown in dropdowns) {
      expect(dropdown.onChanged, isNull);
    }
  });

  // ==================================================
  // SECTION: Disabled Validation Regression
  // ==================================================

  testWidgets('Clears validation errors when disabled', (tester) async {
    final formKey = GlobalKey<FormState>();

    var enabled = true;

    late StateSetter update;

    await tester.pumpWidget(
      createTestWidget(
        StatefulBuilder(
          builder: (context, setState) {
            update = setState;

            return Form(
              key: formKey,

              child: AppYearMonthPicker(
                label: 'Ende',
                enabled: enabled,
                onChanged: (_) {},
              ),
            );
          },
        ),
      ),
    );

    expect(formKey.currentState!.validate(), isFalse);

    await tester.pumpAndSettle();

    expect(find.text('Bitte einen Monat auswählen.'), findsOneWidget);

    expect(find.text('Bitte ein Jahr auswählen.'), findsOneWidget);

    update(() {
      enabled = false;
    });

    await tester.pumpAndSettle();

    expect(find.text('Bitte einen Monat auswählen.'), findsNothing);

    expect(find.text('Bitte ein Jahr auswählen.'), findsNothing);

    expect(formKey.currentState!.validate(), isTrue);
  });

  // ==================================================
  // SECTION: English Localization
  // ==================================================

  testWidgets('Displays English field labels and validation', (tester) async {
    final formKey = GlobalKey<FormState>();

    await tester.pumpWidget(
      createTestWidget(
        Form(
          key: formKey,

          child: AppYearMonthPicker(label: 'Start date', onChanged: (_) {}),
        ),

        locale: const Locale('en'),
      ),
    );

    expect(find.text('Month'), findsOneWidget);
    expect(find.text('Year'), findsOneWidget);

    expect(formKey.currentState!.validate(), isFalse);

    await tester.pumpAndSettle();

    expect(find.text('Please select a month.'), findsOneWidget);

    expect(find.text('Please select a year.'), findsOneWidget);
  });
}
