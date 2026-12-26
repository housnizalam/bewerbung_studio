import '../theme/document_style.dart';

import 'package:pdf/widgets.dart' as pw;

import '../../features/personal_data/models/personal_data.dart';
import 'contact_information_block.dart';

// ==================================================
// SECTION: PDF Personal Information Block
// ==================================================

abstract final class PersonalInformationBlock {
  static pw.Widget build({
    DocumentStyle style = const DocumentStyle(),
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
                pw.Text(data.fullName, style: style.title(24)),

              if (data.fullName.isNotEmpty && data.jobTitle.isNotEmpty)
                pw.SizedBox(height: DocumentStyle.bodyGap),

              if (data.jobTitle.isNotEmpty)
                pw.Text(
                  data.jobTitle,
                  style: style.bodyStyle(
                    const pw.TextStyle(
                      fontSize: 16,
                      color: DocumentStyle.muted,
                    ),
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

                ContactInformationBlock.build(data: data, style: style),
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
