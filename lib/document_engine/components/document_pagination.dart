import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../models/document_data.dart';
import '../../features/skills/models/skill_group.dart';
import '../theme/document_style.dart';
import 'document_footer.dart';
import 'project_layout.dart';
import 'resume_flow.dart';
import 'skill_category_block.dart';

typedef SectionLayout = Iterable<ResumeGroup> Function(
  String title,
  Iterable<List<ResumePart>> entries,
);

// SECTION: Order and width rules for generated document sections
class DocumentPagination {
  final _sidebarPages = <int>{};
  final _sidebarTop = <int, double>{};
  final _sidebarBottom = <int, double>{};
  final _supplementaryPages = <int>{};
  final _portfolioPages = <int>{};
  int? _firstPage;

  bool hasSidebar(pw.Context context) {
    _firstPage ??= context.pageNumber;
    return _sidebarPages.contains(context.pageNumber - _firstPage!);
  }

  double? sidebarTop(pw.Context context) =>
      _sidebarTop[context.pageNumber - (_firstPage ??= context.pageNumber)];
  double? sidebarBottom(pw.Context context) =>
      _sidebarBottom[context.pageNumber - (_firstPage ??= context.pageNumber)];

  bool isFirst(pw.Context context) {
    _firstPage ??= context.pageNumber;
    return context.pageNumber == _firstPage;
  }

  bool isPortfolio(pw.Context context) => _portfolioPages.contains(
    context.pageNumber - (_firstPage ??= context.pageNumber),
  );

  bool isSupplementary(pw.Context context) {
    _firstPage ??= context.pageNumber;
    return _supplementaryPages.contains(context.pageNumber - _firstPage!);
  }

  List<pw.Widget> build(
    pw.Context context, {
    required DocumentStyle style,
    required pw.EdgeInsets margin,
    required List<ResumeGroup> resume,
    required List<ResumeGroup> education,
    required List<ResumeGroup> additional,
    required List<ProjectLayoutRun> projects,
    List<ResumeGroup> personalSidebar = const [],
    List<ResumeGroup> educationSidebar = const [],
    bool skipEmptyResume = false,
    double sidebarWidth = 0,
    double gutter = 0,
    double headerHeight = 0,
    double? continuationHeaderHeight,
    pw.TextStyle? sidebarContinuationStyle,
  }) {
    _sidebarPages.clear();
    _sidebarTop.clear();
    _sidebarBottom.clear();
    _supplementaryPages.clear();
    _portfolioPages.clear();
    final width = PdfPageFormat.a4.width - margin.horizontal;
    final footer = DocumentFooter.content(style, '0 / 0')
      ..layout(context, pw.BoxConstraints(maxWidth: width));
    final printableHeight =
        PdfPageFormat.a4.height - margin.vertical - footer.box!.height - .25;
    final sheets = <pw.Widget>[];
    var index = 0;

    double measure(pw.Widget widget, double availableWidth) {
      widget.layout(context, pw.BoxConstraints.tightFor(width: availableWidth));
      return widget.box!.height;
    }

    List<pw.Widget> take(
      ResumeFlow flow,
      double availableWidth,
      double height, {
      pw.TextStyle? headingStyle,
    }) {
      final label = flow.continuationTitle;
      if (label == null) return flow.takePage(context, availableWidth, height);
      final heading = pw.Padding(
        padding: const pw.EdgeInsets.only(bottom: 8),
        child: pw.Text(label, style: headingStyle ?? style.subheading),
      );
      final result = flow.takePage(
        context,
        availableWidth,
        height,
        leading: [heading],
        leadingHeight: measure(heading, availableWidth),
      );
      // A full-height unsplittable entry must still be able to advance.
      return result.length == 1
          ? flow.takePage(context, availableWidth, height)
          : result;
    }

    pw.Widget column(double width, List<pw.Widget> children) => pw.SizedBox(
      width: width,
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.stretch,
        children: children,
      ),
    );

    double header(int page) =>
        page == 0 ? headerHeight : continuationHeaderHeight ?? headerHeight;
    double capacity(int page) => printableHeight - header(page);

    double occupied = 0;
    bool previousSidebar = false;
    pw.Widget block(
      List<pw.Widget> main,
      List<pw.Widget> side,
      bool withSidebar,
    ) => withSidebar
        ? pw.Row(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              column(sidebarWidth, side),
              pw.SizedBox(width: gutter),
              column(width - sidebarWidth - gutter, main),
            ],
          )
        : column(width, main);

    final compactSections = {
      style.label('Sprachkenntnisse', 'Languages'),
      style.label('Weitere Angaben', 'Additional Information'),
    };

    void paginate(
      List<ResumeGroup> groups, {
      List<ResumeGroup> sidebar = const [],
      bool forceSidebarOnFirst = false,
      bool forcePage = false,
      bool supplementary = false,
      bool joinPrevious = true,
      bool shortAdditional = false,
    }) {
      var content = ResumeFlow(groups, keepSections: compactSections);
      var supporting = ResumeFlow(sidebar, keepSections: compactSections);
      var first = true;
      final withFirstSidebar = sidebar.isNotEmpty || forceSidebarOnFirst;
      if (joinPrevious &&
          sheets.isNotEmpty &&
          (!content.done || !supporting.done)) {
        final pageHeight = capacity(index - 1);
        final prefixHeight = occupied + DocumentStyle.sectionGap;
        final belowHalf = canShareSection(occupied, pageHeight);
        if (prefixHeight < pageHeight && (belowHalf || shortAdditional)) {
          final mainWidth = withFirstSidebar
              ? width - sidebarWidth - gutter
              : width;
          // Both columns must make progress before accepting a shared block.
          // An invisible leading item makes ResumeFlow apply its entry keep rules.
          List<pw.Widget>? trial(ResumeFlow flow, double columnWidth) {
            if (flow.done) return [];
            final items = flow.takePage(
              context,
              columnWidth,
              pageHeight,
              leading: [pw.SizedBox()],
              leadingHeight: prefixHeight,
              omitFirstGap: true,
            );
            return items.length == 1 ? null : items.sublist(1);
          }

          final main = trial(content, mainWidth);
          final side = trial(supporting, sidebarWidth);
          if (main != null &&
              side != null &&
              (belowHalf || (content.done && supporting.done))) {
            final next = block(main, side, withFirstSidebar);
            final previous = sheets.removeLast();
            sheets.add(
              column(width, [
                previous,
                pw.SizedBox(height: DocumentStyle.sectionGap),
                next,
              ]),
            );
            final page = index - 1;
            final contentTop = margin.top + header(page);
            if (withFirstSidebar && !previousSidebar) {
              _sidebarTop[page] = contentTop + prefixHeight - 8;
              _sidebarPages.add(page);
            } else if (!withFirstSidebar && previousSidebar) {
              _sidebarBottom[page] = contentTop + occupied + 8;
            }
            previousSidebar = withFirstSidebar;
            occupied = prefixHeight + measure(next, width);
            first = false;
          } else {
            content = ResumeFlow(groups, keepSections: compactSections);
            supporting = ResumeFlow(sidebar, keepSections: compactSections);
          }
        }
      }
      while (!content.done || !supporting.done || (first && forcePage)) {
        if (sheets.isNotEmpty) sheets.add(pw.NewPage());
        if (supplementary) _supplementaryPages.add(index);
        final withSidebar = !supporting.done || (first && forceSidebarOnFirst);
        if (withSidebar) _sidebarPages.add(index);
        final height = capacity(index);
        final mainWidth = withSidebar ? width - sidebarWidth - gutter : width;
        final page = block(
          take(content, mainWidth, height),
          withSidebar
              ? take(
                  supporting,
                  sidebarWidth,
                  height,
                  headingStyle: sidebarContinuationStyle,
                )
              : [],
          withSidebar,
        );
        occupied = measure(page, width);
        previousSidebar = withSidebar;
        sheets.add(page);
        first = false;
        index++;
      }
    }

    final skillTitle = style.label('Technische Kenntnisse', 'Technical Skills');
    final languageTitle = style.label('Sprachkenntnisse', 'Languages');
    bool capability(ResumeGroup group) =>
        group.sectionTitle == skillTitle || group.sectionTitle == languageTitle;
    final hasEducation = education.isNotEmpty || educationSidebar.isNotEmpty;
    if (!skipEmptyResume || !hasEducation) {
      paginate(
        resume.where((group) => !capability(group)).toList(),
        sidebar: personalSidebar,
        forcePage: true,
      );
    }
    paginate(
      education.where((group) => !capability(group)).toList(),
      sidebar: educationSidebar,
      forceSidebarOnFirst: personalSidebar.isNotEmpty,
    );
    paginate([...resume.where(capability), ...education.where(capability)]);
    paginate(additional, supplementary: true, shortAdditional: true);
    var lastDedicated = false;
    for (final project in projects) {
      final portfolio = project.portfolio;
      if (portfolio != null) {
        for (final page in portfolio.pages(context, width, printableHeight)) {
          if (sheets.isNotEmpty) sheets.add(pw.NewPage());
          _supplementaryPages.add(index);
          _portfolioPages.add(index++);
          sheets.add(page);
        }
        occupied = capacity(index - 1);
        previousSidebar = false;
      } else {
        paginate(
          project.groups,
          supplementary: true,
          joinPrevious: !project.dedicated && !lastDedicated,
        );
      }
      lastDedicated = project.dedicated;
    }
    return sheets;
  }

  static bool canShareSection(double occupied, double usable) =>
      occupied < usable / 2;

  static Iterable<List<ResumePart>> skills(
    Iterable<String> names,
    pw.TextStyle style, {
    bool sidebar = false,
    bool bullets = false,
    ResumeBlock? block,
  }) sync* {
    final values = names.toList();

    if (sidebar) {
      for (final name in values) {
        yield [_skill(name, style, bullets: bullets, block: block)];
      }
      return;
    }
    final columns =
        values.length >= 6 && values.every((name) => name.runes.length <= 27)
        ? 3
        : 2;
    var start = 0;
    while (start < values.length) {
      if (values[start].runes.length > 44) {
        yield [_skill(values[start++], style, bullets: bullets, block: block)];
        continue;
      }
      var end = start + 1;
      while (end < values.length &&
          end - start < columns &&
          values[end].runes.length <= 44) {
        end++;
      }
      yield [
        ResumePart(
          pw.Row(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              for (var index = start; index < start + columns; index++) ...[
                if (index != start) pw.SizedBox(width: 14),
                pw.Expanded(
                  child: index < end
                      ? _skill(values[index], style, bullets: bullets).child
                      : pw.SizedBox(),
                ),
              ],
            ],
          ),
          block: block,
        ),
      ];
      start = end;
    }
  }

  static const skillColumns = 2;

  /// Block identity of the trailing skills without a category.
  static const uncategorizedBlock = '~uncategorized';

  /// Packs skill names into rows of exactly [columns] cells in saved order.
  static List<List<String>> packRows(
    List<String> names, {
    required int columns,
  }) => [
    for (var start = 0; start < names.length; start += columns)
      names.sublist(start, (start + columns).clamp(0, names.length)),
  ];

  static ResumePart _skill(
    String name,
    pw.TextStyle style, {
    bool bullets = false,
    ResumeBlock? block,
  }) {
    final text = ResumePart.text(name, style, block: block);
    return bullets
        ? ResumePart(
            pw.Row(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.SizedBox(width: 11, child: pw.Text('•', style: style)),
                pw.Expanded(child: text.child),
              ],
            ),
            block: block,
          )
        : text;
  }

  static ResumePart _row(
    List<String> row,
    pw.TextStyle style, {
    bool bullets = false,
    ResumeBlock? block,
    int columns = skillColumns,
  }) => ResumePart(
    pw.Row(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        for (var index = 0; index < columns; index++) ...[
          if (index != 0) pw.SizedBox(width: 14),
          pw.Expanded(
            child: index < row.length
                ? _skill(row[index], style, bullets: bullets).child
                : pw.SizedBox(),
          ),
        ],
      ],
    ),
    block: block,
  );

  // ==================================================
  // SECTION: Grouped Skills
  // ==================================================

  /// Lays out skills grouped by category. Groups without a heading
  /// (uncategorized skills, or profiles without categories) keep the flat
  /// layout. A category forms one measured block with two equal skill columns
  /// in full width and a single column in a sidebar.
  static Iterable<List<ResumePart>> skillGroups(
    List<SkillGroup> groups,
    pw.TextStyle style, {
    required SkillCategoryBlock block,
    bool sidebar = false,
    bool bullets = false,
  }) sync* {
    var first = true;
    for (final group in groups) {
      final names = group.skills.map((skill) => skill.name).toList();

      if (names.isEmpty) continue;

      final category = group.category;
      final title = category?.name;

      if (category == null || title == null) {
        final entries = skills(
          names,
          style,
          sidebar: sidebar,
          bullets: bullets,
          // Uncategorized skills after a category stay together without a
          // heading of their own, while flat profiles keep the legacy flow.
          block: first ? null : const ResumeBlock(uncategorizedBlock),
        ).toList();
        yield [
          // Uncategorized skills follow the configured categories without a
          // heading of their own, so they keep the category spacing.
          if (!first)
            ResumePart(
              pw.SizedBox(height: block.blockGap - DocumentStyle.skillGap),
            ),
          ...entries.first,
        ];
        yield* entries.skip(1);
        continue;
      }

      final marker = ResumeBlock(
        category.id,
        continuation: block.build(title, first: false, continued: true),
      );
      final rows = sidebar
          ? [
              for (final name in names)
                [_skill(name, style, bullets: bullets, block: marker)],
            ]
          : [
              for (final row in packRows(names, columns: skillColumns))
                [_row(row, style, bullets: bullets, block: marker)],
            ];

      yield [
        ResumePart(
          block.build(title, first: first, continued: false),
          keepWithNext: true,
          block: marker,
        ),
        ...rows.first,
      ];
      yield* rows.skip(1);
      first = false;
    }
  }

  static List<ResumeGroup> additional(
    DocumentData data,
    DocumentStyle style,
    pw.TextStyle title,
    pw.TextStyle body,
    SectionLayout layout,
  ) => layout(
    style.label('Weitere Angaben', 'Additional Information'),
    data.customSections.map(
      (item) => [
        ResumePart.text(item.title, title, keepWithNext: true),
        if (item.text.trim().isNotEmpty)
          ...ResumePart.paragraphs(item.text, body),
      ],
    ),
  ).toList();

  static List<ProjectLayoutRun> projects(
    DocumentData data,
    DocumentStyle style,
    pw.TextStyle title,
    pw.TextStyle body,
    SectionLayout layout, {
    required ProjectPageStyle appearance,
  }) {
    final heading = style.label('Projekte', 'Projects');
    final result = <ProjectLayoutRun>[];
    final text = <List<ResumePart>>[];
    void flushText() {
      if (text.isEmpty) return;
      result.add(ProjectLayoutRun(layout(heading, text).toList()));
      text.clear();
    }

    for (final project in data.projects) {
      final bytes = data.projectImages[project.id];
      pw.MemoryImage? source;
      if (bytes != null && bytes.isNotEmpty) {
        try {
          source = pw.MemoryImage(bytes);
        } on Exception {
          // Unreadable saved media leaves the project's text available.
        }
      }
      if (source == null) {
        text.add(projectText(project, style, title, body));
      } else {
        flushText();
        result.add(
          ProjectLayoutRun(
            const [],
            dedicated: true,
            portfolio: ProjectPortfolio(project, source, appearance),
          ),
        );
      }
    }
    flushText();
    return result;
  }

  static SectionLayout separated(SectionLayout layout) =>
      (title, items) => layout(title, items).indexed.map(
        (item) => item.$1 == 0
            ? item.$2
            : ResumeGroup(
                [
                  ResumePart(
                    pw.Container(height: .6, color: DocumentStyle.rule),
                    keepWithNext: true,
                  ),
                  ResumePart(pw.SizedBox(height: 8), keepWithNext: true),
                  ...item.$2.parts,
                ],
                gap: 13,
                sectionTitle: item.$2.sectionTitle,
              ),
      );
}
