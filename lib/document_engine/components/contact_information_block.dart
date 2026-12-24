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
    final address = _buildAddress(data);

    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,

      children: [
        if (data.birthDate != null)
          _buildContactItem(
            label: style.label('Geburtsdatum', 'Date of birth'),
            value: DateFormat('dd.MM.yyyy').format(data.birthDate!),
          ),

        if (address.isNotEmpty)
          _buildContactItem(
            label: style.label('Adresse', 'Address'),
            value: address,
          ),

        if (data.phone.trim().isNotEmpty)
          _buildContactItem(
            label: style.label('Telefon', 'Phone'),
            value: data.phone,
          ),

        if (data.email.trim().isNotEmpty)
          _buildContactItem(
            label: style.label('E-Mail', 'Email'),
            value: data.email,
          ),

        if (data.website.trim().isNotEmpty)
          _buildContactItem(
            label: style.label('Webseite', 'Website'),
            value: data.website,
          ),

        if (data.linkedIn.trim().isNotEmpty)
          _buildContactItem(label: 'LinkedIn', value: data.linkedIn),

        if (data.github.trim().isNotEmpty)
          _buildContactItem(label: 'GitHub', value: data.github),
      ],
    );
  }

  // ==================================================
  // SECTION: Contact Item
  // ==================================================

  static pw.Widget _buildContactItem({
    required String label,
    required String value,
  }) {
    return pw.Padding(
      padding: const pw.EdgeInsets.only(bottom: 6),

      child: pw.Row(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.SizedBox(
            width: 88,
            child: pw.Text(label, style: DocumentStyle.detail),
          ),
          pw.Expanded(child: pw.Text(value, style: DocumentStyle.body)),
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
