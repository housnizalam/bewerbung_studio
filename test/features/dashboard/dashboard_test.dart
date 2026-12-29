import 'dart:convert';
import 'dart:io';

import 'package:bewerbung_studio/app/app.dart';
import 'package:bewerbung_studio/core/providers/storage_providers.dart';
import 'package:bewerbung_studio/core/storage/storage_paths.dart';
import 'package:bewerbung_studio/document_engine/services/pdf_export_service.dart';
import 'package:bewerbung_studio/features/certificates/pages/certificates_page.dart';
import 'package:bewerbung_studio/features/cover_letter/pages/cover_letter_page.dart';
import 'package:bewerbung_studio/features/custom_sections/pages/custom_sections_page.dart';
import 'package:bewerbung_studio/features/dashboard/pages/dashboard_page.dart';
import 'package:bewerbung_studio/features/dashboard/widgets/dashboard_design.dart';
import 'package:bewerbung_studio/features/design/models/document_design.dart';
import 'package:bewerbung_studio/features/design/pages/design_page.dart';
import 'package:bewerbung_studio/features/design/providers/design_provider.dart';
import 'package:bewerbung_studio/features/education/pages/education_page.dart';
import 'package:bewerbung_studio/features/languages/pages/languages_page.dart';
import 'package:bewerbung_studio/features/pdf_export/pages/pdf_export_page.dart';
import 'package:bewerbung_studio/features/personal_data/models/personal_data.dart';
import 'package:bewerbung_studio/features/personal_data/navigation/personal_data_section.dart';
import 'package:bewerbung_studio/features/personal_data/providers/personal_data_provider.dart';
import 'package:bewerbung_studio/features/personal_data/widgets/personal_data_content.dart';
import 'package:bewerbung_studio/features/projects/pages/projects_page.dart';
import 'package:bewerbung_studio/features/settings/models/app_settings.dart';
import 'package:bewerbung_studio/features/skills/pages/skills_page.dart';
import 'package:bewerbung_studio/features/skills/providers/skills_provider.dart';
import 'package:bewerbung_studio/features/work_experience/pages/work_experience_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:printing/printing.dart';

class _LocalExport extends PdfExportService {
  _LocalExport(this.target);
  final File target;
  int saves = 0;
  @override
  Future<String?> savePdf({
    required Uint8List bytes,
    String suggestedName = 'Bewerbung.pdf',
    String? initialDirectory,
  }) async {
    ++saves;
    await target.writeAsBytes(bytes);
    return target.path;
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late StoragePaths paths;
  late ProviderContainer container;
  late _LocalExport export;

  setUp(() async {
    paths = StoragePaths(
      await Directory.systemTemp.createTemp('dashboard_test_'),
    );
    await paths.createDirectories();
    export = _LocalExport(
      File('${paths.rootDirectory.path}/application-export.pdf'),
    );
    container = ProviderContainer(
      overrides: [
        storagePathsProvider.overrideWithValue(paths),
        pdfExportServiceProvider.overrideWithValue(export),
      ],
    );
  });

  tearDown(() async {
    container.dispose();
    await paths.rootDirectory.delete(recursive: true);
  });

  Future<void> start(
    WidgetTester tester, {
    String language = 'en',
    Size size = const Size(1400, 900),
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: BewerbungStudioApp(
          initialSettings: AppSettings(languageCode: language),
        ),
      ),
    );
  }

  Future<void> until(WidgetTester tester, Finder finder) async {
    for (var attempt = 0; attempt < 160; attempt++) {
      if (finder.evaluate().isNotEmpty) return;
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 12)),
      );
      await tester.pump(const Duration(milliseconds: 20));
    }
    expect(finder, findsWidgets);
  }

  Future<void> tap(WidgetTester tester, Finder finder) async {
    await until(tester, finder);
    await tester.ensureVisible(finder);
    await tester.tap(finder);
    await tester.pump();
  }

  Finder dataCard(PersonalDataSection section) => find.byKey(ValueKey(section));
  Finder count(PersonalDataSection section, String label) => find.descendant(
    of: dataCard(section),
    matching: find.byWidgetPredicate(
      (widget) => widget is Semantics && widget.properties.label == label,
    ),
  );
  Finder nav(String label) => find.widgetWithText(ListTile, label);

  testWidgets(
    'Empty profile and saved totals localize at a smaller window size',
    (tester) async {
      await start(tester, language: 'de', size: const Size(790, 710));
      await until(
        tester,
        find.text(
          'Fügen Sie Ihren Namen, Ihre Berufsbezeichnung und Ihre Kontaktdaten hinzu.',
        ),
      );
      expect(find.text('Mein Profil'), findsOneWidget);
      expect(find.text('Aktuelles Design'), findsOneWidget);
      expect(find.text('Schnellaktionen'), findsOneWidget);
      await until(
        tester,
        count(PersonalDataSection.skills, '0 gesamt · 0 aktiv'),
      );
      await until(tester, find.text('Classic'));
      expect(find.textContaining('#17465B'), findsOneWidget);
      expect(find.textContaining('Sekundärfarbe'), findsNothing);
      expect(tester.takeException(), isNull);
      await tap(tester, find.text('EN'));
      expect(find.text('My Profile'), findsOneWidget);
      expect(find.text('Current Design'), findsOneWidget);
      expect(
        count(PersonalDataSection.skills, '0 total · 0 active'),
        findsOneWidget,
      );
      final skills = dataCard(PersonalDataSection.skills);
      final custom = dataCard(PersonalDataSection.customSections);
      expect(
        tester.getTopLeft(custom).dy,
        greaterThan(tester.getTopLeft(skills).dy),
      );
      tester.view.physicalSize = const Size(1920, 1000);
      await tester.pumpAndSettle();
      expect(tester.getTopLeft(custom).dy, tester.getTopLeft(skills).dy);
      expect(
        tester.getTopRight(custom).dx - tester.getTopLeft(skills).dx,
        greaterThan(1500),
      );
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'Populated dashboard shows saved profile, counts and palette and refreshes after Save',
    (tester) async {
      const sections = {
        'skills': {'name': 'Dart'},
        'languages': {'name': 'German', 'level': 'c2'},
        'workExperience': {
          'jobTitle': 'Engineer',
          'company': 'Studio',
          'startDate': '2021-01',
        },
        'education': {
          'title': 'Engineering',
          'institution': 'Academy',
          'startDate': '2018-01',
        },
        'projects': {'title': 'Library'},
        'certificates': {
          'fileKey': 'certificate_sample',
          'filename': 'sample.pdf',
        },
        'customSections': {'title': 'Volunteering'},
      };
      await tester.runAsync(() async {
        final profile = container.read(profileStorageProvider);
        for (final section in sections.entries) {
          await profile.writeSection(
            section: section.key,
            value: [
              {...section.value, 'id': '${section.key}-active'},
              {
                ...section.value,
                'id': '${section.key}-inactive',
                'isActive': false,
              },
            ],
          );
        }
        final png = img.encodePng(img.Image(width: 8, height: 10));
        final photo = await container
            .read(profilePhotoServiceProvider)
            .savePhoto(bytes: png, fileName: 'profile.png');
        await profile.writeSection(
          section: 'personalData',
          value: PersonalData(
            firstName: 'Alex',
            lastName: 'Taylor',
            jobTitle: 'Product Engineer',
            email: 'alex@example.org',
            city: 'Berlin',
            photoPath: photo,
          ).toJson(),
        );
        await container.read(designProvider.future);
        final design = container.read(designProvider.notifier);
        design
          ..select('creative')
          ..color(0xff195c51)
          ..color(0xffa64c38, role: DocumentColorRole.secondary)
          ..mode(CoverMode.template);
        await design.save();
      });

      await start(tester);
      await until(tester, find.text('Alex Taylor'));
      expect(find.text('Product Engineer'), findsOneWidget);
      expect(find.text('alex@example.org'), findsOneWidget);
      await until(tester, find.byKey(const ValueKey('dashboard-photo')));
      await until(tester, find.text('Creative'));
      expect(find.text('Template cover page'), findsOneWidget);
      expect(find.textContaining('#195C51'), findsOneWidget);
      expect(find.textContaining('#A64C38'), findsOneWidget);
      for (final section in PersonalDataSection.values.skip(1)) {
        await until(tester, count(section, '2 total · 1 active'));
      }

      final skills = container.read(skillsProvider.notifier);
      skills.addSkill('Flutter');
      container.read(designProvider.notifier).color(0xff123456);
      await tester.pump();
      expect(
        count(PersonalDataSection.skills, '2 total · 1 active'),
        findsOneWidget,
      );
      expect(find.textContaining('#123456'), findsNothing);
      final person = container.read(personalDataProvider).requireValue;
      await tester.runAsync(() async {
        await skills.save();
        await container.read(designProvider.notifier).save();
        await container
            .read(personalDataProvider.notifier)
            .save(person.copyWith(jobTitle: 'Engineering Lead'));
      });
      await until(
        tester,
        count(PersonalDataSection.skills, '3 total · 2 active'),
      );
      expect(find.textContaining('#123456'), findsOneWidget);
      expect(find.text('Engineering Lead'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'Dashboard cards open their destinations and quick actions preview or save the PDF',
    (tester) async {
      const channel = MethodChannel('net.nfet.printing');
      const codec = StandardMethodCodec();
      final messenger = tester.binding.defaultBinaryMessenger;
      var thumbnailRequests = 0;
      messenger.setMockMethodCallHandler(channel, (call) async {
        if (call.method == 'printingInfo') return {'canRaster': true};
        if (call.method != 'rasterPdf') return null;
        final arguments = call.arguments as Map;
        final job = arguments['job'];
        if (arguments['pages'] is List &&
            (arguments['pages'] as List).length == 1) {
          thumbnailRequests++;
        }
        Future<void> reply(String name, Map<String, Object> args) =>
            messenger.handlePlatformMessage(
              channel.name,
              codec.encodeMethodCall(MethodCall(name, args)),
              (_) {},
            );
        Future<void>(() async {
          await reply('onPageRasterized', {
            'job': job,
            'width': 1,
            'height': 1,
            'image': Uint8List.fromList([20, 40, 60, 255]),
          });
          await reply('onPageRasterEnd', {'job': job});
        });
        return null;
      });
      addTearDown(() => messenger.setMockMethodCallHandler(channel, null));
      await start(tester);
      final previewImage = find.descendant(
        of: find.byType(DashboardDesign),
        matching: find.byType(Image),
      );
      await until(tester, previewImage);
      expect(thumbnailRequests, greaterThan(0));
      for (final (section, type) in [
        (PersonalDataSection.skills, SkillsPage),
        (PersonalDataSection.languages, LanguagesPage),
        (PersonalDataSection.experience, WorkExperiencePage),
        (PersonalDataSection.education, EducationPage),
        (PersonalDataSection.projects, ProjectsPage),
        (PersonalDataSection.certificates, CertificatesPage),
        (PersonalDataSection.customSections, CustomSectionsPage),
      ]) {
        await tap(tester, dataCard(section));
        expect(find.byType(type), findsOneWidget);
        await tap(tester, nav('Dashboard'));
      }
      await tap(tester, find.text('Edit personal information'));
      expect(find.byType(PersonalDataContent), findsOneWidget);
      await tap(tester, nav('Dashboard'));
      await tap(tester, find.text('Edit cover letter'));
      expect(find.byType(CoverLetterPage), findsOneWidget);
      await tap(tester, nav('Dashboard'));
      await tap(tester, find.text('Change design').first);
      expect(find.byType(DesignPage), findsOneWidget);
      await tap(tester, nav('Dashboard'));
      await tap(tester, find.text('Preview application'));
      await until(tester, find.byType(PdfPreview));
      expect(export.saves, 0);
      await tap(tester, nav('Dashboard'));
      await tap(
        tester,
        find.descendant(
          of: find.byType(DashboardPage),
          matching: find.text('Export PDF'),
        ),
      );
      await until(tester, find.text('Save PDF'));
      await until(tester, find.byType(SnackBar));
      expect(export.saves, 1);
      expect(
        latin1.decode(export.target.readAsBytesSync()),
        startsWith('%PDF-'),
      );
      expect(tester.takeException(), isNull);
    },
  );
}
