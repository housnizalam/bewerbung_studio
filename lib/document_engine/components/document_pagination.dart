import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../models/document_data.dart';
import '../theme/document_style.dart';
import 'document_footer.dart';
import 'project_document_entry.dart';
import 'resume_flow.dart';

typedef SectionLayout = Iterable<ResumeGroup> Function(
  String title,
  Iterable<List<ResumePart>> entries,
);

// SECTION: Order and width rules for generated document sections
class DocumentPagination {
  final _sidebarPages = <int>{};
  final _supplementaryPages = <int>{};
  int? _firstPage;

  bool hasSidebar(pw.Context context) {
    _firstPage ??= context.pageNumber;
    return _sidebarPages.contains(context.pageNumber - _firstPage!);
  }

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
    required List<ResumeGroup> projects,
    List<ResumeGroup> personalSidebar = const [],
    List<ResumeGroup> educationSidebar = const [],
    bool skipEmptyResume = false,
    double sidebarWidth = 0,
    double gutter = 0,
    double headerHeight = 0,
  }) {
    _sidebarPages.clear();
    _supplementaryPages.clear();
    final width = PdfPageFormat.a4.width - margin.horizontal;
    final footer = DocumentFooter.content(style, '0 / 0')
      ..layout(context, pw.BoxConstraints(maxWidth: width));
    final height =
        PdfPageFormat.a4.height -
        margin.vertical -
        headerHeight -
        footer.box!.height -
        .25;
    final sheets = <pw.Widget>[];
    var index = 0;

    pw.Widget column(double width, List<pw.Widget> children) => pw.SizedBox(
      width: width,
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.stretch,
        children: children,
      ),
    );

    void paginate(
      List<ResumeGroup> groups, {
      List<ResumeGroup> sidebar = const [],
      bool forceSidebarOnFirst = false,
      bool forcePage = false,
      bool supplementary = false,
    }) {
      final content = ResumeFlow(groups);
      final supporting = ResumeFlow(sidebar);
      var first = true;
      while (!content.done || !supporting.done || (first && forcePage)) {
        if (sheets.isNotEmpty) sheets.add(pw.NewPage());
        if (supplementary) _supplementaryPages.add(index);
        final withSidebar = !supporting.done || (first && forceSidebarOnFirst);
        final contentWidth = withSidebar
            ? width - sidebarWidth - gutter
            : width;
        final main = column(
          contentWidth,
          content.takePage(context, contentWidth, height),
        );
        if (withSidebar) {
          _sidebarPages.add(index);
          sheets.add(
            pw.Row(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                column(
                  sidebarWidth,
                  supporting.takePage(context, sidebarWidth, height),
                ),
                pw.SizedBox(width: gutter),
                main,
              ],
            ),
          );
        } else {
          sheets.add(main);
        }
        first = false;
        index++;
      }
    }

    if (!skipEmptyResume || (education.isEmpty && educationSidebar.isEmpty)) {
      paginate(resume, sidebar: personalSidebar, forcePage: true);
    }
    paginate(
      education,
      sidebar: educationSidebar,
      forceSidebarOnFirst: personalSidebar.isNotEmpty,
    );
    paginate(additional, supplementary: true);
    paginate(projects, supplementary: true);
    return sheets;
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
          ResumePart.text(item.text.trimRight(), body, gap: 5),
      ],
    ),
  ).toList();

  static List<ResumeGroup> projects(
    DocumentData data,
    DocumentStyle style,
    pw.TextStyle title,
    pw.TextStyle body,
    SectionLayout layout,
  ) => layout(
    style.label('Projekte', 'Projects'),
    data.projects.map((project) {
      final image = ProjectDocumentEntry.imageFor(
        project,
        data.projectImages[project.id],
        heightLimit: 295,
        widthLimit: 450,
      );
      return [
        ResumePart.text(project.title, title, keepWithNext: true),
        if (project.description.trim().isNotEmpty)
          ResumePart.text(project.description, body, gap: 5),
        if (project.technologies.trim().isNotEmpty)
          ResumePart.text(
            ProjectDocumentEntry.technologies(project, style),
            DocumentStyle.detail,
            gap: 5,
          ),
        if (project.projectUrl.trim().isNotEmpty)
          ResumePart.text(
            project.projectUrl,
            style.link,
            gap: 5,
            link: ProjectDocumentEntry.hasWebLink(project.projectUrl)
                ? pw.AnnotationUrl(project.projectUrl)
                : null,
          ),
        if (image != null) ResumePart(image, gap: 10),
      ];
    }),
  ).toList();

  static SectionLayout separated(SectionLayout layout) =>
      (title, items) => layout(title, items).indexed.map(
        (item) => item.$1 == 0
            ? item.$2
            : ResumeGroup([
                ResumePart(
                  pw.Container(height: .6, color: DocumentStyle.rule),
                  keepWithNext: true,
                ),
                ResumePart(pw.SizedBox(height: 8), keepWithNext: true),
                ...item.$2.parts,
              ], gap: 16),
      );
}
