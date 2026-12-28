import 'assessment.dart';

enum AssessmentValidationError {
  emptyTitle,
  titleTooLong,
  subjectMissing,
  invalidGrade,
}

class AssessmentValidationException implements Exception {
  const AssessmentValidationException(this.error);

  final AssessmentValidationError error;

  @override
  String toString() => 'AssessmentValidationException($error)';
}

abstract interface class AssessmentRepository {
  Stream<List<Assessment>> watchForPeriod(String periodId);

  Future<List<Assessment>> getForPeriod(String periodId);

  Stream<List<AssessmentReminder>> watchRemindersForPeriod(String periodId);

  Future<String> createAssessment({
    required String subjectId,
    required AssessmentKind kind,
    required String title,
    required DateTime dueAt,
    required bool isAllDay,
    required AssessmentPriority priority,
    String? description,
    double? score,
    double maxScore = 100,
    double weight = 1,
    int? remindOffsetMinutes,
  });

  Future<void> updateAssessment({
    required String id,
    required String subjectId,
    required AssessmentKind kind,
    required String title,
    required DateTime dueAt,
    required bool isAllDay,
    required AssessmentPriority priority,
    String? description,
    double? score,
    double maxScore = 100,
    double weight = 1,
    int? remindOffsetMinutes,
  });

  Future<void> setStatus(String id, AssessmentStatus status);

  Future<void> deleteAssessment(String id);
}
