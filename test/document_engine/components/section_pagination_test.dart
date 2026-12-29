import 'package:bewerbung_studio/document_engine/components/document_footer.dart';
import 'package:bewerbung_studio/document_engine/components/document_pagination.dart';
import 'package:bewerbung_studio/document_engine/components/resume_flow.dart';
import 'package:bewerbung_studio/document_engine/components/project_layout.dart';
import 'package:bewerbung_studio/document_engine/theme/document_style.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

void main() {
  test('paragraphs retain deliberate line breaks and measure closer than separate entries', () {
    const source = 'Description\r\n\r\n\r\nDistinction\n• First\n• Second';
    final parts = ResumePart.paragraphs(source, DocumentStyle.body);
    expect(parts, hasLength(2));
    expect(
      (parts.last.child as pw.RichText).text.toPlainText(),
      'Distinction\n• First\n• Second',
    );
    expect(parts.last.gap, inInclusiveRange(4, 6));
    expect(DocumentStyle.entryGap, inInclusiveRange(14, 18));
    final context = pw.Context(document: pw.Document().document)
        .inheritFromAll([pw.ThemeData.base()]);
    final page = ResumeFlow([
      ResumeGroup(parts),
      ResumeGroup(
        ResumePart.paragraphs('Next course', DocumentStyle.body),
        gap: DocumentStyle.entryGap,
      ),
    ]).takePage(context, 260, 250);
    final spaces = page.whereType<pw.SizedBox>().map((box) => box.height);
    expect(spaces, [DocumentStyle.entryDetailGap, DocumentStyle.entryGap]);
  });

  test(
    'a short language block moves intact, while an oversized one can split',
    () {
      final context = pw.Context(document: pw.Document().document)
          .inheritFromAll([pw.ThemeData.base()]);
      ResumeFlow flow(int height) => ResumeFlow(
        [
          ResumeGroup([
            ResumePart(pw.SizedBox(height: 65)),
          ], sectionTitle: 'Skills'),
          ResumeGroup([
            ResumePart(pw.SizedBox(height: height.toDouble())),
          ], sectionTitle: 'Languages'),
          ResumeGroup([
            ResumePart(pw.SizedBox(height: height.toDouble())),
          ], sectionTitle: 'Languages'),
        ],
        keepSections: {'Languages'},
      );
      final short = flow(20);
      expect(short.takePage(context, 200, 100), hasLength(1));
      expect(short.continuationTitle, isNull);
      expect(short.takePage(context, 200, 100), hasLength(2));
      expect(short.done, isTrue);
      final long = flow(55);
      expect(long.takePage(context, 200, 100), hasLength(1));
      expect(long.takePage(context, 200, 100), hasLength(1));
      expect(long.takePage(context, 200, 100), hasLength(1));
      expect(long.done, isTrue);
    },
  );

  test(
    'a short category block moves intact, a long one repeats its heading',
    () {
      final context = pw.Context(document: pw.Document().document)
          .inheritFromAll([pw.ThemeData.base()]);
      ResumeBlock block(String id) => ResumeBlock(
        id,
        continuation: pw.Text(
          'Fortsetzung',
          style: pw.TextStyle(fontSize: 9, font: pw.Font.helvetica()),
        ),
      );
      ResumeGroup entry(double height, ResumeBlock block) => ResumeGroup([
        ResumePart(pw.SizedBox(height: height), block: block),
      ], gap: DocumentStyle.skillGap);

      final short = ResumeFlow([
        ResumeGroup([ResumePart(pw.SizedBox(height: 85))]),
        entry(6, block('short')),
        entry(4, block('short')),
      ]);
      expect(short.takePage(context, 200, 100), hasLength(1));
      final whole = short.takePage(context, 200, 100);
      expect(whole.whereType<pw.Text>(), isEmpty);
      expect(whole, hasLength(3));
      expect(short.done, isTrue);

      final long = ResumeFlow([
        ResumeGroup([ResumePart(pw.SizedBox(height: 40))]),
        entry(30, block('long')),
        entry(30, block('long')),
        entry(30, block('long')),
        entry(30, block('long')),
      ]);
      long.takePage(context, 200, 100);
      final continuation = long.takePage(context, 200, 100);
      expect(continuation.first, isA<pw.Text>());
      expect((continuation.first as pw.Text).text.toPlainText(), 'Fortsetzung');
      expect(continuation.length, greaterThan(1));
    },
  );

  test('a category heading stays with its first row', () {
    final context = pw.Context(document: pw.Document().document)
        .inheritFromAll([pw.ThemeData.base()]);
    final block = ResumeBlock('heading');
    final flow = ResumeFlow([
      ResumeGroup([ResumePart(pw.SizedBox(height: 65))]),
      ResumeGroup([
        ResumePart(pw.SizedBox(height: 8), keepWithNext: true, block: block),
        ResumePart(pw.SizedBox(height: 20), block: block),
      ], gap: 14),
    ]);
    final first = flow.takePage(context, 200, 100);
    expect(first, hasLength(1));
    expect(flow.done, isFalse);
    final second = flow.takePage(context, 200, 100);
    expect(second, hasLength(2));
    expect(flow.done, isTrue);
  });

  test('measures exact half-page boundary for both column arrangements', () {
    final context = pw.Context(document: pw.Document().document)
        .inheritFromAll([pw.ThemeData.base()]);
    const style = DocumentStyle();
    const margin = DocumentStyle.margin;
    final footer = DocumentFooter.content(style, '0 / 0')
      ..layout(
        context,
        pw.BoxConstraints(maxWidth: PdfPageFormat.a4.width - margin.horizontal),
      );
    final height =
        PdfPageFormat.a4.height - margin.vertical - footer.box!.height - .25;
    List<ResumeGroup> blocks(double size) => [
      ResumeGroup([ResumePart(pw.SizedBox(height: size))]),
    ];
    for (final sidebar in [false, true]) {
      for (final (fraction, expected) in [(0.498, 1), (0.5, 2), (0.502, 2)]) {
        final pages = DocumentPagination().build(
          context,
          style: style,
          margin: margin,
          resume: blocks(30),
          education: blocks(30),
          additional: [],
          projects: [],
          personalSidebar: sidebar ? blocks(height * fraction) : [],
          educationSidebar: sidebar ? blocks(24) : [],
          sidebarWidth: sidebar ? 120 : 0,
          gutter: sidebar ? 15 : 0,
        );
        final single = sidebar
            ? pages
            : DocumentPagination().build(
                context,
                style: style,
                margin: margin,
                resume: blocks(height * fraction),
                education: blocks(30),
                additional: [],
                projects: [],
              );
        expect(
          single.whereType<pw.NewPage>().length + 1,
          expected,
          reason: 'sidebar=$sidebar, occupied=$fraction',
        );
      }
    }
  });

  test('short additional information can share an occupied full-width page; projects start separately', () {
    final context = pw.Context(document: pw.Document().document)
        .inheritFromAll([pw.ThemeData.base()]);
    List<ResumeGroup> blocks(double size) => [
      ResumeGroup([ResumePart(pw.SizedBox(height: size))]),
    ];
    final pages = DocumentPagination().build(
      context,
      style: const DocumentStyle(),
      margin: DocumentStyle.margin,
      resume: blocks(500),
      education: [],
      additional: blocks(25),
      projects: [
        ProjectLayoutRun(blocks(30), dedicated: true),
        ProjectLayoutRun(blocks(35), dedicated: true),
      ],
    );
    expect(pages.whereType<pw.NewPage>(), hasLength(2));
    final mixed = DocumentPagination().build(
      context,
      style: const DocumentStyle(),
      margin: DocumentStyle.margin,
      resume: blocks(110),
      education: blocks(50),
      educationSidebar: blocks(60),
      sidebarWidth: 120,
      gutter: 15,
      additional: blocks(25),
      projects: [],
    );
    expect(mixed.whereType<pw.NewPage>(), isEmpty);
    expect(DocumentStyle.dateColumn(350), closeTo(52.5, .01));
    expect(DocumentStyle.dateColumn(250), 50);
    expect(DocumentStyle.dateColumn(490), closeTo(73.5, .01));
  });
}
