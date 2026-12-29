import '../theme/document_style.dart';
import 'document_links.dart';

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
        for (final (label, value, link) in fields(data, style))
          _buildContactItem(
            label: label,
            value: value,
            style: style,
            link: link,
          ),
      ],
    );
  }

  static Iterable<(String, String, pw.AnnotationUrl?)> fields(
    PersonalData data,
    DocumentStyle style,
  ) => [
    if (data.birthDate != null)
      (
        style.label('Geburtsdatum', 'Date of birth'),
        DateFormat('dd.MM.yyyy').format(data.birthDate!),
        null,
      ),
    (style.label('Adresse', 'Address'), _buildAddress(data), null),
    (style.label('Telefon', 'Phone'), data.phone, null),
    (
      style.label('E-Mail', 'Email'),
      data.email,
      DocumentLinks.email(data.email),
    ),
    (
      style.label('Webseite', 'Website'),
      data.website,
      DocumentLinks.web(data.website),
    ),
    ('LinkedIn', _displayUrl(data.linkedIn), DocumentLinks.web(data.linkedIn)),
    ('GitHub', _displayUrl(data.github), DocumentLinks.web(data.github)),
  ].where((field) => field.$2.trim().isNotEmpty);

  // ==================================================
  // SECTION: Contact Item
  // ==================================================

  static pw.Widget _buildContactItem({
    required String label,
    required String value,
    required pw.AnnotationUrl? link,
    required DocumentStyle style,
  }) {
    return pw.Padding(
      padding: const pw.EdgeInsets.only(bottom: 6),

      child: pw.Row(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.SizedBox(width: 88, child: pw.Text(label, style: style.metadata)),
          pw.Expanded(
            child: DocumentLinks.text(value, style.prose, link: link),
          ),
        ],
      ),
    );
  }

  // ==================================================
  // SECTION: Address Formatting
  // ==================================================

  static String _displayUrl(String value) {
    final text = value.trim();
    if (text.length <= 44 || DocumentLinks.web(text) == null) return value;
    return Uri.parse(text.contains('://') ? text : 'https://$text').host;
  }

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
