import '../../assessments/domain/assessment.dart';
import '../../grades/domain/grade_math.dart';
import '../../periods/domain/academic_period.dart';
import '../../subjects/domain/subject.dart';

/// Weighted grade summary for one subject inside a period.
class SubjectGradeSummary {
  const SubjectGradeSummary({
    required this.subjectId,
    required this.name,
    required this.color,
    required this.average,
    required this.gradedCount,
  });

  final String subjectId;
  final String name;

  /// Opaque ARGB color (`0xAARRGGBB`).
  final int color;
  final double? average;
  final int gradedCount;

  bool get hasGrades => average != null;
}

/// Overall and per-subject averages for a single academic period.
class PeriodGradeSummary {
  const PeriodGradeSummary({
    required this.period,
    required this.overallAverage,
    required this.gradedCount,
    required this.subjects,
  });

  final AcademicPeriod period;
  final double? overallAverage;
  final int gradedCount;
  final List<SubjectGradeSummary> subjects;

  bool get hasGrades => overallAverage != null;
}

/// Computes the weighted averages of [subjects] and [assessments] for
/// [period], using the same formulas as the Grades screen.
PeriodGradeSummary summarizePeriod({
  required AcademicPeriod period,
  required List<Subject> subjects,
  required List<Assessment> assessments,
}) {
  final rows = <SubjectGradeSummary>[];
  var gradedCount = 0;
  for (final subject in subjects) {
    final items = assessments
        .where((item) => item.subjectId == subject.id)
        .toList(growable: false);
    final graded = items.where((item) => item.hasGrade).length;
    gradedCount += graded;
    rows.add(
      SubjectGradeSummary(
        subjectId: subject.id,
        name: subject.name,
        color: subject.color,
        average: weightedAverage(items),
        gradedCount: graded,
      ),
    );
  }
  return PeriodGradeSummary(
    period: period,
    overallAverage: overallAverage(rows.map((row) => row.average)),
    gradedCount: gradedCount,
    subjects: List.unmodifiable(rows),
  );
}

/// A subject row in the cross-period comparison table.
class SubjectComparisonRow {
  const SubjectComparisonRow({
    required this.normalizedName,
    required this.displayName,
    required this.color,
    required this.averageByPeriodId,
  });

  final String normalizedName;
  final String displayName;

  /// Color of the first occurrence of the subject.
  final int color;

  /// Period id to weighted average (or `null` when that period has no grade
  /// for this subject yet).
  final Map<String, double?> averageByPeriodId;
}

/// Matches subjects across periods by trimmed, case-insensitive name and
/// returns rows that have at least one grade in any period.
List<SubjectComparisonRow> buildSubjectComparison(
  List<PeriodGradeSummary> summaries,
) {
  final builders = <String, _ComparisonBuilder>{};
  for (final summary in summaries) {
    for (final subject in summary.subjects) {
      final key = subject.name.trim().toLowerCase();
      if (key.isEmpty) continue;
      final builder = builders.putIfAbsent(
        key,
        () => _ComparisonBuilder(key, subject.name.trim(), subject.color),
      );
      builder.averages[summary.period.id] = subject.average;
    }
  }
  final rows =
      builders.values
          .where(
            (builder) =>
                builder.averages.values.any((average) => average != null),
          )
          .map(
            (builder) => SubjectComparisonRow(
              normalizedName: builder.key,
              displayName: builder.displayName,
              color: builder.color,
              averageByPeriodId: Map.unmodifiable(builder.averages),
            ),
          )
          .toList(growable: false)
        ..sort(
          (a, b) => a.displayName.toLowerCase().compareTo(
            b.displayName.toLowerCase(),
          ),
        );
  return rows;
}

class _ComparisonBuilder {
  _ComparisonBuilder(this.key, this.displayName, this.color);

  final String key;
  final String displayName;
  final int color;
  final Map<String, double?> averages = {};
}
