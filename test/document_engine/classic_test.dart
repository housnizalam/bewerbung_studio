import 'dart:convert';

import 'package:bewerbung_studio/document_engine/models/document_data.dart';
import 'package:bewerbung_studio/document_engine/services/custom_cover_document.dart';
import 'package:bewerbung_studio/document_engine/services/pdf_service.dart';
import 'package:bewerbung_studio/document_engine/theme/document_style.dart';
import 'package:bewerbung_studio/features/design/models/document_design.dart';
import 'package:bewerbung_studio/features/custom_sections/models/custom_section.dart';
import 'package:bewerbung_studio/features/personal_data/models/personal_data.dart';
import 'package:bewerbung_studio/features/projects/models/project_entry.dart';
import 'package:bewerbung_studio/features/skills/models/skill.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:pdf/pdf.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final service = PdfService();
  final empty = DocumentData(personalData: const PersonalData());
  final photo = img.encodePng(img.Image(width: 24, height: 32));
  int pages(List<int> bytes) =>
      RegExp(r'/Type\s*/Page\b').allMatches(latin1.decode(bytes)).length;
  test(
    'Optional Classic cover, no invented fields, no empty letter page',
    () async {
      final no = await service.generate(empty, const DocumentDesign());
      final withCover = await service.generate(
        empty,
        const DocumentDesign(mode: CoverMode.template),
      );
      expect(pages(no.bytes), 1);
      expect(pages(withCover.bytes), 2);
      await expectLater(
        service.generate(empty, const DocumentDesign(mode: CoverMode.custom)),
        throwsA(CoverError.unreadable),
      );
    },
  );
  test(
    'Active order and full letter, photo, project links and long custom text',
    () async {
      final data = DocumentData(
        personalData: const PersonalData(firstName: 'Test', jobTitle: 'Editor'),
        photoBytes: photo,
        skills: const [
          Skill(id: '1', name: 'B'),
          Skill(id: '2', name: 'Hidden', isActive: false),
          Skill(id: '3', name: 'A'),
        ],
        projects: [
          ProjectEntry(
            id: '1',
            title: 'Project',
            projectUrl: 'https://example.org',
          ),
        ],
        projectImages: {'1': photo},
        languageCode: 'en',
        customSections: [
          CustomSection(
            id: 'a',
            title: 'Writing',
            text: 'Example paragraph. ' * 1200,
          ),
        ],
        coverLetter: 'Letter text.\n' * 130,
        signatureName: 'Test',
        signaturePng: photo,
      );
      expect(data.skills.map((s) => s.name), ['B', 'A']);
      final result = await service.generate(
        data,
        const DocumentDesign(mode: CoverMode.template, primary: 0xffeeeeee),
      );
      expect(result.multiple, isTrue);
      expect(pages(result.bytes), greaterThan(6));
      expect(latin1.decode(result.bytes), contains('/URI'));
    },
  );
  test(
    'Readable foreground and heading contrast on light and dark accents',
    () {
      for (final color in [
        0xffffffff,
        0xffeeeeee,
        0xffff8800,
        0xff102433,
        0xff000000,
      ]) {
        final style = DocumentStyle(primary: PdfColor.fromInt(color));
        final light = style.primary.luminance;
        final fg = style.onPrimary.luminance;
        expect(
          (fg > light
              ? (fg + .05) / (light + .05)
              : (light + .05) / (fg + .05)),
          greaterThanOrEqualTo(4.5),
        );
        expect(
          1.05 / (style.accent.luminance + .05),
          greaterThanOrEqualTo(4.5),
        );
      }
    },
  );
  test(
    'Portrait A4 validation accepts rounding and rejects landscape and Letter',
    () {
      CustomCoverDocument.validatePage(595, 841);
      CustomCoverDocument.validatePage(596, 842);
      expect(
        () => CustomCoverDocument.validatePage(842, 595),
        throwsA(CoverError.pageSize),
      );
      expect(
        () => CustomCoverDocument.validatePage(612, 792),
        throwsA(CoverError.pageSize),
      );
    },
  );
}
