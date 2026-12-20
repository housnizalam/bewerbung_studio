// ==================================================
// SECTION: Year and Month Model
// ==================================================

final class YearMonth implements Comparable<YearMonth> {
  final int year;
  final int month;

  YearMonth({required this.year, required this.month}) {
    if (year < 1 || year > 9999) {
      throw ArgumentError('Invalid year.');
    }

    if (month < 1 || month > 12) {
      throw ArgumentError('Invalid month.');
    }
  }

  // ==================================================
  // SECTION: JSON Deserialization
  // ==================================================

  factory YearMonth.fromJson(String value) {
    final pattern = RegExp(r'^\d{4}-\d{2}$');

    if (!pattern.hasMatch(value)) {
      throw const FormatException('Invalid year-month format.');
    }

    final parts = value.split('-');

    try {
      return YearMonth(year: int.parse(parts[0]), month: int.parse(parts[1]));
    } on ArgumentError {
      throw const FormatException('Invalid year-month value.');
    }
  }

  // ==================================================
  // SECTION: JSON Serialization
  // ==================================================

  String toJson() {
    final formattedYear = year.toString().padLeft(4, '0');

    final formattedMonth = month.toString().padLeft(2, '0');

    return '$formattedYear-$formattedMonth';
  }

  // ==================================================
  // SECTION: Date Comparison
  // ==================================================

  @override
  int compareTo(YearMonth other) {
    final yearComparison = year.compareTo(other.year);

    if (yearComparison != 0) {
      return yearComparison;
    }

    return month.compareTo(other.month);
  }

  // ==================================================
  // SECTION: Value Equality
  // ==================================================

  @override
  bool operator ==(Object other) {
    return other is YearMonth && other.year == year && other.month == month;
  }

  @override
  int get hashCode => Object.hash(year, month);
}
