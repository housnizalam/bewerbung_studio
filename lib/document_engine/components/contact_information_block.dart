import '../theme/document_style.dart';

import 'package:intl/intl.dart';
import 'package:pdf/widgets.dart' as pw;

import '../../features/personal_data/models/personal_data.dart';

// ==================================================
// SECTION: PDF Contact Information Block
// ==================================================

abstract final class ContactInformationBlock {
  // ==================================================
  // SECTION: Contact Information Layout
  // ==================================================

  static pw.Widget build({
    DocumentStyle style = const DocumentStyle(),
    required PersonalData data,
  }) {
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        for (final (label, value) in fields(data, style))
          _buildContactItem(label: label, value: value, style: style),
      ],
    );
  }

  static Iterable<(String, String)> fields(
    PersonalData data,
    DocumentStyle style,
  ) => [
    if (data.birthDate != null)
      (
        style.label('Geburtsdatum', 'Date of birth'),
        DateFormat('dd.MM.yyyy').format(data.birthDate!),
      ),
    (style.label('Adresse', 'Address'), _buildAddress(data)),
    (style.label('Telefon', 'Phone'), data.phone),
    (style.label('E-Mail', 'Email'), data.email),
    (style.label('Webseite', 'Website'), data.website),
    ('LinkedIn', data.linkedIn),
    ('GitHub', data.github),
  ].where((field) => field.$2.trim().isNotEmpty);

  // ==================================================
  // SECTION: Contact Item
  // ==================================================

  static pw.Widget _buildContactItem({
    required String label,
    required String value,
    required DocumentStyle style,
  }) {
    return pw.Padding(
      padding: const pw.EdgeInsets.only(bottom: 6),

      child: pw.Row(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.SizedBox(width: 88, child: pw.Text(label, style: style.metadata)),
          pw.Expanded(child: pw.Text(value, style: style.prose)),
        ],
      ),
    );
  }

  // ==================================================
  // SECTION: Address Formatting
  // ==================================================

  static String _buildAddress(PersonalData data) {
    final cityLine = [
      data.postalCode.trim(),
      data.city.trim(),
    ].where((value) => value.isNotEmpty).join(' ');

    final locationLine = [
      cityLine,
      data.country.trim(),
    ].where((value) => value.isNotEmpty).join(', ');

    return [
      data.street.trim(),
      locationLine,
    ].where((value) => value.isNotEmpty).join('\n');
  }
}
