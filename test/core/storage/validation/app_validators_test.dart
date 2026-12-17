import 'package:flutter_test/flutter_test.dart';

import 'package:bewerbung_studio/core/validation/app_validators.dart';

// ==================================================
// SECTION: Application Validator Tests
// ==================================================

void main() {
  // SECTION: Email Tests

  test('Accepts valid email addresses', () {
    expect(AppValidators.isValidEmail('max@example.com'), isTrue);
  });

  test('Rejects invalid email addresses', () {
    expect(AppValidators.isValidEmail('max.example.com'), isFalse);
  });

  // SECTION: Phone Tests

  test('Accepts valid phone numbers', () {
    expect(AppValidators.isValidPhone('+49 176 12345678'), isTrue);

    expect(AppValidators.isValidPhone('0176-12345678'), isTrue);
  });

  test('Rejects invalid phone numbers', () {
    expect(AppValidators.isValidPhone('123abc456'), isFalse);

    expect(AppValidators.isValidPhone('---'), isFalse);
  });

  // SECTION: URL Tests

  test('Accepts URLs with a protocol', () {
    expect(AppValidators.isValidUrl('https://github.com/max'), isTrue);
  });

  test('Accepts URLs without a protocol', () {
    expect(AppValidators.isValidUrl('github.com/max'), isTrue);
  });

  test('Rejects invalid URLs', () {
    expect(AppValidators.isValidUrl('not a website'), isFalse);

    expect(AppValidators.isValidUrl('ftp://example.com'), isFalse);
  });

  // SECTION: Optional Fields Test

  test('Allows empty optional fields', () {
    expect(AppValidators.isValidEmail(''), isTrue);
    expect(AppValidators.isValidPhone(''), isTrue);
    expect(AppValidators.isValidUrl(''), isTrue);
  });
}
