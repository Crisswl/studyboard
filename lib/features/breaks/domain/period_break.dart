import '../../../core/time/date_utils.dart';

/// A recess or holiday range inside an academic period. Both dates are
/// inclusive local calendar dates.
class PeriodBreak {
  const PeriodBreak({
    required this.id,
    required this.periodId,
    required this.name,
    required this.startDate,
    required this.endDate,
    this.note,
  });

  final String id;
  final String periodId;
  final String name;
  final DateTime startDate;
  final DateTime endDate;
  final String? note;

  int get dayCount => endDate.difference(startDate).inDays + 1;

  bool contains(DateTime date) {
    final day = dateOnly(date);
    return !day.isBefore(startDate) && !day.isAfter(endDate);
  }
}

/// Returns the first break containing [date], if any.
PeriodBreak? findBreakOn(List<PeriodBreak> breaks, DateTime date) {
  for (final item in breaks) {
    if (item.contains(date)) return item;
  }
  return null;
}
