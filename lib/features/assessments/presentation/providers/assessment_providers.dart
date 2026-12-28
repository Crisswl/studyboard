import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/database/database_provider.dart';
import '../../../periods/presentation/providers/period_providers.dart';
import '../../data/assessment_repository_impl.dart';
import '../../domain/assessment.dart';
import '../../domain/assessment_repository.dart';

final assessmentRepositoryProvider = Provider<AssessmentRepository>((ref) {
  return AssessmentRepositoryImpl(ref.watch(databaseProvider));
});

/// All assessments of the active term, ordered by due date.
final assessmentsProvider = StreamProvider<List<Assessment>>((ref) {
  final active = ref.watch(activePeriodProvider).value;
  if (active == null) return Stream.value(const <Assessment>[]);
  return ref.watch(assessmentRepositoryProvider).watchForPeriod(active.id);
});

final remindersProvider = StreamProvider<List<AssessmentReminder>>((ref) {
  final active = ref.watch(activePeriodProvider).value;
  if (active == null) return Stream.value(const <AssessmentReminder>[]);
  return ref
      .watch(assessmentRepositoryProvider)
      .watchRemindersForPeriod(active.id);
});
