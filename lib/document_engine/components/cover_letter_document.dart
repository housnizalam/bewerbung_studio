import '../theme/document_style.dart';

import 'dart:math' as math;
import 'dart:typed_data';

import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../theme/document_theme.dart';

// SECTION: A4 letter and final signing area
abstract final class CoverLetterDocument {
  static const margin = DocumentStyle.margin;
  static const maxSignatureWidth = 150.0;
  static const maxSignatureHeight = 60.0;
  static final _height = PdfPageFormat.a4.height - margin.vertical;
  static final _constraints = pw.BoxConstraints(
    maxWidth: PdfPageFormat.a4.width - margin.horizontal,
  );

  static int add(
    pw.Document document,
    pw.ThemeData theme, {
    pw.PageTheme? pageTheme,
    PdfColor? textColor,
    required String text,
    required String name,
    Uint8List? signature,
  }) {
    if (text.trim().isEmpty) return 0;
    final before = document.document.pdfPageList.pages.length;
    document.addPage(
      pw.MultiPage(
        pageTheme:
            pageTheme ??
            pw.PageTheme(
              pageFormat: PdfPageFormat.a4,
              margin: margin,
              theme: theme,
            ),
        maxPages: 30 + text.length ~/ 500,
        build: (context) => fit(
          context,
          text: text,
          name: name,
          signature: signature,
          textColor: textColor,
        ).children,
      ),
    );
    return document.document.pdfPageList.pages.length - before;
  }

  static Future<bool> fits({
    required String text,
    required String name,
    Uint8List? signature,
  }) async {
    if (text.trim().isEmpty) return true;
    final context = pw.Context(document: pw.Document().document)
        .inheritFromAll([await DocumentTheme.create()]);
    return fit(
      context,
      text: text,
      name: name,
      signature: signature,
    ).singlePage;
  }

  // SECTION: Measure with the same theme, wrapping and spacing used for output
  static ({double size, List<pw.Widget> children, bool singlePage}) fit(
    pw.Context context, {
    required String text,
    required String name,
    Uint8List? signature,
    PdfColor? textColor,
  }) {
    final lines = text
        .trimRight()
        .replaceAll('\r\n', '\n')
        .replaceAll('\r', '\n')
        .split('\n');
    final image = signature == null ? null : pw.MemoryImage(signature);
    final scale = image == null
        ? 0.0
        : math.min(
            maxSignatureWidth / image.width!,
            maxSignatureHeight / image.height!,
          );
    double height(pw.Widget widget) {
      widget.layout(context, _constraints);
      return widget.box!.height;
    }

    _Layout measure(double size) {
      final style = pw.TextStyle(
        fontSize: size,
        lineSpacing: size * 0.25,
        color: textColor,
      );
      final signing = <pw.Widget>[
        if (image != null || name.trim().isNotEmpty) pw.SizedBox(height: 16),
        if (image != null)
          pw.Image(
            image,
            width: image.width! * scale,
            height: image.height! * scale,
            fit: pw.BoxFit.contain,
          ),
        if (image != null && name.trim().isNotEmpty) pw.SizedBox(height: 6),
        if (name.trim().isNotEmpty) pw.Text(name.trim(), style: style),
      ];
      final reserved = signing.fold<double>(
        0,
        (sum, item) => sum + height(item),
      );
      final body = <pw.Widget>[
        for (final line in lines)
          if (line.trim().isEmpty)
            pw.SizedBox(height: size * 1.25)
          else
            pw.Text(line, style: style, overflow: pw.TextOverflow.span),
      ];
      final heights = body.map(height).toList();
      return _Layout(size, style, body, heights, signing, _height - reserved);
    }

    var layout = measure(DocumentTheme.letterDefaultFont);
    if (!layout.fits) {
      while (!layout.fits && layout.size > DocumentTheme.letterMinFont) {
        layout = measure(
          math.max(
            DocumentTheme.letterMinFont,
            layout.size - DocumentTheme.letterFontStep,
          ),
        );
      }
    } else {
      while (layout.occupancy < DocumentTheme.letterTargetOccupancy &&
          layout.size < DocumentTheme.letterMaxFont) {
        final larger = measure(
          math.min(
            DocumentTheme.letterMaxFont,
            layout.size + DocumentTheme.letterFontStep,
          ),
        );
        if (!larger.fits) break;
        layout = larger;
      }
    }

    final children = layout.body;
    if (layout.signing.isNotEmpty) {
      if (!layout.fits) {
        // Let long paragraphs flow, but reserve the closing lines together
        // with the signature instead of moving a whole paragraph.
        var start = children.length - 1;
        var closing = layout.heights.last;
        if (closing > layout.size * 5) {
          final line = lines.last;
          final cut = _tailBoundary(line, layout.style, closing, height);
          if (cut > 0) {
            children[start] = pw.Text(
              line.substring(0, cut),
              style: layout.style,
              overflow: pw.TextOverflow.span,
            );
            children.add(
              pw.Text(
                line.substring(cut),
                style: layout.style,
                overflow: pw.TextOverflow.span,
              ),
            );
            start++;
            closing = height(children.last);
            final spacing = layout.style.lineSpacing!;
            children.insert(start, pw.SizedBox(height: spacing));
            closing += spacing;
          }
        } else {
          // Include adjacent short closing lines when space permits.
          while (start > 0 &&
              closing + layout.heights[start - 1] <= layout.size * 5) {
            closing += layout.heights[--start];
          }
        }
        final required = closing + (_height - layout.available);
        if (required <= _height) {
          children.insert(start, pw.NewPage(freeSpace: required));
        }
      }
      children.addAll([pw.Spacer(), ...layout.signing]);
    }
    return (size: layout.size, children: children, singlePage: layout.fits);
  }

  // Find the last word boundary that leaves two wrapped lines for signing.
  static int _tailBoundary(
    String text,
    pw.TextStyle style,
    double fullHeight,
    double Function(pw.Widget) height,
  ) {
    final target =
        fullHeight -
        2 * (height(pw.Text('Ag', style: style)) + style.lineSpacing!);
    final breaks = RegExp(r'\s+').allMatches(text).map((m) => m.start).toList();
    int search(int count, int Function(int) offset) {
      var low = 0, high = count;
      while (low < high) {
        final mid = (low + high) ~/ 2;
        final prefix = text.substring(0, offset(mid));
        if (height(pw.Text(prefix, style: style)) <= target + 0.01) {
          low = mid + 1;
        } else {
          high = mid;
        }
      }
      return low == 0 ? 0 : offset(low - 1);
    }

    final word = search(breaks.length, (i) => breaks[i]);
    if (word > 0 &&
        height(pw.Text(text.substring(word).trimLeft(), style: style)) <
            style.fontSize! * 6) {
      return word + 1;
    }
    // A long unbroken token may itself span multiple sheets.
    final runes = text.runes.iterator;
    final offsets = <int>[];
    while (runes.moveNext()) {
      offsets.add(runes.rawIndex);
    }
    return search(offsets.length, (i) => offsets[i]);
  }
}

class _Layout {
  final double size, available;
  final pw.TextStyle style;
  final List<pw.Widget> body, signing;
  final List<double> heights;
  _Layout(
    this.size,
    this.style,
    this.body,
    this.heights,
    this.signing,
    this.available,
  );
  double get occupancy =>
      heights.fold<double>(0, (total, h) => total + h) / available;
  bool get fits => available > 0 && occupancy <= 1;
}
