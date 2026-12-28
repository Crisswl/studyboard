import '../../assessments/domain/assessment_repository.dart';
import '../../periods/domain/period_repository.dart';
import '../../subjects/domain/subject_repository.dart';
import '../domain/period_comparison.dart';

/// Loads subjects and assessments for every period and returns their grade
/// summaries ordered chronologically (oldest start date first).
class PeriodComparisonService {
  PeriodComparisonService(this._periods, this._subjects, this._assessments);

  final PeriodRepository _periods;
  final SubjectRepository _subjects;
  final AssessmentRepository _assessments;

  Future<List<PeriodGradeSummary>> loadSummaries() async {
    final periods = [...await _periods.getAll()];
    periods.sort((a, b) {
      final byStart = a.startDate.compareTo(b.startDate);
      if (byStart != 0) return byStart;
      final byCreated = a.createdAt.compareTo(b.createdAt);
      if (byCreated != 0) return byCreated;
      return a.id.compareTo(b.id);
    });
    final summaries = <PeriodGradeSummary>[];
    for (final period in periods) {
      final subjects = await _subjects.getForPeriod(period.id);
      final assessments = await _assessments.getForPeriod(period.id);
      summaries.add(
        summarizePeriod(
          period: period,
          subjects: subjects,
          assessments: assessments,
        ),
      );
    }
    return List.unmodifiable(summaries);
  }

  /// Best period by overall average, or `null` when no period has grades.
  static PeriodGradeSummary? bestSummary(List<PeriodGradeSummary> summaries) {
    PeriodGradeSummary? best;
    for (final summary in summaries) {
      final average = summary.overallAverage;
      if (average == null) continue;
      if (best == null || average > best.overallAverage!) best = summary;
    }
    return best;
  }
}
