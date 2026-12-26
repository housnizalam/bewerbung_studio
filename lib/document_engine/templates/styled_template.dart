import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../components/contact_information_block.dart';
import '../components/document_footer.dart';
import '../components/education_block.dart';
import '../components/experience_entry.dart';
import '../components/languages_block.dart';
import '../components/document_pagination.dart';
import '../components/resume_flow.dart';
import '../components/work_experience_block.dart';
import '../models/document_data.dart';
import '../theme/document_style.dart';
import 'document_template.dart';
import 'reference_cover.dart';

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
    executive => _display(style, 16),
  };

  pw.TextStyle _entryTitle(DocumentStyle style) => switch (this) {
    modern => style.title(13, fallback: DocumentStyle.ink),
    minimal => style.title(11, fallback: DocumentStyle.ink),
    executive => _display(style, 14).copyWith(font: _serifBold),
  };

  static const _cvMargin = pw.EdgeInsets.fromLTRB(40, 35, 40, 23);

  pw.PageTheme _pageTheme(
    pw.ThemeData fonts,
    DocumentStyle style, {
    bool resume = false,
    bool Function(pw.Context)? sidebar,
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
          if (_formal) {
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
            final wide = sidebar?.call(context) == true;
            final edge = (_cvMargin.left + _sidebarWidth + 12) / size.x;
            if (wide) {
              polygon(canvas, size, deepAccent(style), [
                (0, 0),
                (edge, 0),
                (edge, 1),
                (0, 1),
              ]);
              polygon(canvas, size, style.accent, [
                (0, 0),
                (edge, 0),
                (0, .062),
              ]);
              polygon(canvas, size, mix(style.primary, PdfColors.white, .65), [
                (0, 1),
                (edge, .936),
                (edge, 1),
              ]);
              polygon(canvas, size, style.accent, [
                (.12, 1),
                (edge, .976),
                (edge, 1),
              ]);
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
        pageFormat: PdfPageFormat.a4,
        margin: pw.EdgeInsets.zero,
        theme: fonts,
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
      pw.TextStyle labelStyle,
    ) => hasSidebar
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
              gap: 4,
            ),
          ]
        : [
            ResumePart.text(
              '$label  ·  ${value.replaceAll('\n', ', ')}',
              style.metadata,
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
                      for (final (label, value) in contacts)
                        pw.Text(
                          '$label · ${value.replaceAll('\n', ', ')}',
                          style: style.metadata,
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
            for (final (label, value) in contacts)
              attribute(
                label,
                value,
                const pw.TextStyle(fontWeight: pw.FontWeight.bold),
              ),
          ],
          style,
          sidebar: hasSidebar,
          entryGap: hasSidebar ? DocumentStyle.sidebarFieldGap : 4,
        ),
    ];
    final groupedCapabilities =
        _formal &&
        data.skills.isNotEmpty &&
        data.languages.isNotEmpty &&
        data.skills.length <= 8 &&
        data.languages.length <= 6 &&
        data.skills.every((item) => item.name.length <= 70) &&
        data.languages.every((item) => item.name.length <= 40);
    pw.Widget capabilityColumn(String heading, Iterable<String> items) =>
        pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            pw.Text(heading, style: _sectionStyle(style)),
            pw.SizedBox(height: 4),
            for (final item in items) pw.Text('•  $item', style: style.prose),
          ],
        );
    final capabilities = [
      ..._section(
        style.label('Technische Kenntnisse', 'Technical Skills'),
        [
          for (final skill in data.skills)
            [
              ResumePart.text(
                hasSidebar ? '•  ${skill.name}' : skill.name,
                style.bodyStyle(
                  DocumentStyle.body.copyWith(
                    color: hasSidebar ? PdfColors.white : DocumentStyle.ink,
                  ),
                  background: hasSidebar ? deepAccent(style) : null,
                ),
              ),
            ],
        ],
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
      if (!hasSidebar && person.summary.trim().isNotEmpty)
        ..._section(style.label('Kurzprofil', 'Profile'), [
          [ResumePart.text(person.summary, style.prose)],
        ], style),
      ..._section(
        style.label('Berufserfahrung', 'Work Experience'),
        data.experiences.map(
          (entry) =>
              _experience(WorkExperienceBlock.details(entry, style), style),
        ),
        style,
      ),
      if (groupedCapabilities)
        ResumeGroup([
          ResumePart(
            pw.Container(height: .65, color: champagne(style)),
            keepWithNext: true,
          ),
          ResumePart(
            pw.Row(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Expanded(
                  flex: 3,
                  child: capabilityColumn(
                    style.label('Technische Kenntnisse', 'Technical Skills'),
                    data.skills.map((item) => item.name),
                  ),
                ),
                pw.SizedBox(width: 20),
                pw.Expanded(
                  flex: 2,
                  child: pw.Container(
                    padding: const pw.EdgeInsets.only(left: 14),
                    decoration: pw.BoxDecoration(
                      border: pw.Border(
                        left: pw.BorderSide(
                          color: champagne(style),
                          width: .65,
                        ),
                      ),
                    ),
                    child: capabilityColumn(
                      style.label('Sprachkenntnisse', 'Languages'),
                      data.languages.map(
                        (item) =>
                            '${item.name} · ${LanguagesBlock.levelLabel(item.level, style)}',
                      ),
                    ),
                  ),
                ),
              ],
            ),
            gap: 6,
          ),
        ], gap: 15)
      else if (!hasSidebar)
        ...capabilities,
    ];
    final education = [
      ..._section(
        style.label('Ausbildung & Weiterbildung', 'Education & Training'),
        data.educationEntries.map(
          (entry) => _experience(EducationBlock.details(entry, style), style),
        ),
        style,
      ),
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
      DocumentPagination.separated(layout),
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
      if (hasSidebar && person.summary.trim().isNotEmpty)
        ..._section(
          style.label('Kurzprofil', 'Profile'),
          [
            [
              ResumePart.text(
                person.summary,
                style.bodyStyle(
                  DocumentStyle.sidebarBody.copyWith(color: PdfColors.white),
                  background: deepAccent(style),
                ),
              ),
            ],
          ],
          style,
          sidebar: true,
        ),
    ];
    return pw.MultiPage(
      pageTheme: _pageTheme(
        fonts,
        style,
        resume: true,
        sidebar: pagination.hasSidebar,
      ),
      footer: (context) => DocumentFooter.build(
        context,
        style: style,
        labelColor: pagination.hasSidebar(context)
            ? PdfColors.white
            : DocumentStyle.muted,
        labelBackground: pagination.hasSidebar(context)
            ? deepAccent(style)
            : null,
      ),
      build: (context) => pagination.build(
        context,
        style: style,
        margin: _cvMargin,
        resume: main,
        education: education,
        additional: additional,
        projects: projects,
        personalSidebar: hasSidebar ? sidebar : [],
        educationSidebar: hasSidebar ? capabilities : [],
        skipEmptyResume:
            _hasSidebar && sidebar.isEmpty && data.experiences.isEmpty,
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
                    pw.Text(title, style: _sectionStyle(style)),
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
        gap: first
            ? (sidebar ? DocumentStyle.sidebarSectionGap : 15)
            : (entryGap ?? (sidebar ? 7 : 9)),
      );
      first = false;
    }
  }

  List<ResumePart> _experience(ExperienceDetails entry, DocumentStyle style) {
    final rule = _hasSidebar ? style.primary : null;
    final indent = this == minimal ? 112.0 : 0.0;
    final date = pw.Text(entry.period, style: style.metadata);
    final titleStyle = _entryTitle(style);
    final ordinaryTitle = entry.title.length <= 160;
    return [
      if (ordinaryTitle)
        ResumePart(
          pw.Row(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              if (this == minimal) pw.SizedBox(width: indent, child: date),
              pw.Expanded(child: pw.Text(entry.title, style: titleStyle)),
              if (this != minimal) ...[pw.SizedBox(width: 8), date],
            ],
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
          gap: 3,
          keepWithNext: true,
          rule: rule,
          indent: indent,
        ),
      ],
      if (entry.company.trim().isNotEmpty)
        ResumePart.text(
          entry.company,
          style.metadata,
          gap: 2,
          keepWithNext: entry.description.trim().isNotEmpty,
          rule: rule,
          indent: indent,
        ),
      if (entry.description.trim().isNotEmpty)
        ResumePart.text(
          entry.description,
          style.prose,
          gap: 3,
          rule: rule,
          indent: indent,
        ),
    ];
  }
}
