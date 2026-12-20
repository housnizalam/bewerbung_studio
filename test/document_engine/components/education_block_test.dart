import 'package:flutter_test/flutter_test.dart';

import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import 'package:bewerbung_studio/shared/models/year_month.dart';
import 'package:bewerbung_studio/features/education/models/education_entry.dart';

import 'package:bewerbung_studio/document_engine/components/education_block.dart';
import 'package:bewerbung_studio/document_engine/theme/document_theme.dart';

// ==================================================
// SECTION: Education Block Tests
// ==================================================

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final vocationalTraining = EducationEntry(
    id: 'education-001',
    title: 'Fachinformatiker für Anwendungsentwicklung',
    institution: 'IHK Kassel-Marburg',
    location: 'Kassel',
    startDate: YearMonth(year: 2023, month: 1),
    endDate: YearMonth(year: 2026, month: 1),
    description: 'Ausbildung mit IHK-Abschluss.',
  );

  final webDevelopment = EducationEntry(
    id: 'education-002',
    title: 'Weiterbildung Webentwicklung',
    institution: 'Muster Akademie',
    startDate: YearMonth(year: 2026, month: 2),
    description: 'Frontend- und Backend-Entwicklung.',
  );

  final inactiveEntry = EducationEntry(
    id: 'education-003',
    title: 'Deutschkurs B2',
    institution: 'Sprachschule',
    startDate: YearMonth(year: 2021, month: 3),
    isActive: false,
  );

  // ==================================================
  // SECTION: Empty Education Block
  // ==================================================

  test('Returns no widgets when education is empty', () {
    final widgets = EducationBlock.build(entries: []);

    expect(widgets, isEmpty);
  });

  // ==================================================
  // SECTION: Inactive Education Block
  // ==================================================

  test('Returns no widgets when all entries are inactive', () {
    final widgets = EducationBlock.build(entries: [inactiveEntry]);

    expect(widgets, isEmpty);
  });

  // ==================================================
  // SECTION: Active Education Filtering
  // ==================================================

  test('Includes only active education entries', () {
    final widgets = EducationBlock.build(
      entries: [vocationalTraining, inactiveEntry, webDevelopment],
    );

    expect(widgets.length, 2);
  });

  // ==================================================
  // SECTION: Pagination Protection
  // ==================================================

  test('Wraps education entries in inseparable widgets', () {
    final widgets = EducationBlock.build(
      entries: [vocationalTraining, webDevelopment],
    );

    expect(widgets.length, 2);

    for (final widget in widgets) {
      expect(widget, isA<pw.Inseparable>());
    }
  });

  // ==================================================
  // SECTION: PDF Generation
  // ==================================================

  test('Generates a PDF with completed and ongoing education', () async {
    final theme = await DocumentTheme.create();

    final document = pw.Document();

    document.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,

        theme: theme,

        margin: const pw.EdgeInsets.all(2 * PdfPageFormat.cm),

        build: (context) {
          return EducationBlock.build(
            entries: [vocationalTraining, webDevelopment],
          );
        },
      ),
    );

    final bytes = await document.save();

    expect(bytes, isNotEmpty);

    expect(String.fromCharCodes(bytes.take(4)), '%PDF');
  });

  // ==================================================
  // SECTION: Multi-Page PDF Generation
  // ==================================================

  test('Generates multiple pages with many education entries', () async {
    final theme = await DocumentTheme.create();

    final document = pw.Document();

    final pageNumbers = <int>{};

    final entries = List.generate(
      24,

      (index) => vocationalTraining.copyWith(
        id: 'education-$index',
        title: 'Weiterbildung ${index + 1}',

        description:
            'Vertiefung technischer Kenntnisse und '
            'Entwicklung moderner Softwarelösungen. '
            'Praxisorientierte Weiterbildung mit '
            'individuellen Softwareprojekten.',
      ),
    );

    document.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,

        theme: theme,

        margin: const pw.EdgeInsets.all(2 * PdfPageFormat.cm),

        maxPages: 30,

        footer: (context) {
          pageNumbers.add(context.pageNumber);

          return pw.SizedBox(height: 10);
        },

        build: (context) {
          return EducationBlock.build(entries: entries);
        },
      ),
    );

    final bytes = await document.save();

    expect(bytes, isNotEmpty);
    expect(pageNumbers.length, greaterThan(1));
  });
}
