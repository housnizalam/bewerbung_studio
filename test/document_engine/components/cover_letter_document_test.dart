import 'dart:io';

import 'package:flutter/services.dart';
import 'package:bewerbung_studio/document_engine/services/pdf_export_service.dart';

import 'dart:convert';

import 'package:bewerbung_studio/document_engine/components/cover_letter_document.dart';
import 'package:bewerbung_studio/document_engine/services/pdf_service.dart';
import 'package:bewerbung_studio/document_engine/theme/document_theme.dart';
import 'package:bewerbung_studio/features/personal_data/models/personal_data.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final png = img.encodePng(img.Image(width: 400, height: 100, numChannels: 4));
  test(
    'Measure actual wrapping and reduce font when signing area is needed',
    () async {
      final theme = await DocumentTheme.create();
      final context = pw.Context(document: pw.Document().document)
          .inheritFromAll([theme]);
      double size(String text, {bool signed = false}) =>
          CoverLetterDocument.fit(
            context,
            text: text,
            name: 'Signer',
            signature: signed ? png : null,
          ).size;
      expect(size('Short'), DocumentTheme.letterMaxFont);
      final text = 'Line\n' * 48;
      expect(size(text, signed: true), lessThan(size(text)));
      expect(
        size(text, signed: true),
        greaterThanOrEqualTo(DocumentTheme.letterMinFont),
      );
      expect(
        await CoverLetterDocument.fits(
          text: 'wrapped words ' * 2500,
          name: 'Signer',
        ),
        isFalse,
      );
      expect(
        await CoverLetterDocument.fits(
          text: 'Short',
          name: 'Signer',
          signature: png,
        ),
        isTrue,
      );
    },
  );
  test(
    'Signed letter before CV, optional empty letter, overflow still exports',
    () async {
      Future<int> pages(String text) async {
        final bytes = await PdfService().generatePrototype(
          personalData: const PersonalData(),
          skills: [],
          coverLetter: text,
          signatureName: 'Signer',
          signaturePng: png,
        );
        return RegExp(r'/Type\s*/Page\b')
            .allMatches(latin1.decode(bytes))
            .length;
      }

      final basic = await pages('   ');
      expect(basic, greaterThan(0));
      expect(await pages('Hello\n\nRegards'), basic + 1);
      expect(await pages('Long\n' * 120), greaterThan(basic + 1));
    },
  );
  test(
    'Default, expansion target and reduction use measured content',
    () async {
      final theme = await DocumentTheme.create();
      final context = pw.Context(document: pw.Document().document)
          .inheritFromAll([theme]);
      double size(int n) => CoverLetterDocument.fit(
        context,
        text: 'Line\n' * n,
        name: 'Signer',
      ).size;
      // Measure one line in the actual Roboto font to locate the 75% boundary.
      double lineHeight(double size) {
        final line = pw.Text(
          'Line',
          style: pw.TextStyle(fontSize: size, lineSpacing: size * .25),
        );
        line.layout(context, const pw.BoxConstraints(maxWidth: 480));
        return line.box!.height;
      }

      final usable =
          PdfPageFormat.a4.height - CoverLetterDocument.margin.vertical;
      final boundary = (usable * .75 / lineHeight(11)).ceil();
      double unsigned(int lines) => CoverLetterDocument.fit(
        context,
        text: 'Line\n' * lines,
        name: '',
      ).size;
      expect(unsigned(boundary), 11);
      expect(unsigned(boundary - 1), greaterThan(11));
      expect(unsigned((usable / lineHeight(11)).floor()), 11);
      expect(unsigned((usable / lineHeight(11)).ceil()), lessThan(11));
      final sizes = List.generate(72, (i) => size(i + 1));
      expect(sizes.first, 13);
      expect(sizes, containsAll([11.25, 11, 10.75, 10.5, 10.25, 10]));
      expect(sizes.last, 10);
      for (int i = 1; i < sizes.length; i++) {
        expect(sizes[i], lessThanOrEqualTo(sizes[i - 1]));
      }
    },
  );
  test(
    'Non-blocking warning still allows saving the complete letter and CV',
    () async {
      final dir = await Directory.systemTemp.createTemp('multi_letter_');
      addTearDown(() => dir.delete(recursive: true));
      final file = File('${dir.path}/application.pdf');
      const channel = MethodChannel('plugins.flutter.io/file_selector');
      final messenger =
          TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
      messenger.setMockMethodCallHandler(channel, (call) async {
        expect(call.method, 'getSavePath');
        return file.path;
      });
      addTearDown(() => messenger.setMockMethodCallHandler(channel, null));
      var letterPages = 0;
      final bytes = await PdfService().generatePrototype(
        personalData: const PersonalData(),
        skills: [],
        coverLetter: 'Hello\n\nWorld\n' * 60,
        signatureName: 'Signer',
        signaturePng: png,
        onLetterPages: (n) => letterPages = n,
      );
      expect(letterPages, greaterThan(1));
      expect(
        RegExp(r'/Type\s*/Page\b').allMatches(latin1.decode(bytes)),
        hasLength(letterPages + 1),
      );
      expect(await PdfExportService().savePdf(bytes: bytes), file.path);
      expect(await file.readAsBytes(), bytes);
    },
  );
  for (final separated in [true, false]) {
    test(
      'All words and one signing block on the last sheet, separate lines: $separated',
      () async {
        final words = List.generate(
          2000,
          (i) => 'word${i.toString().padLeft(4, '0')}',
        );
        final doc = pw.Document(compress: false);
        final count = CoverLetterDocument.add(
          doc,
          pw.ThemeData.base(),
          text: words.join(separated ? '\n' : ' '),
          name: 'Signer',
          signature: png,
        );
        final data = latin1.decode(await doc.save());
        final pages = RegExp(r'\bstream\r?\n(0 Tr[\s\S]*?)endstream')
            .allMatches(data)
            .map((m) => m[1]!)
            .toList();
        expect(count, greaterThan(2));
        expect(pages, hasLength(count));
        expect(
          RegExp(r'word\d{4}')
              .allMatches(pages.join())
              .map((m) => m[0])
              .toList(),
          words,
        );
        expect(RegExp('Signer').allMatches(data), hasLength(1));
        expect(RegExp('150 0 0 37.5').allMatches(data), hasLength(1));
        expect(pages.last, contains('word1999'));
        expect(pages.last, contains('Signer'));
        expect(pages.last, contains('150 0 0 37.5'));
      },
    );
  }
  test('Signature is proportional and name follows the final line', () async {
    final doc = pw.Document(compress: false);
    CoverLetterDocument.add(
      doc,
      pw.ThemeData.base(),
      text: 'Opening\nClosing',
      name: 'Signer',
      signature: png,
    );
    final data = latin1.decode(await doc.save());
    expect(data.indexOf('Opening'), greaterThan(0));
    expect(data.indexOf('Closing'), greaterThan(data.indexOf('Opening')));
    expect(data.indexOf('Signer'), greaterThan(data.indexOf('Closing')));
    expect(data, contains('150 0 0 37.5'));
  });
}
