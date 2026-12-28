import 'period_break.dart';

enum BreakValidationError { emptyName, nameTooLong, invalidRange }

class BreakValidationException implements Exception {
  const BreakValidationException(this.error);

  final BreakValidationError error;

  @override
  String toString() => 'BreakValidationException($error)';
}

abstract interface class BreakRepository {
  Stream<List<PeriodBreak>> watchForPeriod(String periodId);

  Future<String> createBreak({
    required String periodId,
    required String name,
    required DateTime startDate,
    required DateTime endDate,
    String? note,
  });

  Future<void> updateBreak({
    required String id,
    required String name,
    required DateTime startDate,
    required DateTime endDate,
    String? note,
  });

  Future<void> deleteBreak(String id);
}
