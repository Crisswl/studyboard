import 'academic_period.dart';

/// Validation failures that the presentation layer maps to localized copy.
enum PeriodValidationError {
  emptyName,
  nameTooLong,
  duplicateName,
  invalidDateRange,
}

class PeriodValidationException implements Exception {
  const PeriodValidationException(this.error);

  final PeriodValidationError error;

  @override
  String toString() => 'PeriodValidationException($error)';
}

abstract interface class PeriodRepository {
  Stream<List<AcademicPeriod>> watchAll();

  Stream<AcademicPeriod?> watchActive();

  Future<AcademicPeriod?> getById(String id);

  Future<List<AcademicPeriod>> getAll();

  /// Creates a period and returns its id.
  ///
  /// The new period becomes active when [activate] is true or when there is
  /// no other active period.
  Future<String> createPeriod({
    required String name,
    required AcademicPeriodKind kind,
    required DateTime startDate,
    required DateTime endDate,
    required bool activate,
  });

  Future<void> updatePeriod({
    required String id,
    required String name,
    required AcademicPeriodKind kind,
    required DateTime startDate,
    required DateTime endDate,
  });

  Future<void> setActive(String id);

  Future<void> deletePeriod(String id);
}
