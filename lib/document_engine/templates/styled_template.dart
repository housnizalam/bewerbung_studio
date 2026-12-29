import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../components/contact_information_block.dart';
import '../components/document_links.dart';
import '../components/document_footer.dart';
import '../components/education_block.dart';
import '../components/experience_entry.dart';
import '../components/languages_block.dart';
import '../components/document_pagination.dart';
import '../components/resume_flow.dart';
import '../components/skill_category_block.dart';
import '../components/work_experience_block.dart';
import '../models/document_data.dart';
import '../theme/document_style.dart';
import 'document_template.dart';
import 'reference_cover.dart';
import 'reference_project.dart';

enum StyledTemplate implements DocumentTemplate {
  modern('modern', 'Modern', 0xff2563eb),
  minimal('minimal', 'Minimal', 0xff374151),
  executive('executive', 'Executive', 0xff192d46);

  const StyledTemplate(this.id, this.name, this.defaultColor);

  @override
  final String id;
  @override
  final String name;
  @override
  final int defaultColor;

  static const _sidebarWidth = 130.0;
  static const _gutter = 30.0;
  static final _serif = pw.Font.times();
  static final _serifBold = pw.Font.timesBold();

  bool get _hasSidebar => this == modern;
  bool get _formal => this == executive;
  ReferenceProjectDesign get _projectDesign => switch (this) {
    modern => ReferenceProjectDesign.modern,
    minimal => ReferenceProjectDesign.minimal,
    executive => ReferenceProjectDesign.executive,
  };

  pw.TextStyle _display(
    DocumentStyle style,
    double size, {
    PdfColor? fallback,
    PdfColor? background,
  }) => switch (this) {
    modern => style.title(size, fallback: fallback, background: background),
    minimal => pw.TextStyle(
      font: _serifBold,
      fontSize: size,
      color: style.headingColor(
        fallback ?? style.accent,
        background: background,
      ),
    ),
    executive => pw.TextStyle(
      font: _serif,
      fontSize: size,
      color: style.headingColor(
        fallback ?? style.accent,
        background: background,
      ),
    ),
  };

  pw.TextStyle _sectionStyle(DocumentStyle style) => switch (this) {
    modern => style.title(17, fallback: DocumentStyle.ink),
    minimal => _display(style, 17),
    executive => _display(style, 19),
  };

  pw.TextStyle _entryTitle(DocumentStyle style) => switch (this) {
    modern => style.title(13, fallback: DocumentStyle.ink),
    minimal => style.title(11, fallback: DocumentStyle.ink),
    executive => _display(style, 14).copyWith(font: _serifBold),
  };

  // SECTION: Skill category labels sit below the section heading.
  SkillCategoryBlock _categoryBlock(
    DocumentStyle style, {
    bool sidebar = false,
  }) {
    final surface = sidebar ? deepAccent(style) : style.paper;
    final fallback = sidebar ? PdfColors.white : style.accent;
    final heading = switch (this) {
      modern => style.title(12, fallback: fallback, background: surface),
      minimal => _display(style, 12.5, fallback: fallback, background: surface),
      executive => _display(
        style,
        12.5,
        fallback: fallback,
        background: surface,
      ).copyWith(font: _serifBold),
    };
    final rule = sidebar
        ? mix(deepAccent(style), PdfColors.white, .38)
        : _formal
        ? champagne(style)
        : DocumentStyle.rule;
    return SkillCategoryBlock(
      continuedLabel: style.label('Fortsetzung', 'Continued'),
      headingGap: sidebar ? 6 : 7,
      blockGap: _formal ? 16 : 14,
      header: (title, {required first, required continued}) => pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          if (!first && _formal) ...[
            pw.Row(
              children: [
                pw.Container(width: 30, height: 1, color: rule),
                pw.SizedBox(width: 6),
                pw.Expanded(
                  child: pw.Container(
                    height: .5,
                    color: mix(champagne(style), ivory, .55),
                  ),
                ),
              ],
            ),
            pw.SizedBox(height: 7),
          ] else if (!first) ...[
            pw.Container(height: .5, color: rule),
            pw.SizedBox(height: 6),
          ],
          SkillCategoryBlock.text(
            title,
            heading.copyWith(letterSpacing: _formal ? .3 : 0),
          ),
        ],
      ),
    );
  }

  static const _cvMargin = pw.EdgeInsets.fromLTRB(40, 35, 40, 23);

  pw.PageTheme _pageTheme(
    pw.ThemeData fonts,
    DocumentStyle style, {
    bool resume = false,
    DocumentPagination? pagination,
  }) => pw.PageTheme(
    pageFormat: PdfPageFormat.a4,
    margin: resume ? _cvMargin : DocumentStyle.margin,
    theme: this != modern
        ? fonts.copyWith(
            defaultTextStyle: fonts.defaultTextStyle.copyWith(
              fontFallback: [fonts.defaultTextStyle.font!],
            ),
          )
        : fonts,
    buildBackground: (context) => pw.FullPage(
      ignoreMargins: true,
      child: pw.CustomPaint(
        size: PdfPoint(PdfPageFormat.a4.width, PdfPageFormat.a4.height),
        painter: (canvas, size) {
          if (pagination?.isPortfolio(context) == true) {
            _projectDesign.paint(canvas, size, style);
          } else if (_formal) {
            polygon(canvas, size, ivory, [(0, 0), (1, 0), (1, 1), (0, 1)]);
            if (!resume) {
              polygon(canvas, size, champagne(style), [
                (0, 0),
                (1, 0),
                (.88, .043),
                (0, .043),
              ]);
              polygon(canvas, size, deepAccent(style), [
                (0, 0),
                (1, 0),
                (.88, .035),
                (0, .035),
              ]);
            }
          } else if (_hasSidebar) {
            final wide = pagination?.hasSidebar(context) == true;
            final edge = (_cvMargin.left + _sidebarWidth + 12) / size.x;
            if (wide) {
              final top = (pagination?.sidebarTop(context) ?? 0) / size.y;
              final bottom =
                  (pagination?.sidebarBottom(context) ?? size.y) / size.y;
              polygon(canvas, size, deepAccent(style), [
                (0, top),
                (edge, top),
                (edge, bottom),
                (0, bottom),
              ]);
              if (top == 0) {
                polygon(canvas, size, style.accent, [
                  (0, 0),
                  (edge, 0),
                  (0, .062),
                ]);
              }
              if (bottom == 1) {
                polygon(
                  canvas,
                  size,
                  mix(style.primary, PdfColors.white, .65),
                  [(0, 1), (edge, .936), (edge, 1)],
                );
                polygon(canvas, size, style.accent, [
                  (.12, 1),
                  (edge, .976),
                  (edge, 1),
                ]);
              }
            } else {
              polygon(canvas, size, style.accent, [
                (0, 0),
                (.27, 0),
                (0, .035),
              ]);
            }
          } else if (!resume) {
            polygon(canvas, size, style.accent, [
              (.095, .045),
              (.91, .045),
              (.91, .046),
              (.095, .046),
            ]);
            polygon(canvas, size, style.accent, [
              (.095, .043),
              (.235, .043),
              (.235, .048),
              (.095, .048),
            ]);
          }
        },
      ),
    ),
  );
  @override
  pw.PageTheme letterTheme(pw.ThemeData fonts, DocumentStyle style) =>
      _pageTheme(fonts, style);

  @override
  pw.Page cover(DocumentData data, pw.ThemeData fonts, DocumentStyle style) =>
      pw.Page(
        pageTheme: pw.PageTheme(
          pageFormat: PdfPageFormat.a4,
          margin: pw.EdgeInsets.zero,
          theme: fonts,
        ),
        build: (_) => referenceCover(this, data, style, fonts),
      );
  @override
  pw.MultiPage resume(
    DocumentData data,
    pw.ThemeData fonts,
    DocumentStyle style,
  ) {
    final person = data.personalData;
    final contacts = ContactInformationBlock.fields(person, style).toList();
    final hasSidebar =
        _hasSidebar &&
        (person.fullName.isNotEmpty ||
            person.jobTitle.trim().isNotEmpty ||
            data.photoBytes != null ||
            contacts.isNotEmpty ||
            person.summary.trim().isNotEmpty ||
            data.skills.isNotEmpty ||
            data.languages.isNotEmpty);
    const alignment = pw.TextAlign.left;
    final compactIdentity =
        person.fullName.length <= 105 &&
        person.jobTitle.length <= 130 &&
        !person.fullName.contains("\n") &&
        !person.jobTitle.contains("\n");
    final photo = data.photoBytes == null
        ? null
        : pw.Image(
            pw.MemoryImage(data.photoBytes!),
            width: 130,
            height: 148,
            fit: pw.BoxFit.cover,
          );
    List<ResumePart> attribute(
      String label,
      String value,
      pw.TextStyle labelStyle, {
      pw.AnnotationUrl? link,
    }) => hasSidebar
        ? [
            ResumePart.text(
              label,
              style.bodyStyle(
                labelStyle.copyWith(
                  color: PdfColors.white,
                  fontSize: DocumentStyle.sidebarLabelSize,
                  letterSpacing: .35,
                ),
                background: deepAccent(style),
              ),
              keepWithNext: true,
            ),
            ResumePart.text(
              value,
              style.bodyStyle(
                DocumentStyle.sidebarBody.copyWith(color: PdfColors.white),
                background: deepAccent(style),
              ),
              link: link,
              gap: 4,
            ),
          ]
        : [
            ResumePart.text(
              '$label  ·  ${value.replaceAll('\n', ', ')}',
              style.metadata,
              link: link,
            ),
          ];
    final contactGroups = [
      if (_formal &&
          contacts.isNotEmpty &&
          contacts.every((item) => item.$2.length < 65))
        ResumeGroup([
          ResumePart(
            pw.Row(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.SizedBox(
                  width: 80,
                  child: pw.Text(
                    style.label('Kontakt', 'Contact'),
                    style: _sectionStyle(style),
                  ),
                ),
                pw.Expanded(
                  child: pw.Wrap(
                    spacing: 15,
                    runSpacing: 4,
                    children: [
                      for (final (label, value, link) in contacts)
                        DocumentLinks.text(
                          '$label · ${value.replaceAll('\n', ', ')}',
                          style.metadata,
                          link: link,
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ], gap: 12)
      else if (contacts.isNotEmpty)
        ..._section(
          style.label('Kontakt', 'Contact'),
          [
            for (final (label, value, link) in contacts)
              attribute(
                label,
                value,
                const pw.TextStyle(fontWeight: pw.FontWeight.bold),
                link: link,
              ),
          ],
          style,
          sidebar: hasSidebar,
          entryGap: hasSidebar ? DocumentStyle.sidebarFieldGap : 4,
        ),
    ];
    final capabilities = [
      ..._section(
        style.label('Technische Kenntnisse', 'Technical Skills'),
        DocumentPagination.skillGroups(
          data.skillGroups,
          style.bodyStyle(
            DocumentStyle.body.copyWith(
              color: hasSidebar ? PdfColors.white : DocumentStyle.ink,
            ),
            background: hasSidebar ? deepAccent(style) : null,
          ),
          block: _categoryBlock(style, sidebar: hasSidebar),
          sidebar: hasSidebar,
          bullets: hasSidebar,
        ),
        style,
        sidebar: hasSidebar,
      ),
      ..._section(
        style.label('Sprachkenntnisse', 'Languages'),
        [
          for (final item in data.languages)
            attribute(
              item.name,
              LanguagesBlock.levelLabel(item.level, style),
              pw.TextStyle(
                fontWeight: pw.FontWeight.bold,
                font: _formal ? _serifBold : null,
              ),
            ),
        ],
        style,
        sidebar: hasSidebar,
      ),
    ];
    final main = [
      ResumeGroup([
        if (_formal)
          ResumePart(
            pw.CustomPaint(
              painter: (canvas, size) {
                polygon(canvas, size, champagne(style), [
                  (0, 0),
                  (1, 0),
                  (.87, 1),
                  (0, 1),
                ]);
                polygon(canvas, size, deepAccent(style), [
                  (0, 0),
                  (.985, 0),
                  (.85, 1),
                  (0, 1),
                ]);
              },
              child: pw.Padding(
                padding: const pw.EdgeInsets.fromLTRB(17, 7, 85, 12),
                child: pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.Text(
                      style.label('Lebenslauf', 'Curriculum Vitae'),
                      style: _display(
                        style,
                        40,
                        fallback: ivory,
                        background: deepAccent(style),
                      ),
                    ),
                    pw.Container(
                      width: 248,
                      height: 1.4,
                      color: champagne(style),
                    ),
                    if (compactIdentity && person.fullName.isNotEmpty)
                      pw.Text(
                        person.fullName,
                        style: _display(
                          style,
                          25,
                          fallback: ivory,
                          background: deepAccent(style),
                        ),
                      ),
                    if (compactIdentity && person.jobTitle.trim().isNotEmpty)
                      pw.Text(
                        person.jobTitle,
                        style: style.bodyStyle(
                          DocumentStyle.body.copyWith(color: ivory),
                          background: deepAccent(style),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          )
        else ...[
          ResumePart.text(
            style.label('Lebenslauf', 'Curriculum Vitae'),
            _display(style, 36),
            align: alignment,
            keepWithNext: true,
          ),
          ResumePart(
            pw.Row(
              children: [
                pw.Container(height: 3, width: 58, color: style.accent),
                if (!hasSidebar)
                  pw.Expanded(
                    child: pw.Container(height: .55, color: style.accent),
                  ),
              ],
            ),
            gap: 5,
            keepWithNext: true,
          ),
          if (!hasSidebar && person.fullName.isNotEmpty)
            ResumePart.text(
              person.fullName,
              _display(style, 27),
              gap: 5,
              keepWithNext: true,
            ),
          if (!hasSidebar && person.jobTitle.trim().isNotEmpty)
            ResumePart.text(
              person.jobTitle,
              style.prose.copyWith(fontSize: 13),
              gap: 3,
            ),
        ],
      ]),
      if (_formal && !compactIdentity)
        ResumeGroup([
          if (person.fullName.isNotEmpty)
            ResumePart.text(
              person.fullName,
              _display(style, 26),
              keepWithNext: true,
            ),
          if (person.jobTitle.trim().isNotEmpty)
            ResumePart.text(person.jobTitle, style.prose, gap: 4),
        ], gap: 8),
      if (!hasSidebar) ...contactGroups,
      if (person.summary.trim().isNotEmpty)
        ..._section(style.label('Kurzprofil', 'Profile'), [
          ResumePart.paragraphs(person.summary, style.prose),
        ], style),
      ..._section(
        style.label('Berufserfahrung', 'Work Experience'),
        data.experiences.map(
          (entry) =>
              _experience(WorkExperienceBlock.details(entry, style), style),
        ),
        style,
      ),
    ];
    final education = [
      ..._section(
        style.label('Ausbildung & Weiterbildung', 'Education & Training'),
        data.educationEntries.map(
          (entry) => _experience(EducationBlock.details(entry, style), style),
        ),
        style,
      ),
      if (!hasSidebar && data.educationEntries.isNotEmpty) ...capabilities,
    ];
    final pagination = DocumentPagination();
    Iterable<ResumeGroup> layout(
      String title,
      Iterable<List<ResumePart>> entries,
    ) => _section(title, entries, style);
    final additional = DocumentPagination.additional(
      data,
      style,
      _entryTitle(style),
      style.prose,
      layout,
    );
    final projects = DocumentPagination.projects(
      data,
      style,
      _entryTitle(style),
      style.prose,
      layout,
      appearance: _projectDesign.appearance(style),
    );
    final sidebar = [
      if (hasSidebar && photo != null)
        ResumeGroup([
          ResumePart(
            pw.Align(alignment: pw.Alignment.centerLeft, child: photo),
          ),
        ]),
      if (hasSidebar &&
          (person.fullName.isNotEmpty || person.jobTitle.trim().isNotEmpty))
        ResumeGroup([
          if (person.fullName.isNotEmpty)
            ResumePart.text(
              person.fullName,
              style.title(
                22,
                fallback: PdfColors.white,
                background: deepAccent(style),
              ),
              keepWithNext: true,
            ),
          if (person.jobTitle.trim().isNotEmpty)
            ResumePart.text(
              person.jobTitle,
              style.bodyStyle(
                DocumentStyle.body.copyWith(color: PdfColors.white),
                background: deepAccent(style),
              ),
              gap: 5,
            ),
        ], gap: 13),
      ...contactGroups,
    ];
    return pw.MultiPage(
      pageTheme: _pageTheme(fonts, style, resume: true, pagination: pagination),
      footer: (context) => DocumentFooter.build(
        context,
        style: style,
        labelColor:
            pagination.hasSidebar(context) &&
                pagination.sidebarBottom(context) == null
            ? PdfColors.white
            : DocumentStyle.muted,
        labelBackground:
            pagination.hasSidebar(context) &&
                pagination.sidebarBottom(context) == null
            ? deepAccent(style)
            : null,
      ),
      build: (context) => pagination.build(
        context,
        style: style,
        margin: _cvMargin,
        resume: !hasSidebar && data.educationEntries.isEmpty
            ? [...main, ...capabilities]
            : main,
        education: education,
        additional: additional,
        projects: projects,
        personalSidebar: hasSidebar ? sidebar : [],
        educationSidebar: hasSidebar ? capabilities : [],
        skipEmptyResume:
            _hasSidebar &&
            sidebar.isEmpty &&
            person.summary.trim().isEmpty &&
            data.experiences.isEmpty,
        sidebarContinuationStyle: hasSidebar
            ? style.title(
                DocumentStyle.sidebarHeadingSize,
                fallback: PdfColors.white,
                background: deepAccent(style),
              )
            : null,
        sidebarWidth: _sidebarWidth,
        gutter: _gutter,
      ),
    );
  }

  // SECTION: Section hierarchy and chronological entries
  Iterable<ResumeGroup> _section(
    String title,
    Iterable<List<ResumePart>> entries,
    DocumentStyle style, {
    bool sidebar = false,
    double? entryGap,
  }) sync* {
    var first = true;
    for (final entry in entries) {
      yield ResumeGroup(
        [
          if (first) ...[
            if (!_hasSidebar || sidebar)
              ResumePart(
                pw.Container(
                  height: _formal ? 0.8 : 0.45,
                  color: sidebar
                      ? PdfColors.white
                      : _formal
                      ? champagne(style)
                      : DocumentStyle.rule,
                ),
                keepWithNext: true,
              ),
            if (_hasSidebar && !sidebar)
              ResumePart(
                pw.Row(
                  children: [
                    pw.CustomPaint(
                      size: const PdfPoint(16, 11),
                      painter: (canvas, size) => polygon(
                        canvas,
                        size,
                        style.accent,
                        [(0, 1), (.48, 0), (1, 0), (.52, 1)],
                      ),
                    ),
                    pw.SizedBox(width: 8),
                    pw.Flexible(
                      child: pw.Text(title, style: _sectionStyle(style)),
                    ),
                    pw.SizedBox(width: 8),
                    pw.Expanded(
                      child: pw.Container(height: .55, color: style.accent),
                    ),
                  ],
                ),
                keepWithNext: true,
              )
            else
              ResumePart.text(
                title,
                sidebar
                    ? style.title(
                        DocumentStyle.sidebarHeadingSize,
                        fallback: PdfColors.white,
                        background: deepAccent(style),
                      )
                    : _sectionStyle(style),
                gap: 6,
                keepWithNext: true,
              ),
            ResumePart(pw.SizedBox(height: 7), keepWithNext: true),
          ],
          ...entry,
        ],
        sectionTitle: title,
        gap: first
            ? (sidebar
                  ? DocumentStyle.sidebarSectionGap
                  : DocumentStyle.sectionGap)
            : (entryGap ??
                  (sidebar ||
                          title ==
                              style.label(
                                'Technische Kenntnisse',
                                'Technical Skills',
                              )
                      ? DocumentStyle.skillGap
                      : DocumentStyle.entryGap)),
      );
      first = false;
    }
  }

  List<ResumePart> _experience(ExperienceDetails entry, DocumentStyle style) {
    final rule = _hasSidebar ? style.primary : null;
    final hasDateColumn = this == minimal;
    final date = pw.Text(entry.period, style: style.metadata);
    final titleStyle = _entryTitle(style);
    final ordinaryTitle = entry.title.length <= 160;
    return [
      if (ordinaryTitle)
        ResumePart(
          pw.LayoutBuilder(
            builder: (_, constraints) {
              final indent = DocumentStyle.dateColumn(constraints!.maxWidth);
              return pw.Row(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  if (hasDateColumn) pw.SizedBox(width: indent, child: date),
                  pw.Expanded(child: pw.Text(entry.title, style: titleStyle)),
                  if (this != minimal) ...[pw.SizedBox(width: 8), date],
                ],
              );
            },
          ),
          keepWithNext: true,
          rule: rule,
          marker: _hasSidebar,
        )
      else ...[
        ResumePart(date, keepWithNext: true, rule: rule, marker: _hasSidebar),
        ResumePart.text(
          entry.title,
          titleStyle,
          gap: DocumentStyle.entryDetailGap,
          keepWithNext: true,
          rule: rule,
          dateIndent: hasDateColumn,
        ),
      ],
      if (entry.company.trim().isNotEmpty)
        ResumePart.text(
          entry.company,
          style.metadata,
          gap: DocumentStyle.entryDetailGap,
          keepWithNext: entry.description.trim().isNotEmpty,
          rule: rule,
          dateIndent: hasDateColumn,
        ),
      if (entry.description.trim().isNotEmpty)
        ...ResumePart.paragraphs(
          entry.description,
          style.prose,
          gap: DocumentStyle.entryDetailGap,
          rule: rule,
          dateIndent: hasDateColumn,
        ),
    ];
  }
}
