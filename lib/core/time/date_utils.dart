/// Returns the calendar date without a time component.
DateTime dateOnly(DateTime date) => DateTime(date.year, date.month, date.day);

/// Formats a calendar date as `YYYY-MM-DD`.
String toIsoDate(DateTime date) {
  final year = date.year.toString().padLeft(4, '0');
  final month = date.month.toString().padLeft(2, '0');
  final day = date.day.toString().padLeft(2, '0');
  return '$year-$month-$day';
}

/// Parses a `YYYY-MM-DD` calendar date as local midnight.
DateTime parseIsoDate(String value) {
  final parts = value.split('-');
  return DateTime(
    int.parse(parts[0]),
    int.parse(parts[1]),
    int.parse(parts[2]),
  );
}

DateTime? parseIsoDateOrNull(String? value) =>
    value == null ? null : parseIsoDate(value);
