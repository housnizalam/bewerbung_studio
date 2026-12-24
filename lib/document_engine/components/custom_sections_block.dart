import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../../features/custom_sections/models/custom_section.dart';

// SECTION: Additional information
abstract final class CustomSectionsBlock {
  static const _bodyStyle = pw.TextStyle(
    fontSize: 11,
    lineSpacing: 4,
    color: PdfColors.grey800,
  );

  static List<pw.Widget> build({
    required List<CustomSection> sections,
    String languageCode = 'de',
    pw.EdgeInsets? margin,
    pw.Widget Function(pw.Context)? header,
    pw.Widget Function(pw.Context)? footer,
  }) {
    final result = <pw.Widget>[];
    for (final section in sections.where((item) => item.isActive)) {
      final first = result.isEmpty;
      final headings = [
        if (first) ...[
          pw.Text(
            languageCode == 'en' ? 'Additional Information' : 'Weitere Angaben',
            style: pw.TextStyle(fontSize: 18, fontWeight: pw.FontWeight.bold),
          ),
          pw.SizedBox(height: 16),
        ],
        pw.Text(
          section.title,
          style: pw.TextStyle(
            fontSize: 14,
            fontWeight: pw.FontWeight.bold,
            color: PdfColors.blue800,
          ),
          overflow: pw.TextOverflow.span,
        ),
      ];
      final lines = section.text
          .trimRight()
          .replaceAll('\r\n', '\n')
          .replaceAll('\r', '\n');
      final body = <pw.Widget>[
        if (lines.isNotEmpty) ...[
          pw.SizedBox(height: 8),
          for (final line in lines.split('\n'))
            if (line.trim().isEmpty)
              pw.SizedBox(height: 15)
            else
              pw.Text(line, overflow: pw.TextOverflow.span, style: _bodyStyle),
        ],
      ];
      final guard = _SectionBreak();
      result.addAll([
        // MultiPage supplies the real page, font theme and usable width here.
        pw.LayoutBuilder(
          builder: (context, constraints) {
            if (!guard.measured) {
              double height(pw.Widget widget) {
                widget.layout(context, constraints!);
                return widget.box!.height;
              }

              final format = context.page.pageFormat;
              final capacity =
                  (margin == null
                      ? format.availableHeight
                      : format.height - margin.vertical) -
                  (header == null ? 0 : height(header(context))) -
                  (footer == null ? 0 : height(footer(context)));
              final headingHeight = headings
                  .map(height)
                  .reduce((a, b) => a + b);
              var total = headingHeight;
              var minimum = headingHeight;
              var started = false;
              for (final part in body) {
                final size = height(part);
                total += size;
                if (!started) {
                  if (part is pw.Text) {
                    minimum += height(
                      pw.Text(
                        part.text.toPlainText(),
                        style: _bodyStyle,
                        maxLines: 1,
                      ),
                    );
                    started = true;
                  } else {
                    minimum += size;
                  }
                }
                if (total > capacity) break;
              }
              guard.measure(capacity, total, minimum);
            }
            return pw.SizedBox(height: 0);
          },
        ),
        guard,
        ...headings,
        ...body,
      ]);
    }
    return result;
  }
}

// SECTION: Compare measured content with MultiPage's remaining body space.
// The break itself supplies inter-section spacing only on an occupied page.
class _SectionBreak extends pw.NewPage {
  late double _capacity;
  late double _required;
  bool measured = false;
  double _spacing = 0;

  void measure(double capacity, double total, double minimum) {
    _capacity = capacity;
    _required = total <= capacity ? total : minimum;
    measured = true;
  }

  @override
  bool newPageNeeded(double availableSpace) {
    if (availableSpace >= _capacity - 0.0001) return false;
    if (availableSpace < _required + 24) return true;
    _spacing = 24;
    return false;
  }

  @override
  void layout(
    pw.Context context,
    pw.BoxConstraints constraints, {
    bool parentUsesSize = false,
  }) {
    box = PdfRect(0, 0, 0, _spacing);
  }
}
