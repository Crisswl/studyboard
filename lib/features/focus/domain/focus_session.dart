/// A completed focus-timer session.
class FocusSession {
  const FocusSession({
    required this.id,
    required this.startedAt,
    required this.endedAt,
    required this.durationSeconds,
    this.subjectId,
  });

  final String id;
  final String? subjectId;
  final DateTime startedAt;
  final DateTime endedAt;
  final int durationSeconds;

  int get durationMinutes => (durationSeconds / 60).round();
}
