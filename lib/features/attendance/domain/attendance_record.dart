enum AttendanceStatus {
  present('present'),
  absent('absent'),
  late('late'),
  excused('excused');

  const AttendanceStatus(this.dbValue);

  final String dbValue;

  static AttendanceStatus fromDb(String value) {
    return AttendanceStatus.values.firstWhere(
      (status) => status.dbValue == value,
      orElse: () => AttendanceStatus.present,
    );
  }
}

/// One attendance mark for a subject on a local calendar date.
class AttendanceRecord {
  const AttendanceRecord({
    required this.id,
    required this.subjectId,
    required this.date,
    required this.status,
    this.note,
  });

  final String id;
  final String subjectId;
  final DateTime date;
  final AttendanceStatus status;
  final String? note;

  bool get countsAsPresent =>
      status == AttendanceStatus.present || status == AttendanceStatus.late;
}
