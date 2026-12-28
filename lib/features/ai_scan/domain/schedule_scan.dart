/// A class detected in a timetable image, before it is imported into the
/// schedule.
class ScannedClass {
  const ScannedClass({
    required this.subjectName,
    required this.weekday,
    required this.startMinute,
    required this.endMinute,
    this.room,
    this.teacherName,
  });

  final String subjectName;

  /// ISO-8601 weekday: 1 = Monday, 7 = Sunday.
  final int weekday;

  /// Minutes since midnight.
  final int startMinute;
  final int endMinute;
  final String? room;
  final String? teacherName;
}

enum ScheduleScanErrorKind {
  missingApiKey,
  invalidEndpoint,
  insecureEndpoint,
  imageTooLarge,
  network,
  unauthorized,
  rateLimited,
  server,
  invalidResponse,
}

class ScheduleScanException implements Exception {
  const ScheduleScanException(this.kind, {this.details});

  final ScheduleScanErrorKind kind;
  final String? details;

  @override
  String toString() =>
      'ScheduleScanException($kind${details == null ? '' : ': $details'})';
}
