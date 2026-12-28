/// Thrown when a period cannot be deleted because it still has live subjects.
class PeriodHasSubjectsException implements Exception {
  const PeriodHasSubjectsException();

  @override
  String toString() => 'PeriodHasSubjectsException';
}

/// Thrown when an operation targets a period that does not exist or was
/// already deleted.
class PeriodNotFoundException implements Exception {
  const PeriodNotFoundException();

  @override
  String toString() => 'PeriodNotFoundException';
}

/// Thrown when a subject cannot be deleted because it still has classes,
/// assessments, attendance marks, focus sessions, or reminders.
class SubjectInUseException implements Exception {
  const SubjectInUseException();

  @override
  String toString() => 'SubjectInUseException';
}

class SubjectNotFoundException implements Exception {
  const SubjectNotFoundException();

  @override
  String toString() => 'SubjectNotFoundException';
}

class ClassBlockNotFoundException implements Exception {
  const ClassBlockNotFoundException();

  @override
  String toString() => 'ClassBlockNotFoundException';
}

class AssessmentNotFoundException implements Exception {
  const AssessmentNotFoundException();

  @override
  String toString() => 'AssessmentNotFoundException';
}

class BreakNotFoundException implements Exception {
  const BreakNotFoundException();

  @override
  String toString() => 'BreakNotFoundException';
}

class NoteNotFoundException implements Exception {
  const NoteNotFoundException();

  @override
  String toString() => 'NoteNotFoundException';
}

class AttachmentNotFoundException implements Exception {
  const AttachmentNotFoundException();

  @override
  String toString() => 'AttachmentNotFoundException';
}

/// Thrown when an operation targets a study group that does not exist or was
/// already deleted.
class StudyGroupNotFoundException implements Exception {
  const StudyGroupNotFoundException();

  @override
  String toString() => 'StudyGroupNotFoundException';
}

/// Thrown when an operation targets a group member that does not exist or was
/// already deleted.
class StudyGroupMemberNotFoundException implements Exception {
  const StudyGroupMemberNotFoundException();

  @override
  String toString() => 'StudyGroupMemberNotFoundException';
}
