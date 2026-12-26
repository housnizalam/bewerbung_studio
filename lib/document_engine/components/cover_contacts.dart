import 'package:pdf/widgets.dart' as pw;

import '../../features/personal_data/models/personal_data.dart';

// SECTION: Contact layout shared by generated covers
pw.Widget coverContacts(
  PersonalData person, {
  required pw.TextStyle style,
  bool inline = false,
  bool centered = false,
}) {
  final city = [
    person.postalCode,
    person.city,
    person.country,
  ].map((value) => value.trim()).where((value) => value.isNotEmpty).join(' ');
  final values = [
    (city, false),
    (person.email.trim(), true),
    (person.phone.trim(), false),
    (person.website.trim(), false),
  ].where((item) => item.$1.isNotEmpty);
  final align = centered ? pw.TextAlign.center : pw.TextAlign.left;

  return pw.LayoutBuilder(
    builder: (context, constraints) {
      final width = constraints!.maxWidth;
      pw.Text text(String value) =>
          pw.Text(value, style: style, textAlign: align);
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
            if ('@._+-'.runes.contains(runes[index])) {
              cut = index + 1;
              break;
            }
          }
          lines.add(String.fromCharCodes(runes.take(cut)));
          value = String.fromCharCodes(runes.skip(cut));
        }
        return [...lines, value].join('\n');
      }

      final children = [
        for (final (value, email) in values)
          text(email ? emailLines(value) : value),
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
    },
  );
}
