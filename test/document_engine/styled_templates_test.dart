import 'dart:convert';
import 'dart:io';

import 'package:bewerbung_studio/document_engine/components/cover_letter_document.dart';
import 'package:bewerbung_studio/document_engine/models/document_data.dart';
import 'package:bewerbung_studio/document_engine/services/custom_cover_document.dart';
import 'package:bewerbung_studio/document_engine/services/pdf_service.dart';
import 'package:bewerbung_studio/document_engine/templates/document_template.dart';
import 'package:bewerbung_studio/document_engine/templates/styled_template.dart';
import 'package:bewerbung_studio/document_engine/templates/template_registry.dart';
import 'package:bewerbung_studio/document_engine/theme/document_style.dart';
import 'package:bewerbung_studio/features/custom_sections/models/custom_section.dart';
import 'package:bewerbung_studio/features/design/models/document_design.dart';
import 'package:bewerbung_studio/features/education/models/education_entry.dart';
import 'package:bewerbung_studio/features/languages/models/language.dart';
import 'package:bewerbung_studio/features/languages/models/language_level.dart';
import 'package:bewerbung_studio/features/personal_data/models/personal_data.dart';
import 'package:bewerbung_studio/features/projects/models/project_entry.dart';
import 'package:bewerbung_studio/features/skills/models/skill.dart';
import 'package:bewerbung_studio/features/skills/models/skill_category.dart';
import 'package:bewerbung_studio/features/work_experience/models/work_experience.dart';
import 'package:bewerbung_studio/shared/models/year_month.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

int _pageCount(List<int> bytes) =>
    RegExp(r'/Type\s*/Page\b').allMatches(latin1.decode(bytes)).length;

List<String> _pageStreams(List<int> bytes) {
  final pdf = latin1.decode(bytes);
  final objects = {
    for (final match in RegExp(
      r'^(\d+) 0 obj\r?\n([\s\S]*?)endobj',
      multiLine: true,
    ).allMatches(pdf))
      match[1]!: match[2]!,
  };
  return [
    for (final page in objects.values.where(
      (object) => RegExp(r'/Type\s*/Page\b').hasMatch(object),
    ))
      objects[RegExp(r'/Contents\s+(\d+) 0 R').firstMatch(page)![1]]!,
  ];
}

void main() {
  final binding = TestWidgetsFlutterBinding.ensureInitialized();
  final service = PdfService();
  final png = img.encodePng(img.Image(width: 48, height: 60));
  final empty = DocumentData(personalData: const PersonalData());
  final start = YearMonth(year: 2020, month: 1);
  final short = DocumentData(
    personalData: const PersonalData(
      firstName: 'Émilie',
      lastName: 'Marković',
      jobTitle: 'Engineer',
      email: 'person@example.org',
    ),
    languageCode: 'en',
    photoBytes: png,
    coverLetter: 'Dear team,\n\nThank you for considering my application.',
    signatureName: 'Émilie Marković',
    signaturePng: png,
    skills: const [Skill(id: '1', name: 'Documentation')],
    languages: const [
      Language(id: '1', name: 'German', level: LanguageLevel.native),
    ],
    experiences: [
      WorkExperience(
        id: '1',
        jobTitle: 'Engineer',
        company: 'Lab',
        startDate: start,
      ),
    ],
    educationEntries: [
      EducationEntry(
        id: '1',
        title: 'Degree',
        institution: 'School',
        startDate: start,
      ),
    ],
  );

  final templates = TemplateRegistry.available;

  test('Text-only projects share a full-width page and keep saved order in every template', () async {
    for (final template in templates) {
      final doc = pw.Document(compress: false);
      doc.addPage(
        template.resume(
          DocumentData(
            personalData: const PersonalData(),
            languageCode: 'en',
            projects: [
              ProjectEntry(
                id: 'a',
                title: 'FirstProject',
                description: 'First entry',
              ),
              ProjectEntry(
                id: 'hidden',
                title: 'HiddenProject',
                isActive: false,
              ),
              ProjectEntry(
                id: 'b',
                title: 'SecondProject',
                projectUrl: 'https://github.com/example/project',
              ),
            ],
          ),
          pw.ThemeData.base(),
          DocumentStyle(
            primary: PdfColor.fromInt(template.defaultColor),
            language: 'en',
          ),
        ),
      );
      final bytes = await doc.save();
      final pages = _pageStreams(bytes);
      final page = pages.firstWhere((page) => page.contains('FirstProject'));
      expect(
        page.indexOf('SecondProject'),
        greaterThan(page.indexOf('FirstProject')),
        reason: template.id,
      );
      expect(page, contains('GitHub'));
      expect(pages.join(), isNot(contains('HiddenProject')));
      expect(
        latin1.decode(bytes),
        contains('https://github.com/example/project'),
      );
    }
  });

  test('Category headings stay above their skills in every template', () async {
    for (final template in templates) {
      final doc = pw.Document(compress: false);
      doc.addPage(
        template.resume(
          DocumentData(
            personalData: const PersonalData(),
            languageCode: 'en',
            skills: const [
              Skill(id: '1', name: 'SkillA', categoryId: 'cat-b'),
              Skill(id: '2', name: 'SkillB', categoryId: 'cat-a'),
              Skill(id: '3', name: 'SkillC'),
            ],
            skillCategories: const [
              SkillCategory(id: 'cat-a', name: 'HeadingOne'),
              SkillCategory(id: 'cat-b', name: 'HeadingTwo'),
            ],
          ),
          pw.ThemeData.base(),
          DocumentStyle(
            primary: PdfColor.fromInt(template.defaultColor),
            language: 'en',
          ),
        ),
      );
      final source = _pageStreams(await doc.save()).join();
      final positions = [
        'HeadingOne',
        'SkillB',
        'HeadingTwo',
        'SkillA',
        'SkillC',
      ].map(source.indexOf).toList();
      expect(positions, everyElement(greaterThan(-1)), reason: template.id);
      expect(
        positions,
        orderedEquals([...positions]..sort()),
        reason: template.id,
      );
    }
  });

  test(
    'Every template keeps a short category whole and repeats a split heading',
    () async {
      Future<List<String>> render(
        DocumentTemplate template, {
        String language = 'de',
      }) async {
        final doc = pw.Document(compress: false);
        doc.addPage(
          template.resume(
            DocumentData(
              personalData: const PersonalData(
                jobTitle: 'Engineer',
                email: 'person@example.org',
              ),
              languageCode: language,
              skills: [
                for (final name in ['AlphaEins', 'AlphaZwei'])
                  Skill(id: name, name: name, categoryId: 'alpha'),
                for (var index = 1; index <= 80; index++)
                  Skill(
                    id: 'heavy$index',
                    name: 'Umfang$index',
                    categoryId: 'heavy',
                  ),
                for (final name in ['GammaEins', 'GammaZwei', 'GammaDrei'])
                  Skill(id: name, name: name, categoryId: 'short'),
              ],
              skillCategories: const [
                SkillCategory(id: 'alpha', name: 'ErsteKat'),
                SkillCategory(id: 'heavy', name: 'GrosseKat'),
                SkillCategory(id: 'short', name: 'KurzeKat'),
              ],
            ),
            pw.ThemeData.base(),
            DocumentStyle(
              primary: PdfColor.fromInt(template.defaultColor),
              language: language,
            ),
          ),
        );
        return _pageStreams(await doc.save());
      }

      for (final template in templates) {
        final pages = await render(template);
        final heavy = pages
            .where((page) => RegExp(r'Umfang\d').hasMatch(page))
            .toList();
        expect(heavy.length, greaterThan(1), reason: template.id);
        for (final page in heavy) {
          expect(page, contains('GrosseKat'), reason: template.id);
        }
        expect(pages.join(), contains('Fortsetzung'), reason: template.id);
        final short = pages.where((page) => page.contains('Gamma')).toList();
        expect(short, hasLength(1), reason: template.id);
        final page = short.single;
        expect(page, contains('KurzeKat'), reason: template.id);
        expect(
          page.indexOf('KurzeKat'),
          lessThan(page.indexOf('GammaEins')),
          reason: template.id,
        );
        expect(
          page.indexOf('GammaZwei'),
          lessThan(page.indexOf('GammaDrei')),
          reason: template.id,
        );
      }
      expect(
        (await render(templates.first, language: 'en')).join(),
        contains('Continued'),
      );
    },
  );

  test(
    'Profiles without categorized skills keep the flat skill layout',
    () async {
      for (final template in templates) {
        Future<String> render(List<SkillCategory> categories) async {
          final doc = pw.Document(compress: false);
          doc.addPage(
            template.resume(
              DocumentData(
                personalData: const PersonalData(),
                languageCode: 'en',
                skills: const [
                  Skill(id: '1', name: 'SkillA'),
                  Skill(id: '2', name: 'SkillB'),
                ],
                skillCategories: categories,
              ),
              pw.ThemeData.base(),
              DocumentStyle(
                primary: PdfColor.fromInt(template.defaultColor),
                language: 'en',
              ),
            ),
          );
          return _pageStreams(await doc.save()).join();
        }

        final legacy = await render(const []);
        final emptyCategories = await render(const [
          SkillCategory(id: 'cat-a', name: 'HeadingOne'),
        ]);

        expect(emptyCategories, legacy, reason: template.id);
        expect(emptyCategories, isNot(contains('HeadingOne')));
      }
    },
  );

  for (final template in templates) {
    test(
      '${template.name} portfolios adapt to aspect and continue long text in order',
      () async {
        final images = <String, Uint8List>{};
        for (final (name, width, height, color) in [
          ('Portrait', 440, 780, img.ColorRgb8(60, 110, 150)),
          ('Landscape', 780, 440, img.ColorRgb8(90, 130, 120)),
          ('Square', 620, 620, img.ColorRgb8(140, 96, 167)),
        ]) {
          final image = img.Image(width: width, height: height);
          img.fill(image, color: color);
          img.drawRect(
            image,
            x1: 2,
            y1: 2,
            x2: width - 3,
            y2: height - 3,
            color: img.ColorRgb8(255, 255, 255),
            thickness: 5,
          );
          for (var y = 55; y < height - 30; y += 86) {
            img.fillRect(
              image,
              x1: 22,
              y1: y,
              x2: width - 23,
              y2: y + 23,
              color: img.ColorRgb8(223, 229, 235),
            );
          }
          images[name] = img.encodePng(image);
        }
        final words = List.generate(
          550,
          (n) => 'portfolio${n.toString().padLeft(3, '0')}',
        );
        final projects = [
          ProjectEntry(id: 'First', title: 'TextBefore'),
          ProjectEntry(
            id: 'Portrait',
            title: 'PortraitPortfolio',
            description: 'A focused mobile workflow for tracking and reviewing synthetic records.',
            technologies: 'Flutter · Dart',
            projectUrl: 'https://github.com/example/portrait',
          ),
          ProjectEntry(
            id: 'Landscape',
            title: 'LandscapePortfolio',
            description:
                'A reporting workspace for reviewing synthetic trends.',
            projectUrl: 'https://example.org/landscape',
          ),
          ProjectEntry(
            id: 'Text',
            title: 'TextBetween',
            description: 'A independent study.',
          ),
          ProjectEntry(
            id: 'Square',
            title: 'SquarePortfolio',
            description: words.join(' '),
            projectUrl: 'https://example.org/square',
          ),
        ];
        final data = DocumentData(
          personalData: const PersonalData(
            firstName: 'Synthetic',
            lastName: 'Applicant',
          ),
          projects: projects,
          projectImages: images,
          languageCode: 'en',
        );
        final doc = pw.Document(compress: false);
        final resume = template.resume(
          data,
          pw.ThemeData.base(),
          DocumentStyle(
            paper: ['creative', 'elegant'].contains(template.id)
                ? const PdfColor.fromInt(0xfffaf5eb)
                : PdfColors.white,
            primary: const PdfColor(0, .35, .57),
            secondary: const PdfColor(.66, .35, .21),
            headingText: const PdfColor(.28, .12, .38),
            customPalette: true,
            language: 'en',
          ),
        );
        doc.addPage(resume);
        final bytes = await doc.save();
        final pages = _pageStreams(bytes);
        final positions = projects
            .map(
              (project) => pages.indexWhere(
                (page) =>
                    RegExp(r'\(([^()]*)\)\]TJ')
                        .allMatches(page)
                        .map((token) => token[1])
                        .join()
                        .contains(project.title),
              ),
            )
            .toList();
        expect(positions.every((p) => p >= 0), isTrue);
        for (var i = 1; i < positions.length; i++) {
          expect(positions[i], greaterThan(positions[i - 1]));
        }
        for (final (index, aspect) in [
          (1, 440 / 780),
          (2, 780 / 440),
          (4, 1.0),
        ]) {
          final page = pages[positions[index]];
          final image = RegExp(
            r'([\d.]+) 0 0 ([\d.]+) [\d.-]+ [\d.-]+ cm /I\d+ Do',
          ).firstMatch(page);
          expect(image, isNotNull, reason: '${template.name} image matrix');
          final drawing = image!;
          final imageWidth = double.parse(drawing[1]!);
          expect(imageWidth / double.parse(drawing[2]!), closeTo(aspect, .001));
          final titleIndex = page.indexOf('(${projects[index].title})');
          final detailIndex = page.indexOf(switch (index) {
            1 => '(focused)',
            2 => '(reporting)',
            _ => '(portfolio000)',
          });
          expect(titleIndex, inInclusiveRange(0, drawing.start - 1));
          expect(detailIndex, greaterThan(drawing.end));
          if (index == 1) {
            // Wider and taller than the former half-page portrait column.
            expect(double.parse(drawing[2]!), greaterThan(400));
            if (template is StyledTemplate) {
              expect(imageWidth, greaterThan(270));
            }
            final technologies = page.indexOf('(Technologies:)');
            expect(technologies, greaterThan(detailIndex));
            expect(page.indexOf('(GitHub)'), greaterThan(technologies));
          }
          if (index == 2) {
            expect(
              imageWidth,
              closeTo(
                PdfPageFormat.a4.width - resume.resolvedMargin!.horizontal - 2,
                .5,
              ),
            );
          }
        }
        expect(
          RegExp(r'portfolio\d{3}').allMatches(pages.join()).map((m) => m[0]),
          words,
        );
        expect(pages.length - positions.last, greaterThan(1));
        expect(pages.last, contains('[(${pages.length})]TJ'));
        expect(pages[positions[1]], contains('0.28 0.12 0.38 rg'));
        final raw = latin1.decode(bytes);
        for (final target in [
          'https://github.com/example/portrait',
          'https://example.org/landscape',
          'https://example.org/square',
        ]) {
          expect(raw, contains(target));
        }
        final output = Platform.environment['BS_QA_PDF_DIR'];
        if (output != null) {
          await File('$output/${template.id}-portfolios.pdf')
              .writeAsBytes(bytes);
        }
      },
    );
  }

  test('Generated covers retain separate contact groups and exact online targets', () async {
    const linkedIn =
        'https://www.linkedin.com/in/synthetic-applicant-with-a-long-public-profile';
    const github = 'https://github.com/synthetic-applicant';
    const website = 'https://example.org/portfolio';
    const email = 'alexandra.hoffmann.design@example-studio.com';
    final data = DocumentData(
      personalData: const PersonalData(
        firstName: 'Synthetic',
        lastName: 'Applicant',
        street: 'Example Street 42',
        city: 'Berlin',
        email: email,
        website: website,
        linkedIn: linkedIn,
        github: github,
      ),
      photoBytes: png,
      languageCode: 'en',
    );
    for (final template in templates) {
      final doc = pw.Document(compress: false);
      doc.addPage(
        template.cover(
          data,
          pw.ThemeData.base(),
          DocumentStyle(
            primary: PdfColor.fromInt(template.defaultColor),
            language: 'en',
          ),
        ),
      );
      final bytes = await doc.save();
      final cover = _pageStreams(bytes).single;
      final raw = latin1.decode(bytes);
      for (final target in ['mailto:$email', website, linkedIn, github]) {
        expect(raw, contains(target), reason: template.id);
      }
      expect(cover, contains('($email)'), reason: template.id);
      expect(cover, contains('(LinkedIn)'), reason: template.id);
      expect(cover, isNot(contains('[(1)]TJ')), reason: template.id);
      final output = Platform.environment['BS_QA_PDF_DIR'];
      if (output != null) {
        await File('$output/${template.id}-contacts.pdf').writeAsBytes(bytes);
      }
    }
  });

  test('All templates retain exact contact and project URI targets and pack short additional information', () async {
    const email = 'long.first-and-last-name@example.org';
    const website = 'example.org/team/portfolio';
    const linkedIn = 'https://www.linkedin.com/in/synthetic-applicant';
    const github = 'https://github.com/synthetic-applicant/portfolio';
    const projectUrl = 'https://example.org/project/release-notes?version=1';
    for (final template in templates) {
      final result = await service.generate(
        DocumentData(
          personalData: PersonalData(
            birthDate: DateTime(1994, 5, 15),
            phone: '+49 231.123456',
            email: email,
            website: website,
            linkedIn: linkedIn,
            github: github,
          ),
          customSections: const [
            CustomSection(
              id: 'extra',
              title: 'Availability',
              text: 'On request.',
            ),
          ],
          projects: [
            ProjectEntry(
              id: 'project',
              title: 'Portfolio',
              projectUrl: projectUrl,
            ),
          ],
          languageCode: 'en',
        ),
        DocumentDesign(templateId: template.id, primary: template.defaultColor),
      );
      final raw = latin1.decode(result.bytes);
      for (final target in [
        'mailto:$email',
        'https://$website',
        linkedIn,
        github,
        projectUrl,
      ]) {
        expect(raw, contains(target), reason: template.id);
      }
      expect(raw, isNot(contains('https://15.05.1994')), reason: template.id);
      expect(
        _pageCount(result.bytes),
        inInclusiveRange(1, 2),
        reason: template.id,
      );
    }
  });

  test(
    'Independent palette and text roles reach their intended PDF pages',
    () async {
      final template = TemplateRegistry.resolve('creative');
      final fonts = pw.ThemeData.base();
      const body = PdfColor(0, 1, 1);
      final style = DocumentStyle(
        primary: const PdfColor(1, 0, 0),
        secondary: const PdfColor(0, 0, 1),
        coverText: const PdfColor(1, 0, 1),
        headingText: const PdfColor(0, 1, 0),
        bodyText: body,
        language: 'en',
      );
      final document = pw.Document(compress: false);
      document.addPage(template.cover(short, fonts, style));
      CoverLetterDocument.add(
        document,
        fonts,
        pageTheme: template.letterTheme(fonts, style),
        text: short.coverLetter,
        name: short.signatureName,
        textColor: style.bodyText,
      );
      document.addPage(template.resume(short, fonts, style));
      final pages = _pageStreams(await document.save());
      expect(pages.first.contains('0 0 1 rg'), isTrue); // secondary artwork
      expect(pages.first.contains('1 0 1 rg'), isTrue); // cover text
      expect(pages.first.contains('0 1 0 rg'), isFalse);
      expect(pages[1].contains('0 1 1 rg'), isTrue); // plain letter
      expect(pages[2].contains('0 1 0 rg'), isTrue); // CV headings
      expect(pages[2].contains('0 1 1 rg'), isTrue); // CV body
      expect(
        pages[2].contains('0 0 1 rg'),
        isTrue,
      ); // independently colored section bar
    },
  );

  test(
    'Poor contrast is advisory and does not prevent PDF generation',
    () async {
      final design = const DocumentDesign(mode: CoverMode.template)
          .withColor(DocumentColorRole.bodyText, 0xffffffff);
      final result = await service.generate(short, design);
      expect(result.lowContrast, isTrue);
      expect(result.bytes, isNotEmpty);
      expect(
        (await service.generate(short, const DocumentDesign())).lowContrast,
        isFalse,
      );
    },
  );

  for (final template in templates) {
    DocumentDesign design(CoverMode mode) => DocumentDesign(
      templateId: template.id,
      primary: template.defaultColor,
      mode: mode,
    );

    test(
      '${template.name} allocates a continuous line for ordinary email',
      () async {
        const email = 'alexandra.hoffmann.design@example-studio.com';
        final oversized = '${'alexandra.hoffmann.' * 8}work@example-studio.com';
        final doc = pw.Document(compress: false);
        for (final address in [email, oversized]) {
          doc.addPage(
            template.cover(
              DocumentData(
                personalData: PersonalData(
                  firstName: 'Alexandra',
                  lastName: 'Hoffmann',
                  city: 'Berlin',
                  email: address,
                  phone: '+49 30 555 0180',
                ),
              ),
              pw.ThemeData.base(),
              DocumentStyle(
                primary: PdfColor.fromInt(template.defaultColor),
                language: 'en',
              ),
            ),
          );
        }
        final pages = _pageStreams(await doc.save());
        expect(pages.first.contains('($email)'), isTrue);
        expect(pages.first, isNot(contains('[(1)]TJ')));
        expect(pages.last, isNot(contains('[(2)]TJ')));
        expect(pages.last.contains('(m)'), isFalse);
        final fragments = RegExp(r'\(([a-z.@-]+)\)')
            .allMatches(pages.last)
            .map((match) => match[1]!)
            .join();
        expect(fragments.contains(oversized), isTrue);
      },
    );

    test(
      '${template.name} renders empty and short PDFs with either generated cover setting',
      () async {
        final shortPages =
            ['classic', 'minimal', 'academic', 'bold'].contains(template.id)
            ? 3
            : 2;
        for (final (data, basePages) in [(empty, 1), (short, shortPages)]) {
          for (final mode in [CoverMode.none, CoverMode.template]) {
            final result = await service.generate(data, design(mode));
            expect(result.multiple, isFalse);
            expect(
              _pageCount(result.bytes),
              basePages + (mode == CoverMode.template ? 1 : 0),
            );
          }
        }
        await expectLater(
          service.generate(short, design(CoverMode.custom)),
          throwsA(CoverError.unreadable),
        );
      },
    );

    test('${template.name} keeps all ordered content through page breaks', () async {
      List<String> words(String prefix) => List.generate(
        820,
        (index) => '$prefix${index.toString().padLeft(4, '0')}',
      );
      final work = words('work');
      final school = words('school');
      final project = words('project');
      final extra = words('extra');
      final data = DocumentData(
        personalData: const PersonalData(
          firstName: 'Candidate',
          email: 'contact@example.org',
        ),
        languageCode: 'en',
        coverLetter: 'Letter line.\n' * 130,
        signatureName: 'Signature marker',
        signaturePng: png,
        skills: [
          for (var index = 0; index < 130; index++)
            Skill(
              id: '$index',
              name: 'skill${index.toString().padLeft(4, '0')}',
            ),
          const Skill(id: 'inactive', name: 'HiddenSkill', isActive: false),
        ],
        languages: short.languages,
        experiences: [
          WorkExperience(
            id: '1',
            jobTitle: 'WorkRole',
            company: 'Lab',
            startDate: start,
            description: work.join(' '),
          ),
        ],
        educationEntries: [
          EducationEntry(
            id: '1',
            title: 'Degree',
            institution: 'School',
            startDate: start,
            description: school.join(' '),
          ),
        ],
        projects: [
          ProjectEntry(
            id: '1',
            title: 'Portfolio',
            description: project.join(' '),
            projectUrl: 'https://example.org/project',
          ),
        ],
        projectImages: {'1': png},
        customSections: [
          CustomSection(
            id: '1',
            title: 'Writing',
            text: '${extra.join(' ')}\r\n\r\nEndMarker',
          ),
          const CustomSection(id: '2', title: 'NextSection'),
        ],
      );
      final style = DocumentStyle(
        primary: const PdfColor.fromInt(0xff5d226b),
        language: 'en',
      );
      final fonts = pw.ThemeData.base();
      final doc = pw.Document(compress: false);
      doc.addPage(template.cover(data, fonts, style));
      final letterPages = CoverLetterDocument.add(
        doc,
        fonts,
        pageTheme: template.letterTheme(fonts, style),
        text: data.coverLetter,
        name: data.signatureName,
        signature: data.signaturePng,
      );
      doc.addPage(template.resume(data, fonts, style));
      final bytes = await doc.save();
      final reviewDirectory = Platform.environment['BS_QA_PDF_DIR'];
      if (reviewDirectory != null) {
        await File('$reviewDirectory/${template.id}-long.pdf')
            .writeAsBytes(bytes);
        final sample = await service.generate(
          short,
          DocumentDesign(
            templateId: template.id,
            primary: template.defaultColor,
            mode: CoverMode.template,
          ),
        );
        await File('$reviewDirectory/${template.id}-short.pdf')
            .writeAsBytes(sample.bytes);
      }
      final pages = _pageStreams(bytes);
      expect(pages, hasLength(_pageCount(bytes)));
      expect(letterPages, greaterThan(1));
      expect(pages.first.toLowerCase().contains('application'), isTrue);
      expect(pages[letterPages], contains('Signature'));
      expect(pages.join(), isNot(contains('HiddenSkill')));
      expect(RegExp('Signature').allMatches(pages.join()), hasLength(1));
      final resume = pages.skip(1 + letterPages).toList();
      expect(resume.first.toLowerCase().contains('curriculum'), isTrue);
      expect(resume.every((page) => page.contains('(Application)')), isTrue);
      expect(resume.join().contains('WorkRole'), isTrue);
      final workPage = resume.indexWhere((page) => page.contains('work0819'));
      final educationPage = resume.indexWhere(
        (page) => page.contains('school0000'),
      );
      final lastEducation = resume.indexWhere(
        (page) => page.contains('school0819'),
      );
      final additionalPage = resume.indexWhere(
        (page) => page.contains('extra0000'),
      );
      final lastAdditional = resume.indexWhere(
        (page) => page.contains('NextSection'),
      );
      final projectPage = resume.indexWhere(
        (page) => page.contains('project0000'),
      );
      expect(educationPage, greaterThanOrEqualTo(workPage));
      expect(additionalPage, greaterThanOrEqualTo(lastEducation));
      expect(projectPage, greaterThan(lastAdditional));
      for (final (prefix, expected) in [
        ('work', work),
        ('school', school),
        ('project', project),
        ('extra', extra),
      ]) {
        expect(
          RegExp('$prefix\\d{4}')
              .allMatches(resume.join())
              .map((match) => match[0]),
          expected,
          reason:
              '$prefix text must continue in order with every word present once',
        );
      }
      expect(RegExp(r'skill\d{4}').allMatches(resume.join()), hasLength(130));
      expect(
        resume.join().indexOf('EndMarker'),
        lessThan(resume.join().indexOf('NextSection')),
      );
      expect(latin1.decode(bytes), contains('/URI'));
    });
  }

  for (final id in ['modern', 'creative', 'elegant', 'corporate']) {
    test(
      '$id assigns separate sidebars and skips an empty work phase',
      () async {
        final template = TemplateRegistry.resolve(id);
        final skills = List.generate(
          120,
          (i) => Skill(id: '$i', name: 'SkillMarker$i'),
        );
        final education = EducationEntry(
          id: 'e',
          title: 'EducationMarker',
          institution: 'School',
          startDate: YearMonth(year: 2020, month: 1),
        );
        Future<List<String>> render(DocumentData data) async {
          final doc = pw.Document(compress: false);
          doc.addPage(
            template.resume(
              data,
              pw.ThemeData.base(),
              DocumentStyle(
                language: 'en',
                primary: PdfColor.fromInt(template.defaultColor),
              ),
            ),
          );
          return _pageStreams(await doc.save());
        }

        final pages = await render(
          DocumentData(
            personalData: PersonalData(
              email: 'contactMarker@example.org',
              summary: 'ContactOverflow ' * 900,
            ),
            skills: skills,
            languages: const [
              Language(
                id: 'l',
                name: 'LanguageMarker',
                level: LanguageLevel.b2,
              ),
            ],
            experiences: [
              WorkExperience(
                id: 'w',
                jobTitle: 'WorkMarker',
                company: 'Company',
                startDate: YearMonth(year: 2021, month: 1),
              ),
            ],
            educationEntries: [education],
          ),
        );
        final educationPage = pages.indexWhere(
          (page) => page.contains('EducationMarker'),
        );
        expect(educationPage, greaterThan(1));
        expect(pages.first, contains('ContactOverflow'));
        expect(pages.take(educationPage).join(), contains('WorkMarker'));
        expect(pages.first, contains('contactMarker@'));
        expect(pages.first, contains('example.org'));
        expect(
          pages.take(educationPage).join().contains('SkillMarker'),
          isFalse,
        );
        expect(
          pages.skip(educationPage).join().contains('ContactOverflow'),
          isFalse,
        );
        expect(pages[educationPage].contains('SkillMarker0'), isTrue);
        expect(
          RegExp(r'SkillMarker\d+').allMatches(pages.join()).map((m) => m[0]),
          skills.map((skill) => skill.name),
        );
        expect(RegExp('LanguageMarker').allMatches(pages.join()), hasLength(1));
        final onlyEducation = await render(
          DocumentData(
            personalData: const PersonalData(),
            educationEntries: [education],
            skills: [skills.first],
          ),
        );
        expect(onlyEducation, hasLength(1));
        expect(onlyEducation.single.contains('EducationMarker'), isTrue);
        final onlySkills = await render(
          DocumentData(
            personalData: const PersonalData(),
            skills: [skills.first],
          ),
        );
        expect(onlySkills, hasLength(1));
        expect(onlySkills.single.contains('SkillMarker0'), isTrue);
      },
    );
  }

  test(
    'Modern retains a sidebar that continues beyond the main CV column',
    () async {
      final sidebar = List.generate(
        240,
        (index) => Skill(
          id: '$index',
          name: 'sidebar${index.toString().padLeft(3, '0')}',
        ),
      );
      final data = DocumentData(
        personalData: PersonalData(
          firstName: 'Candidate',
          website: 'https://example.org/${'Z' * 1800}',
        ),
        skills: sidebar,
        coverLetter: 'Letter line.\n' * 130,
        signatureName: 'Candidate',
        signaturePng: png,
      );
      final style = DocumentStyle(
        primary: PdfColor.fromInt(StyledTemplate.modern.defaultColor),
      );
      final doc = pw.Document(compress: false);
      doc.addPage(
        StyledTemplate.modern.resume(data, pw.ThemeData.base(), style),
      );
      final resume = _pageStreams(await doc.save());
      final source = resume.join();
      expect(resume, hasLength(greaterThan(2)));
      expect(resume.last.contains('sidebar239'), isTrue);
      expect(
        resume.skip(1).any((page) => page.contains('Lebenslauf')),
        isFalse,
      );
      expect(
        RegExp(r'sidebar\d{3}').allMatches(source).map((match) => match[0]),
        sidebar.map((skill) => skill.name),
      );
      expect(RegExp('Z').allMatches(source).length, 1800);
      final result = await service.generate(
        data,
        const DocumentDesign(
          templateId: 'modern',
          primary: 0xff2563eb,
          mode: CoverMode.template,
        ),
      );
      expect(result.multiple, isTrue);
      expect(_pageCount(result.bytes), greaterThan(5));
    },
  );

  test('All templates pass custom cover, rendered document and certificates to the merger in order', () async {
    const combiner = MethodChannel('pdf_combiner');
    const printing = 'net.nfet.printing';
    const codec = StandardMethodCodec();
    final messenger = binding.defaultBinaryMessenger;
    final cover = await CustomCoverDocument.prepare('cover.png', png);
    final certificate = await CustomCoverDocument.prepare(
      'certificate.png',
      img.encodePng(img.Image(width: 24, height: 12)),
    );
    var merges = 0;
    messenger.setMockMethodCallHandler(combiner, (call) async {
      expect(call.method, 'mergeMultiplePDF');
      final paths = (call.arguments['paths'] as List).cast<String>();
      final inputs = await Future.wait(
        paths.map((path) => File(path).readAsBytes()),
      );
      expect(inputs, hasLength(3));
      expect(inputs.first, cover);
      final generatedPages = _pageCount(inputs[1]);
      expect(generatedPages, inInclusiveRange(2, 3));
      expect(inputs.last, certificate);
      final merged = pw.Document();
      for (var index = 0; index < generatedPages + 2; index++) {
        merged.addPage(pw.Page(build: (_) => pw.SizedBox()));
      }
      final path = call.arguments['outputDirPath'] as String;
      await File(path).writeAsBytes(await merged.save());
      merges++;
      return path;
    });
    final printingChannel = MethodChannel(printing);
    messenger.setMockMethodCallHandler(printingChannel, (call) async {
      expect(call.method, 'rasterPdf');
      final job = call.arguments['job'];
      Future<void> reply(String name, Map<String, Object> args) =>
          messenger.handlePlatformMessage(
            printing,
            codec.encodeMethodCall(MethodCall(name, args)),
            (_) {},
          );
      Future<void>(() async {
        for (
          var page = 0;
          page < _pageCount(call.arguments['doc'] as Uint8List);
          page++
        ) {
          await reply('onPageRasterized', {
            'job': job,
            'width': 1,
            'height': 1,
            'image': Uint8List(4),
          });
        }
        await reply('onPageRasterEnd', {'job': job});
      });
      return null;
    });
    addTearDown(() {
      messenger.setMockMethodCallHandler(combiner, null);
      messenger.setMockMethodCallHandler(printingChannel, null);
    });
    for (final template in templates) {
      final result = await service.generate(
        short,
        DocumentDesign(
              templateId: template.id,
              primary: template.defaultColor,
              mode: CoverMode.custom,
            )
            .withColor(DocumentColorRole.coverText, 0xffff00ff)
            .withColor(DocumentColorRole.headingText, 0xff116070)
            .withColor(DocumentColorRole.bodyText, 0xff332244),
        customPage: cover,
        certificates: [(bytes: certificate, pages: 1)],
      );
      expect(_pageCount(result.bytes), inInclusiveRange(4, 5));
    }
    expect(merges, templates.length);
  });
}
