import 'class_block.dart';

enum ClassBlockValidationError { invalidTime, overlap, subjectMissing }

class ClassBlockValidationException implements Exception {
  const ClassBlockValidationException(
    this.error, {
    this.conflictingWeekdays = const [],
  });

  final ClassBlockValidationError error;

  /// Weekdays that already have an overlapping class, when [error] is
  /// [ClassBlockValidationError.overlap].
  final List<int> conflictingWeekdays;

  @override
  String toString() => 'ClassBlockValidationException($error)';
}

abstract interface class ScheduleRepository {
  Stream<List<ClassBlock>> watchForPeriod(String periodId);

  Future<List<ClassBlock>> getForPeriod(String periodId);

  Future<String> createBlock({
    required String subjectId,
    required int weekday,
    required int startMinute,
    required int endMinute,
    String? room,
  });

  /// Creates one block per weekday in a single transaction. If any selected
  /// day overlaps an existing class, no block is created.
  Future<List<String>> createBlocks({
    required String subjectId,
    required List<int> weekdays,
    required int startMinute,
    required int endMinute,
    String? room,
  });

  Future<void> updateBlock({
    required String id,
    required String subjectId,
    required int weekday,
    required int startMinute,
    required int endMinute,
    String? room,
  });

  Future<void> deleteBlock(String id);
}
