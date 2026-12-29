String applicationFilename({
  required String language,
  required String applicant,
  required String company,
}) {
  final prefix = language == 'de' ? 'Bewerbung' : 'Application';
  String clean(String value) => value
      .replaceAll(RegExp(r'[<>:"/\\|?*\x00-\x1f]'), ' ')
      .trim()
      .replaceAll(RegExp(r'[\s_]+'), '_')
      .replaceAll(RegExp(r'^[._]+|[._]+$'), '');
  // The localized prefix also prevents reserved Windows device names.
  final pieces = [
    prefix,
    if (clean(applicant).isNotEmpty) clean(applicant),
    if (clean(company).isNotEmpty) clean(company),
  ];
  final stem = String.fromCharCodes(pieces.join('_').runes.take(100))
      .replaceAll(RegExp(r'[._]+$'), '');
  return '$stem.pdf';
}
