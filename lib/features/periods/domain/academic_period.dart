/// The kind of academic term a period represents.
enum AcademicPeriodKind {
  schoolYear('school_year'),
  semester('semester'),
  trimester('trimester'),
  quarter('quarter'),
  other('other');

  const AcademicPeriodKind(this.dbValue);

  /// Value stored in SQLite.
  final String dbValue;

  static AcademicPeriodKind fromDb(String value) {
    return AcademicPeriodKind.values.firstWhere(
      (kind) => kind.dbValue == value,
      orElse: () => AcademicPeriodKind.other,
    );
  }
}

/// A school year, semester, trimester, quarter, or other academic term.
class AcademicPeriod {
  const AcademicPeriod({
    required this.id,
    required this.name,
    required this.kind,
    required this.startDate,
    required this.endDate,
    required this.isActive,
    required this.createdAt,
    required this.updatedAt,
  });

  final String id;
  final String name;
  final AcademicPeriodKind kind;

  /// Local calendar date, without time.
  final DateTime startDate;

  /// Local calendar date, without time.
  final DateTime endDate;

  final bool isActive;
  final DateTime createdAt;
  final DateTime updatedAt;
}
