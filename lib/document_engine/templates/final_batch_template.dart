import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../components/contact_information_block.dart';
import '../components/cover_contacts.dart';
import '../components/document_footer.dart';
import '../components/document_pagination.dart';
import '../components/education_block.dart';
import '../components/experience_entry.dart';
import '../components/languages_block.dart';
import '../components/resume_flow.dart';
import '../components/work_experience_block.dart';
import '../models/document_data.dart';
import '../theme/document_style.dart';
import 'document_template.dart';
import 'reference_cover.dart' show mix, polygon;

enum FinalBatchTemplate implements DocumentTemplate {
  corporate('corporate', 'Corporate', 0xff17483c),
  academic('academic', 'Academic', 0xff7a293c),
  bold('bold', 'Bold', 0xffd54a24);

  const FinalBatchTemplate(this.id, this.name, this.defaultColor);
  @override
  final String id;
  @override
  final String name;
  @override
  final int defaultColor;

  static const _charcoal = PdfColor.fromInt(DocumentStyle.charcoalDefault);
  static const _margin = pw.EdgeInsets.fromLTRB(33, 25, 33, 25);
  static const _sidebarWidth = 147.0;
  static const _gutter = 28.0;
  static final _serif = pw.Font.times();

  PdfColor _boldSurface(DocumentStyle style) => style.secondary ?? _charcoal;

  bool get _columns => this == corporate;
  bool get _editorial => this == academic;

  PdfColor _strong(DocumentStyle style) {
    var color = style.primary;
    while (color.luminance > .178) {
      color = mix(color, _charcoal, .13);
    }
    return color;
  }

  PdfColor _tint(DocumentStyle style) =>
      mix(style.primary, const PdfColor.fromInt(0xffedfff5), .90);
  pw.TextStyle _display(double size, PdfColor color) => pw.TextStyle(
    font: _editorial ? _serif : null,
    fontWeight: _editorial ? pw.FontWeight.normal : pw.FontWeight.bold,
    fontSize: size,
    color: color,
  );

  pw.ThemeData _fonts(pw.ThemeData fonts) => _editorial
      ? fonts.copyWith(
          defaultTextStyle: fonts.defaultTextStyle.copyWith(
            fontFallback: [fonts.defaultTextStyle.font!],
          ),
        )
      : fonts;

  // SECTION: Normalized page geometry for the generated cover and inner sheets.
  static final _pageSize = PdfPoint(
    PdfPageFormat.a4.width,
    PdfPageFormat.a4.height,
  );

  void _art(
    PdfGraphics canvas,
    PdfPoint size,
    DocumentStyle style, {
    bool cover = false,
    bool letter = false,
    bool sidebar = false,
    bool photo = false,
    bool wideContact = false,
  }) {
    final strong = _strong(style);
    final mint = _tint(style);
    void rect(PdfColor color, double x, double y, double w, double h) =>
        polygon(canvas, size, color, [
          (x, y),
          (x + w, y),
          (x + w, y + h),
          (x, y + h),
        ]);

    if (letter) {
      if (this == bold) {
        polygon(canvas, size, _boldSurface(style), [
          (.79, 0),
          (1, 0),
          (1, .045),
          (.75, .045),
        ]);
        polygon(canvas, size, strong, [
          (.76, 0),
          (.91, 0),
          (.87, .05),
          (.72, .05),
        ]);
      } else {
        rect(strong, 0, 0, 1, _columns ? .043 : .031);
        rect(_columns ? mint : strong, .095, .046, .81, .0014);
      }
      return;
    }
    if (cover) {
      if (_columns) {
        rect(strong, 0, 0, 1, .18);
        if (photo) rect(mint, 0, .18, .445, .475);
        rect(mix(style.primary, PdfColors.white, .62), .10, .875, .80, .007);
        rect(DocumentStyle.rule, 0, .918, 1, .001);
      } else if (_editorial) {
        rect(strong, 0, 0, 1, .071);
        rect(PdfColors.white, .124, .030, .002, .041);
        rect(strong, .124, .071, .002, .887);
      } else {
        rect(_boldSurface(style), 0, 0, 1, 1);
        polygon(canvas, size, strong, [
          (0, 0),
          (.875, 0),
          (.79, .171),
          (.16, .171),
          (0, .49),
        ]);
        polygon(canvas, size, strong, [
          (0, .777),
          (wideContact ? 1 : .89, .777),
          (wideContact ? .91 : .76, 1),
          (0, 1),
        ]);
      }
      return;
    }
    if (sidebar) {
      rect(mint, 0, .11, (_margin.left + _sidebarWidth + 12) / size.x, .89);
    }
    if (_columns) {
      rect(strong, 0, 0, 1, .11);
    } else if (_editorial) {
      rect(strong, 0, 0, 1, .087);
      rect(PdfColors.white, .051, 0, .002, .087);
    } else {
      polygon(canvas, size, _boldSurface(style), [
        (.83, 0),
        (1, 0),
        (1, .119),
        (.76, .119),
      ]);
      polygon(canvas, size, strong, [
        (.775, 0),
        (.914, 0),
        (.85, .13),
        (.71, .13),
      ]);
    }
  }

  @override
  pw.PageTheme letterTheme(pw.ThemeData fonts, DocumentStyle style) =>
      pw.PageTheme(
        pageFormat: PdfPageFormat.a4,
        margin: DocumentStyle.margin,
        theme: _fonts(fonts),
        buildBackground: (_) => pw.FullPage(
          ignoreMargins: true,
          child: pw.CustomPaint(
            size: _pageSize,
            painter: (canvas, size) => _art(canvas, size, style, letter: true),
          ),
        ),
      );

  @override
  pw.Page cover(DocumentData data, pw.ThemeData fonts, DocumentStyle style) {
    final person = data.personalData;
    final photo = data.photoBytes == null
        ? null
        : pw.MemoryImage(data.photoBytes!);
    final strong = _strong(style);
    final textColor = this == bold ? PdfColors.white : strong;
    final contacts = [
      person.city,
      person.postalCode,
      person.country,
      person.email,
      person.phone,
      person.website,
    ].any((value) => value.trim().isNotEmpty);
    final birth = !_columns ? person.birthDate : null;
    final title = style.label('Bewerbung', 'Application');
    pw.Widget area(double x, double y, double w, double h, pw.Widget child) =>
        pw.Positioned(
          left: x * _pageSize.x,
          top: y * _pageSize.y,
          child: pw.SizedBox(
            width: w * _pageSize.x,
            height: h * _pageSize.y,
            child: child,
          ),
        );
    pw.Widget fit(double width, List<pw.Widget> items) => pw.FittedBox(
      fit: pw.BoxFit.scaleDown,
      alignment: pw.Alignment.topLeft,
      child: pw.SizedBox(
        width: width * _pageSize.x,
        child: pw.Column(
          mainAxisSize: pw.MainAxisSize.min,
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: items,
        ),
      ),
    );

    final nameX = _editorial ? .175 : .09;
    final nameWidth = _editorial ? .77 : .83;
    final nameY = photo == null
        ? .35
        : _columns
        ? .686
        : _editorial
        ? .607
        : .563;
    final identityHeight = photo == null
        ? .35
        : _columns
        ? .175
        : _editorial
        ? .137
        : .193;
    final wideEmail = person.email.length > 63;
    final contactWidth = _columns
        ? .89
        : _editorial
        ? .76
        : wideEmail
        ? .83
        : .67;
    final contactStyle = style.coverStyle(
      DocumentStyle.body.copyWith(
        fontSize: 13,
        color: this == bold ? PdfColors.white : DocumentStyle.ink,
        fontWeight: this == bold ? pw.FontWeight.bold : pw.FontWeight.normal,
      ),
      background: this == bold ? strong : PdfColors.white,
    );
    return pw.Page(
      pageFormat: PdfPageFormat.a4,
      margin: pw.EdgeInsets.zero,
      theme: _fonts(fonts),
      build: (_) => pw.Stack(
        children: [
          pw.Positioned.fill(
            child: pw.CustomPaint(
              size: _pageSize,
              painter: (canvas, size) => _art(
                canvas,
                size,
                style,
                cover: true,
                photo: photo != null,
                wideContact: wideEmail,
              ),
            ),
          ),
          area(
            nameX,
            _editorial
                ? .107
                : _columns
                ? .067
                : .046,
            nameWidth,
            _editorial ? .126 : .121,
            fit(nameWidth, [
              pw.Text(
                title,
                style: _display(
                  _editorial
                      ? 83
                      : _columns
                      ? 68
                      : 79,
                  style.coverColor(
                    _editorial ? strong : PdfColors.white,
                    background: _editorial ? PdfColors.white : strong,
                  ),
                ),
              ),
            ]),
          ),
          if (photo != null) ...[
            if (_editorial)
              area(
                .204,
                .257,
                .479,
                .313,
                pw.Container(
                  decoration: pw.BoxDecoration(
                    border: pw.Border.all(color: strong, width: 1.15),
                  ),
                ),
              ),
            area(
              _columns
                  ? .132
                  : _editorial
                  ? .175
                  : .10,
              _columns
                  ? .224
                  : _editorial
                  ? .237
                  : .169,
              _columns
                  ? .739
                  : _editorial
                  ? .479
                  : .82,
              _columns
                  ? .410
                  : _editorial
                  ? .313
                  : .379,
              pw.Image(
                photo,
                fit: pw.BoxFit.cover,
                alignment: pw.Alignment.topCenter,
              ),
            ),
            if (this == bold)
              pw.Positioned.fill(
                child: pw.CustomPaint(
                  size: _pageSize,
                  painter: (canvas, size) {
                    polygon(canvas, size, strong, [
                      (.61, .512),
                      (1, .512),
                      (1, .565),
                      (.585, .565),
                    ]);
                  },
                ),
              ),
          ],
          if (person.fullName.isNotEmpty || person.jobTitle.trim().isNotEmpty)
            area(
              nameX,
              nameY,
              nameWidth,
              identityHeight,
              fit(nameWidth, [
                if (person.fullName.isNotEmpty)
                  pw.Text(
                    person.fullName,
                    style: _display(
                      _editorial
                          ? 55
                          : _columns
                          ? 59
                          : 66,
                      style.coverColor(
                        textColor,
                        background: this == bold
                            ? _boldSurface(style)
                            : PdfColors.white,
                      ),
                    ),
                  ),
                if (person.jobTitle.trim().isNotEmpty) ...[
                  pw.SizedBox(height: 7),
                  pw.Text(
                    person.jobTitle,
                    style: style.coverStyle(
                      DocumentStyle.body.copyWith(
                        color: this == bold ? PdfColors.white : _charcoal,
                        fontSize: _editorial ? 19 : 23,
                        fontWeight: this == bold
                            ? pw.FontWeight.bold
                            : pw.FontWeight.normal,
                      ),
                      background: this == bold
                          ? _boldSurface(style)
                          : PdfColors.white,
                    ),
                  ),
                ],
                if (this == bold) ...[
                  pw.SizedBox(height: 9),
                  pw.Container(width: 108, height: 5, color: strong),
                ],
              ]),
            ),
          if (contacts || birth != null)
            area(
              _columns ? .055 : nameX,
              _columns
                  ? .934
                  : _editorial
                  ? .765
                  : .797,
              contactWidth,
              _columns
                  ? .059
                  : _editorial
                  ? .197
                  : .174,
              fit(contactWidth, [
                if (_editorial) ...[
                  pw.Container(width: 275, height: 1, color: strong),
                  pw.SizedBox(height: 11),
                ],
                if (contacts)
                  pw.Container(
                    color: this == bold && wideEmail ? strong : null,
                    child: coverContacts(
                      person,
                      style: contactStyle,
                      inline: _columns,
                      centered: _columns,
                    ),
                  ),
                if (birth != null) ...[
                  if (contacts) pw.SizedBox(height: 4),
                  pw.Text(
                    DateFormat('dd.MM.yyyy').format(birth),
                    style: contactStyle,
                  ),
                ],
              ]),
            ),
        ],
      ),
    );
  }

  // SECTION: CV section hierarchy and independent Corporate sidebars.
  @override
  pw.MultiPage resume(
    DocumentData data,
    pw.ThemeData fonts,
    DocumentStyle style,
  ) {
    final person = data.personalData;
    final photo = data.photoBytes == null
        ? null
        : pw.MemoryImage(data.photoBytes!);
    final strong = _strong(style);
    final contacts = ContactInformationBlock.fields(person, style).toList();
    final body = style.prose.copyWith(lineSpacing: 2);
    final entryTitle = pw.TextStyle(
      fontWeight: pw.FontWeight.bold,
      color: style.headingColor(_columns ? strong : _charcoal),
      fontSize: this == bold ? 15 : 13,
    );

    Iterable<ResumeGroup> section(
      String label,
      Iterable<List<ResumePart>> entries, {
      bool side = false,
      bool quiet = false,
    }) sync* {
      var first = true;
      for (final entry in entries) {
        final title = pw.Text(
          label,
          style: _display(
            side
                ? DocumentStyle.sidebarHeadingSize
                : this == bold
                ? 21
                : 18,
            style.headingColor(
              _editorial
                  ? strong
                  : quiet
                  ? _charcoal
                  : PdfColors.white,
              background: _editorial || quiet ? PdfColors.white : strong,
            ),
          ),
        );
        yield ResumeGroup(
          [
            if (first)
              ResumePart(
                _editorial
                    ? pw.Column(
                        crossAxisAlignment: pw.CrossAxisAlignment.stretch,
                        children: [
                          pw.Container(color: strong, height: .85),
                          pw.SizedBox(height: 5),
                          title,
                        ],
                      )
                    : quiet
                    ? pw.Row(
                        children: [
                          title,
                          pw.SizedBox(width: 11),
                          pw.Expanded(
                            child: pw.Container(height: .65, color: _charcoal),
                          ),
                        ],
                      )
                    : pw.Container(
                        color: strong,
                        padding: const pw.EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        child: title,
                      ),
                keepWithNext: true,
              ),
            if (first) ResumePart(pw.SizedBox(height: 9), keepWithNext: true),
            if (!first && !side)
              ResumePart(
                pw.Container(
                  color: _columns
                      ? mix(strong, PdfColors.white, .57)
                      : _editorial
                      ? DocumentStyle.rule
                      : _boldSurface(style),
                  height: .6,
                ),
                keepWithNext: true,
              ),
            ...entry,
          ],
          gap: first
              ? (side ? DocumentStyle.sidebarSectionGap : 16)
              : side
              ? DocumentStyle.sidebarFieldGap
              : 12,
        );
        first = false;
      }
    }

    List<ResumePart> experience(ExperienceDetails entry) {
      final indent = this == bold
          ? 0.0
          : _columns
          ? 75.0
          : 96.0;
      final date = pw.Text(
        entry.period,
        style: style.bodyStyle(
          DocumentStyle.detail.copyWith(
            color: _charcoal,
            fontWeight: this == bold
                ? pw.FontWeight.bold
                : pw.FontWeight.normal,
          ),
        ),
      );
      return [
        if (entry.title.length < 150 && !entry.title.contains('\n'))
          ResumePart(
            pw.Row(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                if (indent > 0)
                  pw.SizedBox(
                    width: indent,
                    child: pw.Padding(
                      padding: const pw.EdgeInsets.only(right: 8),
                      child: date,
                    ),
                  ),
                pw.Expanded(
                  child: pw.Container(
                    padding: pw.EdgeInsets.only(left: indent > 0 ? 9 : 0),
                    decoration: indent > 0
                        ? pw.BoxDecoration(
                            border: pw.Border(
                              left: pw.BorderSide(color: strong, width: .9),
                            ),
                          )
                        : null,
                    child: pw.Text(entry.title, style: entryTitle),
                  ),
                ),
                if (this == bold) ...[pw.SizedBox(width: 11), date],
              ],
            ),
            gap: 5,
            keepWithNext: true,
          )
        else ...[
          ResumePart(date, gap: 5, keepWithNext: true),
          ResumePart.text(
            entry.title,
            entryTitle,
            gap: 4,
            keepWithNext: true,
            indent: indent,
          ),
        ],
        if (entry.company.trim().isNotEmpty)
          ResumePart.text(
            entry.company,
            body,
            gap: 3,
            indent: indent > 0 ? indent + 9 : 0,
            keepWithNext: entry.description.trim().isNotEmpty,
          ),
        if (entry.description.trim().isNotEmpty)
          ResumePart.text(
            entry.description,
            body,
            gap: 5,
            indent: indent > 0 ? indent + 9 : 0,
          ),
      ];
    }

    final identity = [
      if (person.fullName.isNotEmpty)
        ResumePart.text(
          person.fullName,
          _display(
            _columns
                ? 24
                : this == bold
                ? 37
                : 34,
            style.headingColor(
              strong,
              background: _columns ? _tint(style) : null,
            ),
          ),
          keepWithNext: true,
        ),
      if (person.jobTitle.trim().isNotEmpty)
        ResumePart.text(
          person.jobTitle,
          (_columns ? style.bodyStyle(DocumentStyle.sidebarBody) : body)
              .copyWith(fontSize: _columns ? 11 : 14),
          gap: 5,
        ),
    ];
    final capabilities = [
      ...section(
        style.label('Technische Kenntnisse', 'Technical Skills'),
        data.skills.map(
          (skill) => [
            ResumePart.text(
              skill.name,
              _columns ? style.bodyStyle(DocumentStyle.sidebarBody) : body,
            ),
          ],
        ),
        side: _columns,
      ),
      ...section(
        style.label('Sprachkenntnisse', 'Languages'),
        data.languages.map(
          (item) => [
            ResumePart.text(
              '${item.name} · ${LanguagesBlock.levelLabel(item.level, style)}',
              _columns ? style.bodyStyle(DocumentStyle.sidebarBody) : body,
            ),
          ],
        ),
        side: _columns,
      ),
    ];
    final compactContacts =
        !_columns &&
        contacts.every(
          (item) => item.$2.length < 72 && item.$2.split('\n').length < 4,
        );
    final contactGroups = section(
      style.label('Kontakt', 'Contact'),
      compactContacts && contacts.isNotEmpty
          ? [
              [
                ResumePart(
                  pw.Wrap(
                    spacing: 17,
                    runSpacing: 4,
                    children: [
                      for (final (label, value) in contacts)
                        pw.Text(
                          '$label · ${value.replaceAll('\n', ', ')}',
                          style: body,
                        ),
                    ],
                  ),
                ),
              ],
            ]
          : contacts.map(
              (contact) => [
                ResumePart.text(
                  contact.$1,
                  pw.TextStyle(
                    color: style.bodyColor(
                      strong,
                      background: _columns ? _tint(style) : null,
                    ),
                    fontWeight: pw.FontWeight.bold,
                    fontSize: DocumentStyle.sidebarLabelSize,
                  ),
                  keepWithNext: true,
                ),
                ResumePart.text(
                  contact.$2,
                  _columns ? style.bodyStyle(DocumentStyle.sidebarBody) : body,
                  gap: 4,
                ),
              ],
            ),
      side: _columns,
      quiet: this == bold,
    ).toList();
    final profile = [
      if (person.summary.trim().isNotEmpty)
        ...section(
          style.label('Kurzprofil', 'Profile'),
          [
            [
              ResumePart.text(
                person.summary,
                _columns ? style.bodyStyle(DocumentStyle.sidebarBody) : body,
              ),
            ],
          ],
          side: _columns,
          quiet: this == bold,
        ),
    ];
    final personal = [
      if (_columns && photo != null)
        ResumeGroup([
          ResumePart(
            pw.Image(
              photo,
              width: _sidebarWidth,
              height: 153,
              fit: pw.BoxFit.cover,
            ),
          ),
        ]),
      if (identity.isNotEmpty) ResumeGroup(identity, gap: 12),
      ...contactGroups,
      ...profile,
    ];
    final main = [
      if (!_columns) ...personal,
      ...section(
        style.label('Berufserfahrung', 'Work Experience'),
        data.experiences.map(
          (item) => experience(WorkExperienceBlock.details(item, style)),
        ),
      ),
      if (!_columns) ...capabilities,
    ];
    final education = section(
      style.label('Ausbildung & Weiterbildung', 'Education & Training'),
      data.educationEntries.map(
        (item) => experience(EducationBlock.details(item, style)),
      ),
    ).toList();
    final pagination = DocumentPagination();
    final headerHeight = _columns
        ? 84.0
        : _editorial
        ? 64.0
        : 69.0;
    Iterable<ResumeGroup> layout(
      String title,
      Iterable<List<ResumePart>> entries,
    ) => section(title, entries);
    return pw.MultiPage(
      pageTheme: pw.PageTheme(
        pageFormat: PdfPageFormat.a4,
        margin: _margin,
        theme: _fonts(fonts),
        buildBackground: (context) => pw.FullPage(
          ignoreMargins: true,
          child: pw.CustomPaint(
            size: _pageSize,
            painter: (canvas, size) => _art(
              canvas,
              size,
              style,
              sidebar: _columns && pagination.hasSidebar(context),
            ),
          ),
        ),
      ),
      header: (context) => pw.SizedBox(
        height: headerHeight,
        child: pw.Align(
          alignment: pw.Alignment.topLeft,
          child: pw.Padding(
            padding: pw.EdgeInsets.only(left: _editorial ? 14 : 0),
            child: pw.Text(
              pagination.isSupplementary(context)
                  ? style.label('Bewerbung', 'Application')
                  : style.label('Lebenslauf', 'Curriculum Vitae'),
              style: _display(
                _columns
                    ? 43
                    : _editorial
                    ? 38
                    : 43,
                style.headingColor(
                  this == bold ? _charcoal : PdfColors.white,
                  background: this == bold ? PdfColors.white : strong,
                ),
              ),
            ),
          ),
        ),
      ),
      footer: (context) => DocumentFooter.build(
        context,
        style: style,
        labelBackground: _columns && pagination.hasSidebar(context)
            ? _tint(style)
            : null,
      ),
      build: (context) => pagination.build(
        context,
        style: style,
        margin: _margin,
        resume: main,
        education: education,
        additional: DocumentPagination.additional(
          data,
          style,
          entryTitle,
          body,
          layout,
        ),
        projects: DocumentPagination.projects(
          data,
          style,
          entryTitle,
          body,
          DocumentPagination.separated(layout),
        ),
        personalSidebar: _columns ? personal : [],
        educationSidebar: _columns ? capabilities : [],
        skipEmptyResume:
            _columns && personal.isEmpty && data.experiences.isEmpty,
        sidebarWidth: _sidebarWidth,
        gutter: _gutter,
        headerHeight: headerHeight,
      ),
    );
  }
}
