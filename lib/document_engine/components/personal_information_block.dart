import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../../features/personal_data/models/personal_data.dart';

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
