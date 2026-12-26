import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

// SECTION: Measured flow for a resume column
class ResumeFlow {
  ResumeFlow(this.groups);

  final List<ResumeGroup> groups;
  int _group = 0;
  int _part = 0;
  _FlowParagraph? _continuation;

  bool get done => _group == groups.length;

  List<pw.Widget> takePage(pw.Context context, double width, double capacity) {
    final children = <pw.Widget>[];
    var remaining = capacity;
    while (!done) {
      final group = groups[_group];
      final part = group.parts[_part];
      final child = _continuation ?? part.child;
      final gap = children.isEmpty ? 0.0 : (_part == 0 ? group.gap : part.gap);
      final available = remaining - gap;
      if (available <= 0) break;

      double measure(ResumePart part, pw.Widget child) {
        child.layout(
          context,
          pw.BoxConstraints.tightFor(width: width - part.inset),
        );
        return child.box!.height;
      }

      final height = measure(part, child);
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
          width - part.inset,
          available,
        );
        _continuation = tail;
        fragment = head;
        used = measure(part, head);
      } else {
        _continuation = null;
        if (++_part == group.parts.length) {
          _part = 0;
          _group++;
        }
      }
      if (gap > 0) children.add(pw.SizedBox(height: gap));
      children.add(part.decorate(fragment));
      remaining -= gap + used;
      if (_continuation != null) break;
    }
    return children;
  }
}

class ResumeGroup {
  const ResumeGroup(this.parts, {this.gap = 0});

  final List<ResumePart> parts;
  final double gap;
}

class ResumePart {
  const ResumePart(
    this.child, {
    this.gap = 0,
    this.keepWithNext = false,
    this.rule,
    this.indent = 0,
    this.marker = false,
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
    this.marker = false,
  }) : child = _FlowParagraph(
         pw.TextSpan(
           text: value.replaceAll('\r\n', '\n').replaceAll('\r', '\n'),
           style: style,
           annotation: link,
         ),
         align,
       );

  final pw.Widget child;
  final double gap;
  final bool keepWithNext;
  final PdfColor? rule;
  final double indent;
  final bool marker;

  double get inset => indent + (rule == null ? 0 : 11);

  double startHeight(double height) {
    final paragraph = child;
    if (paragraph is! _FlowParagraph) return height;
    final style = paragraph.text.style!;
    final twoLines = 2 * (style.fontSize! + (style.lineSpacing ?? 0));
    return height < twoLines ? height : twoLines;
  }

  pw.Widget decorate(pw.Widget fragment) => rule == null
      ? pw.Padding(
          padding: pw.EdgeInsets.only(left: indent),
          child: fragment,
        )
      : pw.CustomPaint(
          painter: (canvas, size) {
            canvas
              ..setFillColor(rule!)
              ..drawRect(0, 0, .7, size.y)
              ..fillPath();
            if (marker) {
              canvas
                ..drawEllipse(.35, size.y - 5, 2.4, 2.4)
                ..fillPath();
            }
          },
          child: pw.Padding(
            padding: pw.EdgeInsets.only(left: inset),
            child: fragment,
          ),
        );
}

// Measure a source boundary so the remainder can reflow at a different width.
class _FlowParagraph extends pw.RichText {
  _FlowParagraph(pw.TextSpan text, pw.TextAlign align)
    : super(text: text, textAlign: align);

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
    if (end <= 0) throw StateError('Resume paragraph did not advance');
    return (piece(value.substring(0, end)), piece(value.substring(end)));
  }
}
