import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import 'document_links.dart';
import '../theme/document_style.dart';

// SECTION: Measured flow for a resume column
class ResumeFlow {
  ResumeFlow(this.groups, {this.keepSections = const {}});

  final Set<String> keepSections;

  final List<ResumeGroup> groups;
  int _group = 0;
  int _part = 0;
  _FlowParagraph? _continuation;

  bool get done => _group == groups.length;
  String? get continuationTitle {
    if (done) return null;
    final title = groups[_group].sectionTitle;
    return _part > 0 || (_group > 0 && groups[_group - 1].sectionTitle == title)
        ? title
        : null;
  }

  /// Share of a page a block may leave empty to stay complete.
  static const blockShare = .2;

  /// The block the current position belongs to when its heading was already
  /// printed on an earlier page.
  pw.Widget? get _blockHeader {
    if (done) return null;
    final block = _blockOf(groups[_group]);
    final continuation = block?.continuation;
    if (continuation == null) return null;
    final started =
        _part > 0 ||
        _continuation != null ||
        (_group > 0 && _blockOf(groups[_group - 1])?.id == block!.id);
    return started ? continuation : null;
  }

  static ResumeBlock? _blockOf(ResumeGroup group) {
    for (final part in group.parts) {
      final block = part.block;
      if (block != null) return block;
    }
    return null;
  }

  List<pw.Widget> takePage(
    pw.Context context,
    double width,
    double capacity, {
    List<pw.Widget> leading = const [],
    double leadingHeight = 0,
    bool omitFirstGap = false,
  }) {
    final children = <pw.Widget>[...leading];
    var remaining = capacity - leadingHeight;

    double measure(ResumePart part, pw.Widget child, {bool continued = false}) {
      child.layout(
        context,
        pw.BoxConstraints.tightFor(
          width: width - part.insetFor(width, continued: continued),
        ),
      );
      return child.box!.height;
    }

    // SECTION: Repeat a block heading that continues on a new page.
    var reopened = false;
    final header = _blockHeader;
    if (header != null) {
      final part = groups[_group].parts[_part];
      final child = _continuation ?? part.child;
      header.layout(context, pw.BoxConstraints.tightFor(width: width));
      final height = header.box!.height;
      if (height + measure(part, child, continued: _continuation != null) <=
          remaining) {
        children.add(header);
        remaining -= height;
        reopened = true;
      }
    }
    final baseline = children.length;

    while (!done) {
      final group = groups[_group];
      final part = group.parts[_part];
      final continuing = _continuation != null;
      final child = _continuation ?? part.child;
      final gap =
          children.isEmpty ||
              (omitFirstGap && children.length == leading.length) ||
              (reopened && children.length == baseline)
          ? 0.0
          : (_part == 0 ? group.gap : part.gap);
      final available = remaining - gap;
      if (available <= 0) break;

      final title = group.sectionTitle;
      if (_part == 0 &&
          !continuing &&
          children.isNotEmpty &&
          title != null &&
          keepSections.contains(title) &&
          (_group == 0 || groups[_group - 1].sectionTitle != title)) {
        var total = 0.0;
        for (var index = _group; index < groups.length; index++) {
          final next = groups[index];
          if (next.sectionTitle != title) break;
          if (index != _group) total += next.gap;
          for (final (position, item) in next.parts.indexed) {
            total += measure(item, item.child);
            if (position != 0) total += item.gap;
          }
          if (total > capacity) break;
        }
        if (total <= capacity && total > available) break;
      }
      final block = _blockOf(group);
      if (_part == 0 &&
          !continuing &&
          block != null &&
          children.length > baseline &&
          (_group == 0 || _blockOf(groups[_group - 1])?.id != block.id)) {
        // Keep one category complete while the space it leaves stays small.
        var total = 0.0;
        for (var index = _group; index < groups.length; index++) {
          final next = groups[index];
          if (_blockOf(next)?.id != block.id) break;
          if (index != _group) total += next.gap;
          for (final (position, item) in next.parts.indexed) {
            total += measure(item, item.child);
            if (position != 0) total += item.gap;
          }
          if (total > capacity) break;
        }
        if (total <= capacity &&
            total > available &&
            available <= capacity * blockShare) {
          break;
        }
      }
      final height = measure(part, child, continued: continuing);
      if (children.isNotEmpty && _continuation == null) {
        // Keep compact entries together. For larger entries, keep the heading
        // and metadata with the first lines of the following paragraph.
        var total = 0.0;
        var minimum = 0.0;
        var keep = true;
        for (var index = _part; index < group.parts.length; index++) {
          final item = group.parts[index];
          final spacing = index == _part ? 0.0 : item.gap;
          final size = index == _part ? height : measure(item, item.child);
          total += spacing + size;
          if (keep) {
            minimum +=
                spacing + (item.keepWithNext ? size : item.startHeight(size));
            keep = item.keepWithNext;
          }
          if (!keep && (_part > 0 || total > capacity)) break;
        }
        final required = _part == 0 && total <= capacity ? total : minimum;
        if (required > available && required <= capacity) break;
      }

      pw.Widget fragment = child;
      var used = height;
      if (height > available) {
        if (child is! _FlowParagraph || available < part.startHeight(height)) {
          if (children.isEmpty) {
            throw StateError('Resume content cannot fit on a page');
          }
          break;
        }
        final (head, tail) = child.split(
          context,
          width - part.insetFor(width, continued: continuing),
          available,
        );
        _continuation = tail;
        fragment = head;
        used = measure(part, head, continued: continuing);
      } else {
        _continuation = null;
        if (++_part == group.parts.length) {
          _part = 0;
          _group++;
        }
      }
      if (gap > 0) children.add(pw.SizedBox(height: gap));
      children.add(part.decorate(fragment, width, continued: continuing));
      remaining -= gap + used;
      if (_continuation != null) break;
    }
    return children;
  }
}

class ResumeGroup {
  const ResumeGroup(this.parts, {this.gap = 0, this.sectionTitle});

  final String? sectionTitle;

  final List<ResumePart> parts;
  final double gap;
}

/// One repeatable block of consecutive entries, for example a skill category.
/// [continuation] is printed again when the block continues on a new page.
class ResumeBlock {
  const ResumeBlock(this.id, {this.continuation});

  final String id;
  final pw.Widget? continuation;
}

class ResumePart {
  const ResumePart(
    this.child, {
    this.gap = 0,
    this.keepWithNext = false,
    this.rule,
    this.indent = 0,
    this.dateIndent = false,
    this.marker = false,
    this.block,
  });

  ResumePart.text(
    String value,
    pw.TextStyle style, {
    pw.TextAlign align = pw.TextAlign.left,
    pw.AnnotationUrl? link,
    this.gap = 0,
    this.keepWithNext = false,
    this.rule,
    this.indent = 0,
    this.dateIndent = false,
    this.marker = false,
    this.block,
  }) : child = _FlowParagraph(
         pw.TextSpan(
           text: value.replaceAll('\r\n', '\n').replaceAll('\r', '\n'),
           style: DocumentLinks.canBreak(value, linked: link != null)
               ? style.copyWith(wordSpacing: 0)
               : style,
           annotation: link,
         ),
         align,
       );

  static List<ResumePart> paragraphs(
    String value,
    pw.TextStyle style, {
    double gap = DocumentStyle.entryDetailGap,
    PdfColor? rule,
    double indent = 0,
    bool dateIndent = false,
  }) {
    final paragraphs = value
        .replaceAll('\r\n', '\n')
        .replaceAll('\r', '\n')
        .trim()
        .split(RegExp(r'\n[ \t]*\n(?:[ \t]*\n)*'));
    return [
      for (final (index, paragraph) in paragraphs.indexed)
        if (paragraph.trim().isNotEmpty)
          ResumePart.text(
            paragraph.trimRight(),
            style,
            gap: index == 0 ? gap : DocumentStyle.entryDetailGap,
            rule: rule,
            indent: indent,
            dateIndent: dateIndent,
          ),
    ];
  }

  final pw.Widget child;
  final double gap;
  final bool keepWithNext;
  final PdfColor? rule;
  final double indent;
  final bool marker;

  final bool dateIndent;
  final ResumeBlock? block;

  double insetFor(double width, {bool continued = false}) =>
      (continued
          ? 0
          : indent + (dateIndent ? DocumentStyle.dateColumn(width) : 0)) +
      (rule == null ? 0 : 11);

  double startHeight(double height) {
    final paragraph = child;
    if (paragraph is! _FlowParagraph) return height;
    final style = paragraph.text.style!;
    final twoLines = 2 * (style.fontSize! + (style.lineSpacing ?? 0));
    return height < twoLines ? height : twoLines;
  }

  pw.Widget decorate(
    pw.Widget fragment,
    double width, {
    bool continued = false,
  }) => rule == null
      ? pw.Padding(
          padding: pw.EdgeInsets.only(
            left: insetFor(width, continued: continued),
          ),
          child: fragment,
        )
      : pw.CustomPaint(
          painter: (canvas, size) {
            canvas
              ..setFillColor(rule!)
              ..drawRect(0, 0, .7, size.y)
              ..fillPath();
            if (marker && !continued) {
              canvas
                ..drawEllipse(.35, size.y - 5, 2.4, 2.4)
                ..fillPath();
            }
          },
          child: pw.Padding(
            padding: pw.EdgeInsets.only(
              left: insetFor(width, continued: continued),
            ),
            child: fragment,
          ),
        );
}

// Measure a source boundary so the remainder can reflow at a different width.
class _FlowParagraph extends pw.RichText {
  _FlowParagraph(pw.TextSpan text, pw.TextAlign align)
    : super(
        text: text,
        textAlign: align,
        lineSplitter:
            DocumentLinks.canBreak(text.text!, linked: text.annotation != null)
            ? DocumentLinks.breakToken
            : null,
      );

  (_FlowParagraph, _FlowParagraph) split(
    pw.Context context,
    double width,
    double height,
  ) {
    final span = text as pw.TextSpan;
    final value = span.text!;
    final constraints = pw.BoxConstraints.tightFor(width: width);
    _FlowParagraph piece(String value) => _FlowParagraph(
      pw.TextSpan(text: value, style: span.style, annotation: span.annotation),
      textAlign!,
    );
    int runeBoundary(int offset) =>
        (value.codeUnitAt(offset) & 0xfc00) == 0xdc00 ? offset - 1 : offset;
    var low = 0;
    var high = value.length;
    while (low + 1 < high) {
      final mid = (low + high) ~/ 2;
      final candidate = piece(value.substring(0, runeBoundary(mid)));
      candidate.layout(context, constraints);
      if (candidate.box!.height <= height) {
        low = mid;
      } else {
        high = mid;
      }
    }
    var end = runeBoundary(low);
    final boundary = value.lastIndexOf(RegExp(r'\s'), end - 1);
    if (boundary > 0 && end - boundary < 48) end = boundary + 1;
    final tail = piece(value.substring(end))..layout(context, constraints);
    final oneLine = piece('Ag')..layout(context, constraints);
    if (tail.box!.height <= oneLine.box!.height + .1 && end > 0) {
      final previous = value.lastIndexOf(RegExp(r'\s'), end - 2);
      if (previous > 0 && end - previous < 60) end = previous + 1;
    }
    if (end <= 0) throw StateError('Resume paragraph did not advance');
    return (piece(value.substring(0, end)), piece(value.substring(end)));
  }
}
