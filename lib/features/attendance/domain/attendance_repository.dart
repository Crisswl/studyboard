import 'attendance_record.dart';

abstract interface class AttendanceRepository {
  Stream<List<AttendanceRecord>> watchForPeriod(String periodId);

  Future<void> mark({
    required String subjectId,
    required DateTime date,
    required AttendanceStatus status,
    String? note,
  });

  Future<void> clear({required String subjectId, required DateTime date});
}
