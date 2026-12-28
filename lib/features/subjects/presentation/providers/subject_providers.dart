import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/database/database_provider.dart';
import '../../data/subject_repository_impl.dart';
import '../../domain/subject.dart';
import '../../domain/subject_repository.dart';
import '../../../periods/presentation/providers/period_providers.dart';

final subjectRepositoryProvider = Provider<SubjectRepository>((ref) {
  return SubjectRepositoryImpl(ref.watch(databaseProvider));
});

/// Subjects of the active term, ordered by their sort order.
final subjectsProvider = StreamProvider<List<Subject>>((ref) {
  final active = ref.watch(activePeriodProvider).value;
  if (active == null) return Stream.value(const <Subject>[]);
  return ref.watch(subjectRepositoryProvider).watchForPeriod(active.id);
});

final subjectByIdProvider = Provider<Map<String, Subject>>((ref) {
  final subjects = ref.watch(subjectsProvider).value ?? const <Subject>[];
  return {for (final subject in subjects) subject.id: subject};
});
