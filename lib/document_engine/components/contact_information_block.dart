import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../../features/personal_data/models/personal_data.dart';

// ==================================================
// SECTION: PDF Contact Information Block
// ==================================================

abstract final class ContactInformationBlock {
  // ==================================================
  // SECTION: Contact Information Layout
  // ==================================================

  static pw.Widget build({required PersonalData data}) {
    final address = _buildAddress(data);

    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,

      children: [
        if (data.birthDate != null)
          _buildContactItem(
            label: 'Geburtsdatum',
            value: DateFormat('dd.MM.yyyy').format(data.birthDate!),
          ),

        if (address.isNotEmpty)
          _buildContactItem(label: 'Adresse', value: address),

        if (data.phone.trim().isNotEmpty)
          _buildContactItem(label: 'Telefon', value: data.phone),

        if (data.email.trim().isNotEmpty)
          _buildContactItem(label: 'E-Mail', value: data.email),

        if (data.website.trim().isNotEmpty)
          _buildContactItem(label: 'Webseite', value: data.website),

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

      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,

        children: [
          pw.Text(
            label,
            style: const pw.TextStyle(fontSize: 9, color: PdfColors.grey700),
          ),

          pw.SizedBox(height: 2),

          pw.Text(value, style: const pw.TextStyle(fontSize: 11)),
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
