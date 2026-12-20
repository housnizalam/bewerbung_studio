import 'package:flutter_test/flutter_test.dart';

import 'package:bewerbung_studio/shared/models/year_month.dart';

// ==================================================
// SECTION: Year Month Tests
// ==================================================

void main() {
  // ==================================================
  // SECTION: Model Creation
  // ==================================================

  test('Creates a valid year and month', () {
    final date = YearMonth(year: 2025, month: 3);

    expect(date.year, 2025);
    expect(date.month, 3);
  });

  // ==================================================
  // SECTION: JSON Serialization
  // ==================================================

  test('Serializes year and month correctly', () {
    final date = YearMonth(year: 2025, month: 3);

    expect(date.toJson(), '2025-03');
  });

  // ==================================================
  // SECTION: JSON Deserialization
  // ==================================================

  test('Restores year and month from JSON', () {
    final date = YearMonth.fromJson('2025-03');

    expect(date.year, 2025);
    expect(date.month, 3);
  });

  // ==================================================
  // SECTION: Invalid Month
  // ==================================================

  test('Rejects invalid months', () {
    expect(() => YearMonth(year: 2025, month: 0), throwsArgumentError);

    expect(() => YearMonth(year: 2025, month: 13), throwsArgumentError);
  });

  // ==================================================
  // SECTION: Invalid Year
  // ==================================================

  test('Rejects invalid years', () {
    expect(() => YearMonth(year: 0, month: 3), throwsArgumentError);

    expect(() => YearMonth(year: 10000, month: 3), throwsArgumentError);
  });

  // ==================================================
  // SECTION: Invalid JSON
  // ==================================================

  test('Rejects invalid serialized values', () {
    for (final value in [
      '2025-13',
      '2025-00',
      '0000-03',
      '2025-3',
      'invalid',
    ]) {
      expect(() => YearMonth.fromJson(value), throwsA(isA<FormatException>()));
    }
  });

  // ==================================================
  // SECTION: Year Comparison
  // ==================================================

  test('Compares dates across different years', () {
    final first = YearMonth(year: 2024, month: 12);
    final second = YearMonth(year: 2025, month: 1);

    expect(first.compareTo(second), lessThan(0));
    expect(second.compareTo(first), greaterThan(0));
  });

  // ==================================================
  // SECTION: Month Comparison
  // ==================================================

  test('Compares months within the same year', () {
    final first = YearMonth(year: 2025, month: 3);
    final second = YearMonth(year: 2025, month: 6);

    expect(first.compareTo(second), lessThan(0));
  });

  // ==================================================
  // SECTION: Value Equality
  // ==================================================

  test('Equal dates share the same value and hash code', () {
    final first = YearMonth(year: 2025, month: 3);
    final second = YearMonth(year: 2025, month: 3);
    final third = YearMonth(year: 2025, month: 4);

    expect(first, equals(second));
    expect(first.hashCode, second.hashCode);
    expect(first.compareTo(second), 0);
    expect(first, isNot(third));
  });
}
