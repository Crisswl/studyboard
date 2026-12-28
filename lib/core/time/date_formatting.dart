import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

/// Locale-aware date formatting helpers. The app calls
/// `initializeDateFormatting()` during bootstrap so every locale works offline.
String languageTagOf(BuildContext context) =>
    Localizations.localeOf(context).toLanguageTag();

/// Creating a [DateFormat] resolves locale data and compiles the pattern, so
/// the helpers below reuse one instance per locale and skeleton. Lists and
/// grids format dozens of dates per build and this keeps them allocation-free.
final _dateFormatCache = <String, DateFormat>{};

DateFormat _cachedFormat(
  String key,
  String locale,
  DateFormat Function(String locale) build,
) {
  return _dateFormatCache.putIfAbsent('$locale|$key', () => build(locale));
}

String formatFullDate(BuildContext context, DateTime date) => _cachedFormat(
  'MMMMEEEEd',
  languageTagOf(context),
  DateFormat.MMMMEEEEd,
).format(date);

String formatMediumDate(BuildContext context, DateTime date) => _cachedFormat(
  'yMMMd',
  languageTagOf(context),
  DateFormat.yMMMd,
).format(date);

String formatMonthYear(BuildContext context, DateTime date) => _capitalize(
  _cachedFormat('yMMMM', languageTagOf(context), DateFormat.yMMMM).format(date),
);

String formatDayMonth(BuildContext context, DateTime date) =>
    _cachedFormat('MMMd', languageTagOf(context), DateFormat.MMMd).format(date);

String formatShortWeekday(BuildContext context, DateTime date) => _cachedFormat(
  'E',
  languageTagOf(context),
  DateFormat.E,
).format(date).replaceAll('.', '');

String formatMinutesOfDay(BuildContext context, int minutes) {
  final time = TimeOfDay(hour: minutes ~/ 60, minute: minutes % 60);
  return formatTimeOfDayValue(context, time);
}

String formatTimeOfDayValue(BuildContext context, TimeOfDay time) {
  return MaterialLocalizations.of(context)
      .formatTimeOfDay(time, alwaysUse24HourFormat: true);
}

String weekdayLabel(BuildContext context, int isoWeekday) {
  return formatShortWeekday(context, DateTime(2024, 1, isoWeekday));
}

String weekdayLongLabel(BuildContext context, int isoWeekday) {
  return _cachedFormat(
    'EEEE',
    languageTagOf(context),
    DateFormat.EEEE,
  ).format(DateTime(2024, 1, isoWeekday));
}

String formatNarrowWeekday(BuildContext context, int dateTimeWeekday) {
  // 2024-01-01 was a Monday, so we can build each weekday deterministically.
  final reference = DateTime(2024, 1, 1 + (dateTimeWeekday - 1));
  return _cachedFormat(
    'EEEEE',
    languageTagOf(context),
    (locale) => DateFormat('EEEEE', locale),
  ).format(reference).replaceAll('.', '');
}

String _capitalize(String value) {
  if (value.isEmpty) return value;
  return value[0].toUpperCase() + value.substring(1);
}
