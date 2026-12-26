import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../components/cover_contacts.dart';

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
import 'reference_cover.dart' show mix, polygon;

enum BatchTwoTemplate implements DocumentTemplate {
  creative('creative', 'Creative', 0xff087f83),
  technical('technical', 'Technical', 0xff008e83),
  elegant('elegant', 'Elegant', 0xff79566c);

  const BatchTwoTemplate(this.id, this.name, this.defaultColor);
  @override
  final String id;
  @override
  final String name;
  @override
  final int defaultColor;

  static const _margin = pw.EdgeInsets.fromLTRB(32, 29, 32, 24);
  static const _sideWidth = 154.0;
  static const _gutter = 20.0;
  PdfColor _coral(DocumentStyle style) =>
      style.secondary ?? const PdfColor.fromInt(DocumentStyle.coralDefault);
  static const _ivory = PdfColor.fromInt(0xfffaf5eb);
  static const _graphite = PdfColor.fromInt(DocumentStyle.graphiteDefault);
  static final _serif = pw.Font.timesBold();

  bool get _grid => this == technical;
  bool get _oval => this == elegant;
  PdfColor _dark(DocumentStyle style) => _grid
      ? (style.secondary ?? _graphite)
      : mix(style.accent, _graphite, _oval ? .12 : .20);
  PdfColor _tint(DocumentStyle style) => mix(style.primary, _ivory, .86);
  PdfColor get _paper => _grid ? PdfColors.white : _ivory;

  pw.TextStyle _title(double size, PdfColor color) => pw.TextStyle(
    font: _oval ? _serif : null,
    fontWeight: pw.FontWeight.bold,
    fontSize: size,
    color: color,
  );

  pw.ThemeData _fonts(pw.ThemeData fonts) => _oval
      ? fonts.copyWith(
          defaultTextStyle: fonts.defaultTextStyle.copyWith(
            fontFallback: [fonts.defaultTextStyle.font!],
          ),
        )
      : fonts;

  // SECTION: Reference geometry in normalized page coordinates
  void _art(
    PdfGraphics canvas,
    PdfPoint s,
    DocumentStyle style, {
    required bool cover,
  }) {
    final dark = _dark(style);
    final tint = _tint(style);
    void rect(PdfColor color, double x, double y, double w, double h) {
      canvas
        ..setFillColor(color)
        ..drawRect(x * s.x, (1 - y - h) * s.y, w * s.x, h * s.y)
        ..fillPath();
    }

    void wave(
      PdfColor color,
      double start,
      (double, double, double, double, double, double) curve, {
      bool bottom = false,
    }) {
      final (x1, y1, x2, y2, x3, y3) = curve;
      canvas
        ..setFillColor(color)
        ..moveTo(0, (1 - start) * s.y)
        ..curveTo(
          x1 * s.x,
          (1 - y1) * s.y,
          x2 * s.x,
          (1 - y2) * s.y,
          x3 * s.x,
          (1 - y3) * s.y,
        )
        ..lineTo(s.x, bottom ? 0 : s.y)
        ..lineTo(0, bottom ? 0 : s.y)
        ..closePath()
        ..fillPath();
    }

    rect(cover && _grid ? dark : _paper, 0, 0, 1, 1);
    if (!cover) {
      if (_grid) {
        rect(dark, 0, 0, 1, .092);
        rect(style.primary, .88, .055, .018, .013);
        rect(_ivory, .54, .061, .46, .001);
      } else {
        if (_oval) {
          wave(tint, .111, (.34, .075, .62, .205, 1, .137));
          wave(dark, .102, (.34, .066, .62, .192, 1, .122));
        } else {
          wave(_coral(style), .127, (.39, .142, .69, .16, 1, .047));
          wave(dark, .126, (.40, .13, .69, .164, 1, .022));
        }
      }
    } else if (_grid) {
      for (final x in [.065, .925]) {
        rect(mix(dark, PdfColors.white, .65), x, 0, .0013, 1);
      }
      for (final y in [.16, .263, .46, .604, .89]) {
        rect(mix(dark, PdfColors.white, .65), 0, y, 1, .0011);
      }
      rect(style.primary, .155, .19, .32, .20);
      rect(style.primary, .52, .505, .335, .18);
    } else if (_oval) {
      wave(tint, .235, (.12, .05, .25, .026, .42, 0));
      wave(dark, .14, (.10, .09, .19, .09, .31, 0));
      wave(tint, 1, (.48, .98, .88, .98, 1, .82), bottom: true);
      wave(dark, 1, (.65, 1, .91, .94, 1, .89), bottom: true);
    } else {
      wave(dark, .51, (.50, .32, .82, .33, .92, 0));
      wave(_coral(style), .825, (.19, .68, .68, .62, 1, .38), bottom: true);
      wave(dark, 1, (.69, 1, .80, .93, 1, .835), bottom: true);
      canvas
        ..setFillColor(_ivory)
        ..moveTo(0, .173 * s.y)
        ..curveTo(.28 * s.x, .205 * s.y, .49 * s.x, .123 * s.y, .64 * s.x, 0)
        ..lineTo(0, 0)
        ..closePath()
        ..fillPath();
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
            size: PdfPoint(PdfPageFormat.a4.width, PdfPageFormat.a4.height),
            painter: (canvas, size) {
              // Compress the ornament into the area above the shared letter margins.
              polygon(canvas, size, _paper, [(0, 0), (1, 0), (1, 1), (0, 1)]);
              polygon(canvas, size, _dark(style), [
                (0, 0),
                (1, 0),
                (1, .021),
                (0, .046),
              ]);
              polygon(
                canvas,
                size,
                _grid
                    ? style.primary
                    : _oval
                    ? _tint(style)
                    : _coral(style),
                [(.70, .028), (1, .014), (1, .028)],
              );
            },
          ),
        ),
      );

  @override
  pw.Page cover(DocumentData data, pw.ThemeData fonts, DocumentStyle style) {
    final person = data.personalData;
    final photo = data.photoBytes == null
        ? null
        : pw.MemoryImage(data.photoBytes!);
    final dark = _dark(style);
    final size = PdfPageFormat.a4;
    final light = _oval ? dark : _ivory;
    pw.Widget area(double x, double y, double w, double h, pw.Widget child) =>
        pw.Positioned(
          left: x * size.width,
          top: y * size.height,
          child: pw.SizedBox(
            width: w * size.width,
            height: h * size.height,
            child: child,
          ),
        );
    pw.Widget fit(
      double width,
      List<pw.Widget> children, {
      bool center = false,
      PdfColor? background,
    }) => pw.FittedBox(
      fit: pw.BoxFit.scaleDown,
      alignment: center ? pw.Alignment.topCenter : pw.Alignment.topLeft,
      child: pw.SizedBox(
        width: width * size.width,
        child: pw.Container(
          color: background,
          padding: background == null ? null : const pw.EdgeInsets.all(12),
          child: pw.Column(
            mainAxisSize: pw.MainAxisSize.min,
            crossAxisAlignment: center
                ? pw.CrossAxisAlignment.center
                : pw.CrossAxisAlignment.start,
            children: children,
          ),
        ),
      ),
    );
    pw.Widget title(
      String text,
      double points,
      PdfColor color, {
      PdfColor? background,
    }) => pw.Text(
      _oval ? text : text.toUpperCase(),
      style: _title(
        points,
        style.coverColor(color, background: background ?? _paper),
      ),
      textAlign: _oval ? pw.TextAlign.center : pw.TextAlign.left,
    );
    final city = [
      person.postalCode,
      person.city,
      person.country,
    ].where((value) => value.trim().isNotEmpty).join(' ');
    final contacts = [
      city,
      person.email,
      person.phone,
      person.website,
    ].where((value) => value.trim().isNotEmpty);
    final portrait = photo == null
        ? null
        : pw.Image(photo, fit: pw.BoxFit.cover);
    final creativeWithoutPhoto = this == creative && photo == null;
    final identityBackground = _grid
        ? dark
        : this == creative && !creativeWithoutPhoto
        ? _coral(style)
        : _ivory;
    final identityWidth = this == creative && !creativeWithoutPhoto ? .54 : .79;
    final wideContacts = person.email.length > 65;
    final contactWidth = this == creative && !wideContacts ? .46 : .81;
    return pw.Page(
      pageFormat: size,
      margin: pw.EdgeInsets.zero,
      theme: _fonts(fonts),
      build: (_) => pw.Stack(
        children: [
          pw.Positioned.fill(
            child: pw.CustomPaint(
              size: PdfPoint(size.width, size.height),
              painter: (canvas, size) => _art(canvas, size, style, cover: true),
            ),
          ),
          area(
            .105,
            _oval ? .088 : .055,
            .79,
            .135,
            fit(.79, [
              title(
                style.label('Bewerbung', 'Application'),
                _oval ? 76 : 53,
                light,
                background: _oval ? _paper : dark,
              ),
              pw.SizedBox(height: 7),
              pw.Container(
                width: _oval ? 171 : 135,
                height: _grid ? 4 : 1.5,
                color: _grid ? style.primary : light,
              ),
            ], center: _oval),
          ),
          if (portrait != null)
            area(
              _oval
                  ? .24
                  : _grid
                  ? .185
                  : .12,
              _oval ? .24 : .205,
              _oval
                  ? .52
                  : _grid
                  ? .64
                  : .77,
              _oval
                  ? .45
                  : _grid
                  ? .455
                  : .50,
              _oval
                  ? pw.ClipOval(
                      child: pw.Container(
                        color: dark,
                        padding: const pw.EdgeInsets.all(2.5),
                        child: pw.ClipOval(child: portrait),
                      ),
                    )
                  : _grid
                  ? pw.Container(
                      color: _ivory,
                      padding: const pw.EdgeInsets.all(3),
                      child: portrait,
                    )
                  : pw.ClipRRect(
                      horizontalRadius: 115,
                      verticalRadius: 115,
                      child: portrait,
                    ),
            ),
          if (person.fullName.isNotEmpty || person.jobTitle.trim().isNotEmpty)
            area(
              this == creative && !creativeWithoutPhoto ? .40 : .105,
              creativeWithoutPhoto
                  ? .30
                  : photo == null
                  ? .56
                  : .705,
              identityWidth,
              creativeWithoutPhoto ? .235 : .165,
              fit(
                identityWidth,
                [
                  if (person.fullName.isNotEmpty)
                    title(
                      person.fullName,
                      _oval ? 59 : 45,
                      creativeWithoutPhoto ? dark : light,
                      background: identityBackground,
                    ),
                  if (person.jobTitle.trim().isNotEmpty) ...[
                    pw.SizedBox(height: 6),
                    pw.Container(
                      color: _oval ? _tint(style) : null,
                      padding: pw.EdgeInsets.symmetric(
                        horizontal: _oval ? 8 : 0,
                        vertical: 3,
                      ),
                      child: pw.Text(
                        person.jobTitle,
                        textAlign: _oval
                            ? pw.TextAlign.center
                            : pw.TextAlign.left,
                        style: style.coverStyle(
                          DocumentStyle.body.copyWith(
                            fontSize: 18,
                            color: creativeWithoutPhoto ? dark : light,
                          ),
                          background: _oval ? _tint(style) : identityBackground,
                        ),
                      ),
                    ),
                  ],
                ],
                center: _oval,
                background: creativeWithoutPhoto ? _ivory : null,
              ),
            ),
          if (contacts.isNotEmpty)
            area(
              .095,
              .89,
              contactWidth,
              .10,
              fit(contactWidth, [
                pw.Container(
                  color: wideContacts && !_grid ? _ivory : null,
                  child: coverContacts(
                    person,
                    inline: this != creative,
                    centered: this != creative,
                    style: style.coverStyle(
                      DocumentStyle.body.copyWith(
                        color: _grid ? _ivory : dark,
                        fontSize: 12,
                      ),
                      background: _grid ? dark : _ivory,
                    ),
                  ),
                ),
              ]),
            ),
        ],
      ),
    );
  }

  // SECTION: CV content, anchored entries and measured column continuation
  @override
  pw.MultiPage resume(
    DocumentData data,
    pw.ThemeData fonts,
    DocumentStyle style,
  ) {
    final person = data.personalData;
    final dark = _dark(style);
    final tinted = _tint(style);
    final photo = data.photoBytes == null
        ? null
        : pw.MemoryImage(data.photoBytes!);
    final contacts = ContactInformationBlock.fields(person, style).toList();
    final body = style.prose.copyWith(lineSpacing: 2);
    final sidebarBody = style.bodyStyle(
      DocumentStyle.body.copyWith(lineSpacing: 2),
      background: _oval ? tinted : null,
    );
    final entryTitle = _title(12, style.headingColor(DocumentStyle.ink));
    final hasSidebar =
        !_grid &&
        (contacts.isNotEmpty ||
            data.skills.isNotEmpty ||
            data.languages.isNotEmpty ||
            (_oval && photo != null) ||
            person.fullName.isNotEmpty ||
            person.jobTitle.trim().isNotEmpty ||
            person.summary.trim().isNotEmpty);

    Iterable<ResumeGroup> section(
      String label,
      Iterable<List<ResumePart>> entries, {
      bool side = false,
      bool coral = false,
    }) sync* {
      var first = true;
      for (final entry in entries) {
        final background = _oval
            ? mix(style.primary, _ivory, .76)
            : coral
            ? _coral(style)
            : dark;
        yield ResumeGroup(
          [
            if (first)
              ResumePart(
                _grid
                    ? pw.Column(
                        crossAxisAlignment: pw.CrossAxisAlignment.start,
                        children: [
                          pw.Text(
                            label.toUpperCase(),
                            style: _title(16, style.headingColor(dark)),
                          ),
                          pw.Container(height: 1.4, color: style.accent),
                        ],
                      )
                    : pw.Container(
                        color: background,
                        padding: const pw.EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 3,
                        ),
                        child: pw.Text(
                          _oval || side ? label : label.toUpperCase(),
                          style: _title(
                            side ? DocumentStyle.sidebarHeadingSize : 16,
                            style.headingColor(
                              _oval ? dark : PdfColors.white,
                              background: background,
                            ),
                          ),
                        ),
                      ),
                keepWithNext: true,
              ),
            if (first) ResumePart(pw.SizedBox(height: 6), keepWithNext: true),
            if (_grid && !first)
              ResumePart(
                pw.Container(height: .45, color: DocumentStyle.rule),
                keepWithNext: true,
              ),
            ...entry,
          ],
          gap: first
              ? (side ? DocumentStyle.sidebarSectionGap : 13)
              : side
              ? DocumentStyle.sidebarFieldGap
              : 7,
        );
        first = false;
      }
    }

    List<ResumePart> experience(ExperienceDetails entry) {
      final indent = _grid ? 125.0 : 97.0;
      final date = pw.Text(entry.period, style: style.metadata);
      return [
        if (entry.title.length < 150)
          ResumePart(
            pw.Row(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.SizedBox(width: indent, child: date),
                pw.Expanded(
                  child: pw.Container(
                    padding: const pw.EdgeInsets.only(left: 8),
                    decoration: pw.BoxDecoration(
                      border: pw.Border(
                        left: pw.BorderSide(color: style.accent, width: 1),
                      ),
                    ),
                    child: pw.Text(entry.title, style: entryTitle),
                  ),
                ),
              ],
            ),
            keepWithNext: true,
          )
        else ...[
          ResumePart(date, keepWithNext: true),
          ResumePart.text(
            entry.title,
            entryTitle,
            gap: 2,
            keepWithNext: true,
            indent: indent + 8,
          ),
        ],
        if (entry.company.trim().isNotEmpty)
          ResumePart.text(
            entry.company,
            style.metadata,
            indent: indent + 8,
            gap: 2,
            keepWithNext: entry.description.trim().isNotEmpty,
          ),
        if (entry.description.trim().isNotEmpty)
          ResumePart.text(entry.description, body, indent: indent + 8, gap: 3),
      ];
    }

    List<ResumePart> identity() => [
      if (person.fullName.isNotEmpty)
        ResumePart.text(
          _grid ? person.fullName.toUpperCase() : person.fullName,
          _title(
            _oval ? 24 : 27,
            style.headingColor(dark, background: _oval ? tinted : null),
          ),
          keepWithNext: true,
        ),
      if (person.jobTitle.trim().isNotEmpty)
        ResumePart.text(
          person.jobTitle,
          sidebarBody.copyWith(fontSize: 13),
          gap: 4,
        ),
    ];
    final identityParts = identity();
    final framedPhoto = _grid && photo != null
        ? pw.Container(
            color: style.accent,
            padding: const pw.EdgeInsets.all(2),
            child: pw.Image(photo, width: 83, height: 89, fit: pw.BoxFit.cover),
          )
        : null;
    final compactTechnical =
        _grid &&
        person.fullName.length <= 95 &&
        person.jobTitle.length <= 130 &&
        contacts.every(
          (item) => item.$2.length < 65 && item.$2.split('\n').length < 4,
        );
    final side = [
      if (_oval && photo != null)
        ResumeGroup([
          ResumePart(
            pw.Center(
              child: pw.SizedBox(
                width: 115,
                height: 141,
                child: pw.ClipOval(
                  child: pw.Container(
                    color: dark,
                    padding: const pw.EdgeInsets.all(1.6),
                    child: pw.ClipOval(
                      child: pw.Image(photo, fit: pw.BoxFit.cover),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ]),
      if (hasSidebar && identityParts.isNotEmpty)
        ResumeGroup(identityParts, gap: 9),
      if (!compactTechnical)
        ...section(
          style.label('Kontakt', 'Contact'),
          contacts.map(
            (contact) => [
              if (hasSidebar) ...[
                ResumePart.text(
                  contact.$1,
                  _title(
                    DocumentStyle.sidebarLabelSize,
                    style.bodyColor(dark, background: _oval ? tinted : null),
                  ),
                  keepWithNext: true,
                ),
                ResumePart.text(
                  contact.$2,
                  style.bodyStyle(
                    DocumentStyle.sidebarBody,
                    background: _oval ? tinted : null,
                  ),
                  gap: 4,
                ),
              ] else
                ResumePart.text(
                  '${contact.$1} · ${contact.$2.replaceAll('\n', ', ')}',
                  body,
                ),
            ],
          ),
          side: hasSidebar,
        ),
      if (hasSidebar && person.summary.trim().isNotEmpty)
        ...section(style.label('Kurzprofil', 'Profile'), [
          [
            ResumePart.text(
              person.summary,
              style.bodyStyle(
                DocumentStyle.sidebarBody,
                background: _oval ? tinted : null,
              ),
            ),
          ],
        ], side: true),
    ];
    final capabilities = [
      ...section(
        style.label('Technische Kenntnisse', 'Technical Skills'),
        data.skills.map(
          (skill) => [
            ResumePart.text(skill.name, hasSidebar ? sidebarBody : body),
          ],
        ),
        side: hasSidebar,
        coral: true,
      ),
      ...section(
        style.label('Sprachkenntnisse', 'Languages'),
        data.languages.map(
          (item) => [
            ResumePart.text(
              '${item.name} · ${LanguagesBlock.levelLabel(item.level, style)}',
              hasSidebar ? sidebarBody : body,
            ),
          ],
        ),
        side: hasSidebar,
      ),
    ];
    final main = [
      if (compactTechnical &&
          (identityParts.isNotEmpty ||
              contacts.isNotEmpty ||
              framedPhoto != null))
        ResumeGroup([
          ResumePart(
            pw.Row(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                if (framedPhoto != null) ...[
                  framedPhoto,
                  pw.SizedBox(width: 16),
                ],
                pw.Expanded(
                  child: pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: [
                      if (person.fullName.isNotEmpty)
                        pw.Text(
                          person.fullName.toUpperCase(),
                          style: _title(27, style.headingColor(dark)),
                        ),
                      if (person.jobTitle.trim().isNotEmpty)
                        pw.Text(
                          person.jobTitle,
                          style: body.copyWith(fontSize: 13),
                        ),
                      if (contacts.isNotEmpty) ...[
                        pw.SizedBox(height: 7),
                        pw.Container(height: 1.2, color: style.accent),
                        pw.SizedBox(height: 6),
                        pw.Wrap(
                          spacing: 12,
                          runSpacing: 4,
                          children: [
                            for (final (label, value) in contacts)
                              pw.Text(
                                '$label · ${value.replaceAll('\n', ', ')}',
                                style: style.metadata,
                              ),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
        ])
      else if (!hasSidebar) ...[
        if (identityParts.isNotEmpty) ResumeGroup(identityParts),
        if (framedPhoto != null)
          ResumeGroup([
            ResumePart(
              pw.Align(alignment: pw.Alignment.centerLeft, child: framedPhoto),
            ),
          ], gap: 7),
      ],
      if (!hasSidebar && person.summary.trim().isNotEmpty)
        ...section(style.label('Kurzprofil', 'Profile'), [
          [ResumePart.text(person.summary, body)],
        ]),
      ...section(
        style.label('Berufserfahrung', 'Work Experience'),
        data.experiences.map(
          (item) => experience(WorkExperienceBlock.details(item, style)),
        ),
        coral: true,
      ),
      if (!hasSidebar) ...[...side, ...capabilities],
    ];
    final education = [
      ...section(
        style.label('Ausbildung & Weiterbildung', 'Education & Training'),
        data.educationEntries.map(
          (item) => experience(EducationBlock.details(item, style)),
        ),
      ),
    ];
    final pagination = DocumentPagination();
    Iterable<ResumeGroup> layout(
      String title,
      Iterable<List<ResumePart>> entries,
    ) => section(title, entries, coral: true);
    final additional = DocumentPagination.additional(
      data,
      style,
      entryTitle,
      body,
      layout,
    );
    final projects = DocumentPagination.projects(
      data,
      style,
      entryTitle,
      body,
      DocumentPagination.separated(layout),
    );
    // The title lives in a recurring band. Both columns independently consume
    // their flow, and main content can rewrap across the full sheet afterward.
    final headerHeight = _grid ? 66.0 : 90.0;
    return pw.MultiPage(
      pageTheme: pw.PageTheme(
        pageFormat: PdfPageFormat.a4,
        margin: _margin,
        theme: _fonts(fonts),
        buildBackground: (context) => pw.FullPage(
          ignoreMargins: true,
          child: pw.CustomPaint(
            size: PdfPoint(PdfPageFormat.a4.width, PdfPageFormat.a4.height),
            painter: (canvas, size) {
              _art(canvas, size, style, cover: false);
              if (_oval && pagination.hasSidebar(context)) {
                polygon(canvas, size, tinted, [
                  (0, .148),
                  ((_margin.left + _sideWidth + 6) / size.x, .148),
                  ((_margin.left + _sideWidth + 6) / size.x, 1),
                  (0, 1),
                ]);
              }
            },
          ),
        ),
      ),
      header: (context) => pw.SizedBox(
        height: headerHeight,
        child: pw.Align(
          alignment: _oval ? pw.Alignment.topRight : pw.Alignment.topLeft,
          child: pw.Text(
            pagination.isSupplementary(context)
                ? (_oval
                      ? style.label('Bewerbung', 'Application')
                      : style.label('BEWERBUNG', 'APPLICATION'))
                : _oval
                ? style.label('Lebenslauf', 'Curriculum Vitae')
                : style.label('LEBENSLAUF', 'CURRICULUM VITAE'),
            style: _title(32, style.headingColor(_ivory, background: dark)),
          ),
        ),
      ),
      footer: (context) => DocumentFooter.build(
        context,
        style: style,
        labelBackground: _oval && pagination.hasSidebar(context)
            ? tinted
            : null,
      ),
      build: (context) => pagination.build(
        context,
        style: style,
        margin: _margin,
        resume: main,
        education: education,
        additional: additional,
        projects: projects,
        personalSidebar: hasSidebar ? side : [],
        educationSidebar: hasSidebar ? capabilities : [],
        skipEmptyResume: !_grid && side.isEmpty && data.experiences.isEmpty,
        sidebarWidth: _sideWidth,
        gutter: _gutter,
        headerHeight: headerHeight,
      ),
    );
  }
}
