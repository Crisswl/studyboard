import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/database/database_provider.dart';
import '../../../periods/presentation/providers/period_providers.dart';
import '../../data/study_group_repository_impl.dart';
import '../../domain/study_group.dart';
import '../../domain/study_group_repository.dart';

final studyGroupRepositoryProvider = Provider<StudyGroupRepository>((ref) {
  return StudyGroupRepositoryImpl(ref.watch(databaseProvider));
});

final studyGroupsProvider = StreamProvider<List<StudyGroup>>((ref) {
  final active = ref.watch(activePeriodProvider).value;
  if (active == null) return Stream.value(const <StudyGroup>[]);
  return ref.watch(studyGroupRepositoryProvider).watchForPeriod(active.id);
});
