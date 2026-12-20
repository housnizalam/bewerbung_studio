import 'package:flutter_test/flutter_test.dart';

import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import 'package:bewerbung_studio/document_engine/components/languages_block.dart';
import 'package:bewerbung_studio/features/languages/models/language.dart';
import 'package:bewerbung_studio/features/languages/models/language_level.dart';

// ==================================================
// SECTION: Languages Block Tests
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
  );

  const english = Language(
    id: 'language-003',
    name: 'Englisch',
    level: LanguageLevel.b1,
    isActive: false,
  );

  // ==================================================
  // SECTION: Empty Languages
  // ==================================================

  test('Returns no widgets for an empty languages list', () {
    final widgets = LanguagesBlock.build(languages: []);

    expect(widgets, isEmpty);
  });

  // ==================================================
  // SECTION: Inactive Languages
  // ==================================================

  test('Hides the section when all languages are inactive', () {
    final widgets = LanguagesBlock.build(languages: [english]);

    expect(widgets, isEmpty);
  });

  // ==================================================
  // SECTION: Active Language Filtering
  // ==================================================

  test('Includes only active language entries', () {
    final widgets = LanguagesBlock.build(languages: [german, english, arabic]);

    expect(widgets.length, 1);

    final group = widgets.first as pw.Inseparable;

    final column = group.child as pw.Column;

    expect(column.children.whereType<pw.Padding>().length, 2);
  });
  // ==================================================
  // SECTION: Section Pagination Protection
  // ==================================================

  test('Keeps the entire languages section together', () {
    final widgets = LanguagesBlock.build(languages: [german, arabic]);

    expect(widgets.length, 1);

    expect(widgets.first, isA<pw.Inseparable>());

    final group = widgets.first as pw.Inseparable;

    expect(group.canSpan, isFalse);
    expect(group.child, isA<pw.Column>());

    final column = group.child as pw.Column;

    expect(column.children.length, 5);

    expect(column.children.whereType<pw.Padding>().length, 2);

    final title = column.children.first as pw.Text;

    expect((title.text as pw.TextSpan).text, 'Sprachkenntnisse');
  });

  // ==================================================
  // SECTION: Multi-Page PDF Generation
  // ==================================================

  // ==================================================
  // SECTION: Full Languages Block Pagination
  // ==================================================

  test('Moves the entire languages block to the next page', () async {
    final renderedPages = <int>{};

    final document = pw.Document();

    document.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat(300, 240),

        maxPages: 5,

        margin: const pw.EdgeInsets.all(20),

        footer: (context) {
          renderedPages.add(context.pageNumber);

          return pw.SizedBox(height: 10);
        },

        build: (context) => [
          // Leave insufficient space on the first page.

          pw.SizedBox(height: 170),

          ...LanguagesBlock.build(
            languages: [german, arabic, english.copyWith(isActive: true)],
          ),
        ],
      ),
    );

    final bytes = await document.save();

    expect(bytes, isNotEmpty);

    expect(renderedPages.length, 2);

    expect(String.fromCharCodes(bytes.take(5)), '%PDF-');
  });
}
