import 'package:bewerbung_studio/features/pdf_export/services/export_filename.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('uses localized prefixes and available saved names', () {
    expect(
      applicationFilename(
        language: 'de',
        applicant: 'Example Person',
        company: 'Sample Lab',
      ),
      'Bewerbung_Example_Person_Sample_Lab.pdf',
    );
    expect(
      applicationFilename(language: 'en', applicant: '', company: ''),
      'Application.pdf',
    );
  });

  test('cleans Windows filename characters and bounds the name length', () {
    expect(
      applicationFilename(
        language: 'de',
        applicant: 'CON',
        company: ' .<>:/*? . ',
      ),
      'Bewerbung_CON.pdf',
    );
    final longName = applicationFilename(
      language: 'en',
      applicant: 'Ä' * 210,
      company: '',
    );
    expect(longName.length, lessThanOrEqualTo(104));
    expect(longName, endsWith('.pdf'));
  });
}
