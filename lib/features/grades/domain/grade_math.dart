import '../../assessments/domain/assessment.dart';

/// Weighted average (0–100) of every graded assessment in [items].
double? weightedAverage(Iterable<Assessment> items) {
  var weightedSum = 0.0;
  var totalWeight = 0.0;
  for (final item in items) {
    if (!item.hasGrade) continue;
    weightedSum += (item.score! / item.maxScore) * 100 * item.weight;
    totalWeight += item.weight;
  }
  if (totalWeight <= 0) return null;
  return weightedSum / totalWeight;
}

/// Average of the subject averages, or null when no subject has grades.
double? overallAverage(Iterable<double?> subjectAverages) {
  final values = subjectAverages.whereType<double>().toList(growable: false);
  if (values.isEmpty) return null;
  return values.reduce((a, b) => a + b) / values.length;
}
