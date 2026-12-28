import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../assessments/presentation/providers/assessment_providers.dart';
import '../../../periods/presentation/providers/period_providers.dart';
import '../../../subjects/presentation/providers/subject_providers.dart';
import '../../data/period_comparison_service.dart';
import '../../domain/period_comparison.dart';

final periodComparisonServiceProvider = Provider<PeriodComparisonService>((
  ref,
) {
  return PeriodComparisonService(
    ref.watch(periodRepositoryProvider),
    ref.watch(subjectRepositoryProvider),
    ref.watch(assessmentRepositoryProvider),
  );
});

/// Grade summaries for every period, recomputed whenever the period list
/// changes and whenever the page is reopened.
final periodComparisonProvider =
    FutureProvider.autoDispose<List<PeriodGradeSummary>>((ref) async {
      ref.watch(allPeriodsProvider);
      return ref.watch(periodComparisonServiceProvider).loadSummaries();
    });
