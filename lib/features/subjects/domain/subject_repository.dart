import 'subject.dart';

enum SubjectValidationError { emptyName, nameTooLong, duplicateName }

class SubjectValidationException implements Exception {
  const SubjectValidationException(this.error);

  final SubjectValidationError error;

  @override
  String toString() => 'SubjectValidationException($error)';
}

abstract interface class SubjectRepository {
  Stream<List<Subject>> watchForPeriod(String periodId);

  Future<List<Subject>> getForPeriod(String periodId);

  Future<String> createSubject({
    required String periodId,
    required String name,
    required int color,
    String? teacherName,
  });

  Future<void> updateSubject({
    required String id,
    required String name,
    required int color,
    String? teacherName,
  });

  Future<void> deleteSubject(String id);
}
