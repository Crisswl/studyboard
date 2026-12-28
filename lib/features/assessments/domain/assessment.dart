enum AssessmentKind {
  task('task'),
  exam('exam'),
  other('other');

  const AssessmentKind(this.dbValue);

  final String dbValue;

  static AssessmentKind fromDb(String value) {
    return AssessmentKind.values.firstWhere(
      (kind) => kind.dbValue == value,
      orElse: () => AssessmentKind.other,
    );
  }
}

enum AssessmentStatus {
  pending('pending'),
  done('done'),
  cancelled('cancelled');

  const AssessmentStatus(this.dbValue);

  final String dbValue;

  static AssessmentStatus fromDb(String value) {
    return AssessmentStatus.values.firstWhere(
      (status) => status.dbValue == value,
      orElse: () => AssessmentStatus.pending,
    );
  }
}

enum AssessmentPriority {
  none(0),
  low(1),
  medium(2),
  high(3);

  const AssessmentPriority(this.dbValue);

  final int dbValue;

  static AssessmentPriority fromDb(int value) {
    return AssessmentPriority.values.firstWhere(
      (priority) => priority.dbValue == value,
      orElse: () => AssessmentPriority.none,
    );
  }
}

/// A task, exam, or other deadline-bearing item.
class Assessment {
  const Assessment({
    required this.id,
    required this.subjectId,
    required this.kind,
    required this.title,
    required this.dueAt,
    required this.isAllDay,
    required this.status,
    required this.priority,
    required this.maxScore,
    required this.weight,
    required this.createdAt,
    required this.updatedAt,
    this.description,
    this.score,
    this.completedAt,
  });

  final String id;
  final String subjectId;
  final AssessmentKind kind;
  final String title;
  final String? description;

  /// UTC instant. All-day items use UTC midnight of their calendar date.
  final DateTime dueAt;
  final bool isAllDay;
  final AssessmentStatus status;
  final AssessmentPriority priority;
  final double? score;
  final double maxScore;
  final double weight;
  final DateTime? completedAt;
  final DateTime createdAt;
  final DateTime updatedAt;

  bool get isPending => status == AssessmentStatus.pending;
  bool get isDone => status == AssessmentStatus.done;
  bool get hasGrade => score != null && maxScore > 0;
  bool get isTimed => !isAllDay;

  /// Local instant used to order and display the item.
  DateTime get displayMoment {
    if (isAllDay) {
      return DateTime.utc(dueAt.year, dueAt.month, dueAt.day, 23, 59, 59);
    }
    return dueAt.toLocal();
  }

  /// Local calendar date of the deadline.
  DateTime get localDate {
    final moment = isAllDay ? dueAt : dueAt.toLocal();
    return DateTime(moment.year, moment.month, moment.day);
  }

  /// Percentage over [maxScore], or null when there is no grade.
  double? get percentage => hasGrade ? (score! / maxScore) * 100 : null;
}

/// A reminder attached to an assessment.
class AssessmentReminder {
  const AssessmentReminder({
    required this.id,
    required this.assessmentId,
    required this.title,
    required this.remindAt,
    required this.offsetMinutes,
    required this.status,
  });

  final String id;
  final String assessmentId;
  final String title;
  final DateTime remindAt;
  final int? offsetMinutes;
  final String status;

  bool get isDismissed => status == 'dismissed';
}
