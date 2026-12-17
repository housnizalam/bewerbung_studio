import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../../features/personal_data/models/personal_data.dart';
import 'contact_information_block.dart';

// ==================================================
// SECTION: PDF Personal Information Block
// ==================================================

abstract final class PersonalInformationBlock {
  static pw.Widget build({
    required PersonalData data,
    pw.ImageProvider? photo,
  }) {
    return pw.Row(
      crossAxisAlignment: pw.CrossAxisAlignment.start,

      children: [
        // ==================================================
        // SECTION: Personal Information
        // ==================================================

        pw.Expanded(
          child: pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,

            children: [
              if (data.fullName.isNotEmpty)
                pw.Text(
                  data.fullName,
                  style: pw.TextStyle(
                    fontSize: 24,
                    fontWeight: pw.FontWeight.bold,
                  ),
                ),

              if (data.fullName.isNotEmpty && data.jobTitle.isNotEmpty)
                pw.SizedBox(height: 8),

              if (data.jobTitle.isNotEmpty)
                pw.Text(
                  data.jobTitle,
                  style: const pw.TextStyle(
                    fontSize: 16,
                    color: PdfColors.grey700,
                  ),
                ),

              // SECTION: Contact Information
              if (data.birthDate != null ||
                  [
                    data.street,
                    data.postalCode,
                    data.city,
                    data.country,
                    data.phone,
                    data.email,
                    data.website,
                    data.linkedIn,
                    data.github,
                  ].any((value) => value.trim().isNotEmpty)) ...[
                pw.SizedBox(height: 16),

                ContactInformationBlock.build(data: data),
              ],
            ],
          ),
        ),

        // ==================================================
        // SECTION: Optional Profile Photo
        // ==================================================
        if (photo != null) ...[
          pw.SizedBox(width: 20),

          pw.Image(photo, width: 110, height: 140, fit: pw.BoxFit.contain),
        ],
      ],
    );
  }
}
