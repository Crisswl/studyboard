/// A weekly recurring class block inside the schedule.
class ClassBlock {
  const ClassBlock({
    required this.id,
    required this.subjectId,
    required this.weekday,
    required this.startMinute,
    required this.endMinute,
    this.room,
    this.effectiveFrom,
    this.effectiveUntil,
  });

  final String id;
  final String subjectId;

  /// ISO-8601 weekday: 1 = Monday, 7 = Sunday.
  final int weekday;

  /// Minutes since midnight; [endMinute] is exclusive and may be 1440.
  final int startMinute;
  final int endMinute;
  final String? room;
  final DateTime? effectiveFrom;
  final DateTime? effectiveUntil;

  int get durationMinutes => endMinute - startMinute;
}
