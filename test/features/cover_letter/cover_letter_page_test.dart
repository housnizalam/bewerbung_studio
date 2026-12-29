import 'package:bewerbung_studio/features/cover_letter/models/cover_letter.dart';
import 'package:bewerbung_studio/features/cover_letter/pages/cover_letter_page.dart';
import 'package:bewerbung_studio/features/cover_letter/providers/cover_letter_provider.dart';
import 'package:bewerbung_studio/features/cover_letter/repositories/cover_letter_repository.dart';
import 'package:bewerbung_studio/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

class _Repository implements CoverLetterRepository {
  String text = '';
  String company = '';
  @override
  Future<String> loadCompany() async => company;
  @override
  Future<void> saveLetter(String text, String company) async {
    this.text = text;
    this.company = company;
  }

  LetterSignature signature = const LetterSignature(name: 'Initial');
  @override
  Future<String> loadText() async => text;
  @override
  Future<void> saveText(String value) async {
    text = value;
  }

  @override
  Future<LetterSignature> loadSignature() async => signature;
  @override
  Future<LetterSignature> saveSignature(
    LetterSignature previous,
    LetterSignature value,
  ) async => signature = value;
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  for (final language in ['de', 'en']) {
    testWidgets(
      'Localized overflow, discard and independent signing name ($language)',
      (tester) async {
        final repository = _Repository();
        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              coverLetterRepositoryProvider.overrideWithValue(repository),
            ],
            child: MaterialApp(
              locale: Locale(language),
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              home: const Scaffold(body: CoverLetterPage()),
            ),
          ),
        );
        await tester.pumpAndSettle();
        final l = AppLocalizations.of(
          tester.element(find.byType(CoverLetterPage)),
        )!;
        expect(
          find.text(language == 'de' ? 'Anschreiben' : 'Cover Letter'),
          findsOneWidget,
        );
        await tester.enterText(find.byType(TextField).last, 'Draft');
        await tester.pump();
        await tester.tap(find.text(l.signatureSettings));
        await tester.pumpAndSettle();
        await tester.enterText(find.byType(TextFormField), 'Updated');
        await tester.tap(find.text(l.save).last);
        await tester.pumpAndSettle();
        expect(repository.signature.name, 'Updated');
        expect(repository.text, isEmpty);
        await tester.enterText(
          find.byType(TextField).first,
          'Synthetic Company',
        );
        await tester.tap(find.text(l.save));
        await tester.pumpAndSettle();
        expect(repository.text, 'Draft');
        expect(repository.company, 'Synthetic Company');
        await tester.enterText(
          find.byType(TextField).first,
          'Discard this company',
        );
        await tester.enterText(find.byType(TextField).last, 'Line\n' * 120);
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 600));
        await tester.pumpAndSettle();
        expect(find.text(l.letterOverflow), findsOneWidget);
        await tester.tap(find.text(l.discardChanges));
        await tester.pumpAndSettle();
        await tester.tap(find.text(l.discardChanges).last);
        await tester.pumpAndSettle();
        expect(find.text('Draft'), findsOneWidget);
        expect(find.text('Synthetic Company'), findsOneWidget);
        expect(find.text(l.letterOverflow), findsNothing);
        await tester.pumpWidget(const SizedBox());
      },
    );
  }
}
