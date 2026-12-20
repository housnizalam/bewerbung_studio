import 'package:flutter_test/flutter_test.dart';

import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import 'package:bewerbung_studio/shared/models/year_month.dart';
import 'package:bewerbung_studio/features/work_experience/models/work_experience.dart';
import 'package:bewerbung_studio/document_engine/components/work_experience_block.dart';

// ==================================================
// SECTION: Work Experience Block Tests
// ==================================================

void main() {
  final developer = WorkExperience(
    id: 'experience-001',
    jobTitle: 'Softwareentwickler',
    company: 'Muster GmbH',
    location: 'Kassel',
    startDate: YearMonth(year: 2023, month: 1),
    endDate: YearMonth(year: 2025, month: 2),
    description: 'Entwicklung von Webanwendungen.',
  );

  final teacher = WorkExperience(
    id: 'experience-002',
    jobTitle: 'Dozent',
    company: 'Bildungszentrum',
    startDate: YearMonth(year: 2025, month: 3),
  );

  final inactiveExperience = developer.copyWith(
    id: 'experience-003',
    jobTitle: 'Webentwickler',
    isActive: false,
  );

  // ==================================================
  // SECTION: Test Helpers
  // ==================================================

  pw.Column firstGroup(List<pw.Widget> widgets) {
    final group = widgets.first as pw.Inseparable;

    return group.child as pw.Column;
  }

  pw.Column entryContent(pw.Widget entry) {
    final group = entry as pw.Inseparable;

    final container = group.child as pw.Container;

    return container.child as pw.Column;
  }

  String readText(pw.Widget widget) {
    final text = widget as pw.Text;

    return (text.text as pw.TextSpan).text!;
  }

  String readTitle(pw.Column content) {
    final row = content.children.first as pw.Row;

    final expanded = row.children.first as pw.Expanded;

    return readText(expanded.child!);
  }

  String readPeriod(pw.Column content) {
    final row = content.children.first as pw.Row;

    return readText(row.children.last);
  }

  // ==================================================
  // SECTION: Empty Work Experience
  // ==================================================

  test('Returns no widgets for an empty list', () {
    final widgets = WorkExperienceBlock.build(experiences: []);

    expect(widgets, isEmpty);
  });

  // ==================================================
  // SECTION: Inactive Work Experience
  // ==================================================

  test('Hides the section when all experiences are inactive', () {
    final widgets = WorkExperienceBlock.build(
      experiences: [inactiveExperience],
    );

    expect(widgets, isEmpty);
  });

  // ==================================================
  // SECTION: Active Filtering and Order
  // ==================================================

  test('Includes only active experiences in the selected order', () {
    final widgets = WorkExperienceBlock.build(
      experiences: [teacher, inactiveExperience, developer],
    );

    expect(widgets.length, 2);

    final firstEntry = entryContent(firstGroup(widgets).children.last);

    final secondEntry = entryContent(widgets[1]);

    expect(readTitle(firstEntry), 'Dozent');
    expect(readTitle(secondEntry), 'Softwareentwickler');
  });

  // ==================================================
  // SECTION: Pagination Protection
  // ==================================================

  test('Keeps the section title with the first experience', () {
    final widgets = WorkExperienceBlock.build(
      experiences: [teacher, developer],
    );

    final group = widgets.first as pw.Inseparable;

    expect(group.canSpan, isFalse);

    final column = firstGroup(widgets);

    expect(readText(column.children.first), 'Berufserfahrung');

    expect(column.children.last, isA<pw.Inseparable>());

    final secondEntry = widgets[1] as pw.Inseparable;

    expect(secondEntry.canSpan, isFalse);
  });

  // ==================================================
  // SECTION: Period and Company Formatting
  // ==================================================

  test('Formats employment periods and locations correctly', () {
    final widgets = WorkExperienceBlock.build(
      experiences: [teacher, developer],
    );

    final current = entryContent(firstGroup(widgets).children.last);

    final ended = entryContent(widgets[1]);

    expect(readPeriod(current), '03/2025 – Heute');

    expect(readPeriod(ended), '01/2023 – 02/2025');

    expect(readText(current.children[2]), 'Bildungszentrum');

    expect(readText(ended.children[2]), 'Muster GmbH · Kassel');
  });

  // ==================================================
  // SECTION: Optional Description
  // ==================================================

  test('Omits empty descriptions and unnecessary spacing', () {
    final widgets = WorkExperienceBlock.build(
      experiences: [teacher, developer],
    );

    final withoutDescription = entryContent(firstGroup(widgets).children.last);

    final withDescription = entryContent(widgets[1]);

    expect(withoutDescription.children.length, 3);

    expect(withDescription.children.length, 5);

    expect(readText(withDescription.children.last), developer.description);
  });

  // ==================================================
  // SECTION: Multi-Page PDF Generation
  // ==================================================

  test('Generates multiple pages with work experiences', () async {
    final experiences = List.generate(
      30,
      (index) => developer.copyWith(
        id: 'experience-$index',

        jobTitle: 'Softwareentwickler ${index + 1}',
      ),
    );

    final renderedPages = <int>{};

    final document = pw.Document();

    document.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,

        maxPages: 30,

        margin: const pw.EdgeInsets.all(2 * PdfPageFormat.cm),

        footer: (context) {
          renderedPages.add(context.pageNumber);

          return pw.SizedBox(height: 10);
        },

        build: (context) => WorkExperienceBlock.build(experiences: experiences),
      ),
    );

    final bytes = await document.save();

    expect(bytes, isNotEmpty);

    expect(renderedPages.length, greaterThan(1));

    expect(String.fromCharCodes(bytes.take(5)), '%PDF-');
  });
}
