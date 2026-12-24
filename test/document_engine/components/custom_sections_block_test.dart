import 'dart:convert';

import 'package:bewerbung_studio/document_engine/components/custom_sections_block.dart';
import 'package:bewerbung_studio/document_engine/services/pdf_service.dart';
import 'package:bewerbung_studio/features/custom_sections/models/custom_section.dart';
import 'package:bewerbung_studio/features/personal_data/models/personal_data.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const hidden = CustomSection(id: 'a', title: 'Hidden', isActive: false);
  test('Empty and inactive sections add no spacing', () {
    expect(CustomSectionsBlock.build(sections: []), isEmpty);
    expect(CustomSectionsBlock.build(sections: [hidden]), isEmpty);
  });
  // SECTION: Heading hierarchy and real page placement
  for (final language in ['de', 'en']) {
    test(
      'Single localized heading and subordinate project-style titles ($language)',
      () {
        final texts = CustomSectionsBlock.build(
          languageCode: language,
          sections: [
            hidden,
            const CustomSection(id: '1', title: 'One', text: 'Body'),
            const CustomSection(id: '2', title: 'Two'),
          ],
        ).whereType<pw.Text>().toList();
        expect(texts.map((w) => w.text.toPlainText()), [
          language == 'de' ? 'Weitere Angaben' : 'Additional Information',
          'One',
          'Body',
          'Two',
        ]);
        expect(texts.map((w) => w.text.style!.fontSize), [18, 14, 11, 14]);
        expect(texts.first.text.style!.fontWeight, pw.FontWeight.bold);
        expect(texts[1].text.style!.fontWeight, pw.FontWeight.bold);
        expect(texts[1].text.style!.color, PdfColors.blue800);
      },
    );
  }

  Future<List<String>> render({
    required double used,
    required String text,
    double width = 300,
    bool second = false,
    bool withChrome = true,
  }) async {
    final doc = pw.Document(compress: false);
    const margin = pw.EdgeInsets.all(20);
    pw.Widget header(pw.Context context) =>
        pw.SizedBox(height: withChrome ? 20 : 0);
    pw.Widget footer(pw.Context context) =>
        pw.SizedBox(height: withChrome ? 30 : 0);
    // 240 points available after top/bottom margins, header and footer.
    doc.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat(width, 330),
        margin: margin,
        header: header,
        footer: footer,
        build: (_) => [
          if (used > 0) pw.SizedBox(height: used, child: pw.Text('Prior')),
          ...CustomSectionsBlock.build(
            margin: margin,
            header: header,
            footer: footer,
            sections: [
              if (second) const CustomSection(id: '1', title: 'Before'),
              CustomSection(id: '2', title: 'Section', text: text),
            ],
          ),
        ],
      ),
    );
    final data = latin1.decode(await doc.save());
    final streams = RegExp(r'\bstream\r?\n([\s\S]*?)endstream')
        .allMatches(data)
        .map((m) => m[1]!)
        // Exclude the binary cross-reference stream.
        .where((stream) => stream.startsWith('0 Tr'))
        .toList();
    expect(streams, hasLength(doc.document.pdfPageList.pages.length));
    return streams;
  }

  test('Wrapped content stays when it fits and moves with both headings when narrow', () async {
    final text = 'Start ${'sample ' * 24}End';
    final wide = await render(used: 90, text: text, width: 510);
    expect(wide, hasLength(1));
    final narrow = await render(used: 90, text: text, width: 190);
    expect(narrow, hasLength(2));
    expect(narrow.first, contains('Prior'));
    expect(narrow.first, isNot(contains('Weitere')));
    for (final word in ['Weitere', 'Section', 'Start', 'End']) {
      expect(narrow.last, contains(word));
    }
  });
  test(
    'Later multiline block moves without repeating the shared heading',
    () async {
      final pages = await render(
        used: 50,
        second: true,
        text: 'Start\n${'Line\n' * 7}End',
      );
      expect(pages, hasLength(2));
      expect(pages.first, contains('Before'));
      expect(pages.first, isNot(contains('Section')));
      expect(pages.last, isNot(contains('Weitere')));
      expect(pages.last, contains('Section'));
      expect(pages.last, contains('End'));
    },
  );
  test('Header and footer reduce the fresh-page threshold', () async {
    // This would fit in 290pt without the 50pt header/footer reservation.
    final text = 'Start\n${'Line\n' * 13}End';
    final plain = await render(used: 50, text: text, withChrome: false);
    expect(plain, hasLength(2));
    expect(plain.first, isNot(contains('Start')));
    final pages = await render(used: 50, text: text);
    expect(pages, hasLength(2));
    expect(pages.first, contains('Start'));
    expect(pages.last, contains('End'));
  });

  test(
    'Oversized block can start here but never strands its headings',
    () async {
      final text = 'Start\n${'Line\n' * 36}End';
      final split = await render(used: 65, text: text);
      expect(split.first, contains('Start'));
      expect(split.last, contains('End'));
      final moved = await render(used: 177, text: text);
      expect(moved.first, isNot(contains('Weitere')));
      expect(moved[1], contains('Weitere'));
      expect(moved[1], contains('Start'));
      final fresh = await render(used: 0, text: text);
      expect(fresh.first, contains('Weitere'));
      expect(
        fresh.every((page) => page.contains('Line') || page.contains('End')),
        isTrue,
      );
    },
  );

  test('Long paragraph crosses page boundaries without losing or duplicating words', () async {
    final words = List.generate(
      1800,
      (i) => 'word${i.toString().padLeft(4, '0')}',
    );
    final sections = [
      CustomSection(
        id: 'b',
        title: 'First',
        text: '${words.join(' ')}\r\n\r\nLastLine',
      ),
      hidden,
      const CustomSection(id: 'c', title: 'Second'),
    ];
    final doc = pw.Document(compress: false);
    doc.addPage(
      pw.MultiPage(build: (_) => CustomSectionsBlock.build(sections: sections)),
    );
    final data = latin1.decode(await doc.save());
    expect(doc.document.pdfPageList.pages.length, greaterThan(2));
    expect(data, isNot(contains('Hidden')));
    expect(
      RegExp(r'word\d{4}').allMatches(data).map((m) => m[0]).toList(),
      words,
    );
    expect(data, contains('First'));
    expect(data.indexOf('First'), lessThan(data.indexOf('word0000')));
    expect(data.indexOf('LastLine'), greaterThan(data.indexOf('word1799')));
    expect(data.indexOf('Second'), greaterThan(data.indexOf('LastLine')));
  });
  test('Full document accepts multiline sections with long unbroken text', () async {
    final result = await PdfService().generatePrototype(
      personalData: const PersonalData(),
      skills: [],
      customSections: [
        CustomSection(
          id: 'b',
          title: 'Tätigkeiten',
          text:
              '${'Long paragraph ' * 9000}\n${'Z' * 6000}\n${'Zeile\n' * 200}',
        ),
      ],
    );
    expect(result, isNotEmpty);
  });
}
