import 'dart:math' as math;

import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../../features/projects/models/project_entry.dart';
import '../theme/document_style.dart';
import 'document_links.dart';
import 'project_document_entry.dart';
import 'resume_flow.dart';

class ProjectLayoutRun {
  final List<ResumeGroup> groups;
  final bool dedicated;
  final ProjectPortfolio? portfolio;

  const ProjectLayoutRun(this.groups, {this.dedicated = false, this.portfolio});
}

// SECTION: Template styling hooks for the measured portfolio layout
class ProjectPageStyle {
  final DocumentStyle document;
  final pw.TextStyle title;
  final pw.TextStyle body;
  final double topSpace;
  final double bottomSpace;
  final pw.Widget Function() label;
  final pw.Widget Function(pw.Widget) frame;
  final pw.Widget Function(String, pw.AnnotationUrl) link;

  const ProjectPageStyle({
    required this.document,
    required this.title,
    required this.body,
    required this.label,
    required this.frame,
    required this.link,
    this.topSpace = 26,
    this.bottomSpace = 14,
  });
}

String projectLinkLabel(ProjectEntry project, DocumentStyle style) {
  final text = project.projectUrl.trim();
  final host = Uri.tryParse(text.contains('://') ? text : 'https://$text')
      ?.host;
  return host == 'github.com' || host == 'www.github.com'
      ? 'GitHub'
      : style.label('Projekt ansehen', 'View project');
}

List<ResumePart> projectText(
  ProjectEntry project,
  DocumentStyle style,
  pw.TextStyle title,
  pw.TextStyle body, {
  ProjectPageStyle? appearance,
}) {
  final url = project.projectUrl.trim();
  final link = DocumentLinks.web(url);
  return [
    ResumePart.text(project.title, title, keepWithNext: true),
    if (project.description.trim().isNotEmpty)
      ...ResumePart.paragraphs(
        project.description,
        body,
        gap: appearance == null ? 5 : 12,
      ),
    if (project.technologies.trim().isNotEmpty)
      ResumePart.text(
        ProjectDocumentEntry.technologies(project, style),
        appearance == null
            ? style.bodyStyle(DocumentStyle.detail)
            : body.copyWith(fontSize: 11, fontWeight: pw.FontWeight.bold),
        gap: appearance == null ? 5 : 14,
      ),
    if (url.isNotEmpty)
      if (link != null && appearance != null)
        ResumePart(
          pw.Align(
            alignment: pw.Alignment.centerLeft,
            child: appearance.link(projectLinkLabel(project, style), link),
          ),
          gap: 16,
        )
      else
        ResumePart.text(
          link == null ? url : projectLinkLabel(project, style),
          style.link.copyWith(
            decoration: link == null ? null : pw.TextDecoration.underline,
          ),
          gap: 5,
          link: link,
        ),
  ];
}

// SECTION: Page measurement and image geometry shared by portfolio styles
class ProjectPortfolio {
  final ProjectEntry project;
  final pw.MemoryImage image;
  final ProjectPageStyle style;

  const ProjectPortfolio(this.project, this.image, this.style);

  static PdfPoint containedSize(double aspect, double width, double height) {
    final actualWidth = math.min(width, height * aspect);
    return PdfPoint(actualWidth, actualWidth / aspect);
  }

  Iterable<pw.Widget> pages(
    pw.Context context,
    double width,
    double capacity,
  ) sync* {
    const gap = 18.0;
    final height = capacity - style.topSpace - style.bottomSpace;
    final aspect = image.width! / image.height!;

    pw.Widget column(List<pw.Widget> children) => pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.stretch,
      children: children,
    );
    double measure(pw.Widget widget, double atWidth) {
      widget.layout(context, pw.BoxConstraints.tightFor(width: atWidth));
      return widget.box!.height;
    }

    List<ResumePart> parts(double title, double body) => projectText(
      project,
      style.document,
      style.title.copyWith(fontSize: title),
      style.body.copyWith(fontSize: body),
      appearance: style,
    );
    final badgeHeight = measure(style.label(), width);
    double textHeight(List<ResumePart> list, double atWidth) => measure(
      column([
        for (final (index, item) in list.indexed) ...[
          if (index != 0 && item.gap > 0) pw.SizedBox(height: item.gap),
          item.child,
        ],
      ]),
      atWidth,
    );

    pw.Widget picture(double maxWidth, double maxHeight) {
      // The frame has its own two-point allowance. The source bytes and
      // aspect ratio are unchanged, including transparent pixels.
      final size = containedSize(aspect, maxWidth - 2, maxHeight - 2);
      return pw.Center(
        child: style.frame(
          pw.Image(
            image,
            width: size.x,
            height: size.y,
            fit: pw.BoxFit.contain,
          ),
        ),
      );
    }

    final room = height - badgeHeight - gap * 3;
    final naturalHeight = (width - 2) / aspect + 2;
    final minimumImage = math.min(naturalHeight, room * .49);
    final hasDetails = parts(24, 11).length > 1;
    final contentRoom = room + (hasDetails ? 0 : gap);

    var selected = parts(18, 10);
    for (final (titleSize, bodySize) in [
      (34.0, 13.0),
      (28.0, 11.0),
      (24.0, 11.0),
      (20.0, 10.5),
    ]) {
      final candidate = parts(titleSize, bodySize);
      final candidateRoom = contentRoom - textHeight(candidate, width);
      // Make room for the image first, especially when it is tall.
      final desired = titleSize > 24
          ? math.min(naturalHeight, room * .73)
          : minimumImage;
      if (candidateRoom >= desired) {
        selected = candidate;
        break;
      }
    }

    final title = ResumeFlow([
      ResumeGroup([selected.first]),
    ]);
    final details = selected.skip(1).toList();
    final flow = ResumeFlow([if (details.isNotEmpty) ResumeGroup(details)]);
    final detailHeight = textHeight(details, width);
    List<pw.Widget> titleWidgets;
    while (true) {
      titleWidgets = title.takePage(context, width, contentRoom - minimumImage);
      if (title.done) break;
      // Exceptionally long titles can flow before the image without clipping.
      yield column([
        pw.SizedBox(height: style.topSpace),
        style.label(),
        pw.SizedBox(height: gap),
        ...titleWidgets,
      ]);
    }

    final afterTitle = contentRoom - measure(column(titleWidgets), width);
    final firstImage = picture(
      width,
      math.max(minimumImage, afterTitle - detailHeight),
    );
    final imageHeight = measure(firstImage, width);
    final firstText = flow
        .takePage(
          context,
          width,
          // Allow for rounding when the measured image and text fill the page.
          afterTitle - imageHeight + .001,
          leading: [pw.SizedBox()],
          omitFirstGap: true,
        )
        .skip(1)
        .toList();
    yield column([
      pw.SizedBox(height: style.topSpace),
      style.label(),
      pw.SizedBox(height: gap),
      ...titleWidgets,
      pw.SizedBox(height: gap),
      firstImage,
      if (firstText.isNotEmpty) ...[pw.SizedBox(height: gap), ...firstText],
    ]);

    while (!flow.done) {
      yield column([
        pw.SizedBox(height: style.topSpace),
        style.label(),
        pw.SizedBox(height: gap),
        ...flow.takePage(context, width, height - badgeHeight - gap),
      ]);
    }
  }
}
