import 'package:pdf/widgets.dart' as pw;

import '../../features/personal_data/models/personal_data.dart';
import 'document_links.dart';
import '../theme/document_style.dart';

bool hasCoverContacts(PersonalData person) => [
  person.street,
  person.postalCode,
  person.city,
  person.country,
  person.phone,
  person.email,
  person.website,
  person.linkedIn,
  person.github,
].any((value) => value.trim().isNotEmpty);

// SECTION: Contact layout shared by generated covers
pw.Widget coverContacts(
  PersonalData person, {
  required pw.TextStyle style,
  bool inline = false,
  DocumentStyle documentStyle = const DocumentStyle(),
  bool centered = false,
}) {
  final city = [
    person.postalCode,
    person.city,
    person.country,
  ].map((value) => value.trim()).where((value) => value.isNotEmpty).join(' ');
  final address = [
    person.street.trim(),
    city,
  ].where((value) => value.isNotEmpty).join(', ');
  final personal = [
    (address, null),
    (person.email.trim(), DocumentLinks.email(person.email)),
    (person.phone.trim(), null),
  ].where((item) => item.$1.isNotEmpty);
  final online = [
    if (person.website.trim().isNotEmpty)
      (
        DocumentLinks.web(person.website) == null
            ? person.website.trim()
            : documentStyle.label('Webseite', 'Website'),
        DocumentLinks.web(person.website),
      ),
    if (person.linkedIn.trim().isNotEmpty)
      (
        DocumentLinks.web(person.linkedIn) == null
            ? person.linkedIn.trim()
            : 'LinkedIn',
        DocumentLinks.web(person.linkedIn),
      ),
    if (person.github.trim().isNotEmpty)
      (
        DocumentLinks.web(person.github) == null
            ? person.github.trim()
            : 'GitHub',
        DocumentLinks.web(person.github),
      ),
  ].where((item) => item.$1.isNotEmpty);
  final align = centered ? pw.TextAlign.center : pw.TextAlign.left;

  return pw.LayoutBuilder(
    builder: (context, constraints) {
      final width = constraints!.maxWidth;
      final readable = style.copyWith(
        fontSize: (style.fontSize ?? 11).clamp(11, 13).toDouble(),
      );
      pw.Text text(String value) =>
          pw.Text(value, style: readable, textAlign: align);
      bool fits(String value) {
        final item = text(value)..layout(context, const pw.BoxConstraints());
        return item.box!.width <= width;
      }

      String emailLines(String value) {
        if (fits(value)) return value;
        // Use whole address width first. For oversized addresses, break near a
        // delimiter when possible and leave a meaningful suffix on the next line.
        final lines = <String>[];
        while (value.isNotEmpty && !fits(value)) {
          final runes = value.runes.toList();
          var low = 1;
          var high = runes.length;
          while (low + 1 < high) {
            final middle = (low + high) ~/ 2;
            if (fits(String.fromCharCodes(runes.take(middle)))) {
              low = middle;
            } else {
              high = middle;
            }
          }
          final balanced = runes.length - low < 8 ? runes.length ~/ 2 : low;
          var cut = balanced;
          for (var index = balanced - 1; index > balanced * .62; index--) {
            if ('@._+-/'.runes.contains(runes[index])) {
              cut = index + 1;
              break;
            }
          }
          lines.add(String.fromCharCodes(runes.take(cut)));
          value = String.fromCharCodes(runes.skip(cut));
        }
        return [...lines, value].join('\n');
      }

      pw.Widget group(Iterable<(String, pw.AnnotationUrl?)> items) {
        final children = [
          for (final (value, link) in items)
            DocumentLinks.text(
              emailLines(value),
              readable,
              link: link,
              align: align,
            ),
        ];
        return inline
            ? pw.Wrap(
                spacing: 16,
                runSpacing: 4,
                alignment: centered
                    ? pw.WrapAlignment.center
                    : pw.WrapAlignment.start,
                children: children,
              )
            : pw.Column(
                crossAxisAlignment: centered
                    ? pw.CrossAxisAlignment.center
                    : pw.CrossAxisAlignment.start,
                mainAxisSize: pw.MainAxisSize.min,
                children: [
                  for (final (index, child) in children.indexed) ...[
                    if (index != 0) pw.SizedBox(height: 4),
                    child,
                  ],
                ],
              );
      }

      return pw.Column(
        crossAxisAlignment: centered
            ? pw.CrossAxisAlignment.center
            : pw.CrossAxisAlignment.start,
        mainAxisSize: pw.MainAxisSize.min,
        children: [
          if (personal.isNotEmpty) group(personal),
          if (personal.isNotEmpty && online.isNotEmpty) pw.SizedBox(height: 8),
          if (online.isNotEmpty) group(online),
        ],
      );
    },
  );
}
