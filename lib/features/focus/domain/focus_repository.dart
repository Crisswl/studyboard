import 'focus_session.dart';

abstract interface class FocusRepository {
  Stream<List<FocusSession>> watchAll();

  Future<void> recordSession({
    required DateTime startedAt,
    required DateTime endedAt,
    required int durationSeconds,
    String? subjectId,
  });
}
