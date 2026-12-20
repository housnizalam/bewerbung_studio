import '../models/year_month.dart';

// ==================================================
// SECTION: Year Month Display Formatting
// ==================================================

extension YearMonthFormatter on YearMonth {
  String toDisplayString() {
    final formattedMonth = month.toString().padLeft(2, '0');

    final formattedYear = year.toString().padLeft(4, '0');

    return '$formattedMonth/$formattedYear';
  }
}
