// ==================================================
// SECTION: Application Validators
// ==================================================

abstract final class AppValidators {
  // ==================================================
  // SECTION: Email Validation
  // ==================================================

  static bool isValidEmail(String? value) {
    final text = value?.trim() ?? '';

    if (text.isEmpty) return true;

    final pattern = RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$');

    return pattern.hasMatch(text);
  }

  // ==================================================
  // SECTION: Phone Validation
  // ==================================================

  static bool isValidPhone(String? value) {
    final text = value?.trim() ?? '';

    if (text.isEmpty) return true;

    final pattern = RegExp(r'^\+?[0-9\s()/.-]+$');

    return pattern.hasMatch(text) && RegExp(r'[0-9]').hasMatch(text);
  }

  // ==================================================
  // SECTION: Website Validation
  // ==================================================

  static bool isValidUrl(String? value) {
    final text = value?.trim() ?? '';

    if (text.isEmpty) return true;

    final normalizedUrl = text.contains('://') ? text : 'https://$text';

    final uri = Uri.tryParse(normalizedUrl);

    return uri != null &&
        (uri.scheme == 'http' || uri.scheme == 'https') &&
        uri.host.contains('.') &&
        !uri.host.startsWith('.') &&
        !uri.host.endsWith('.') &&
        !RegExp(r'\s').hasMatch(text);
  }
}
