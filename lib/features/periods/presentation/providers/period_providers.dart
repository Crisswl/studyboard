import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/database/database_provider.dart';
import '../../data/period_repository_impl.dart';
import '../../domain/academic_period.dart';
import '../../domain/period_repository.dart';

final periodRepositoryProvider = Provider<PeriodRepository>((ref) {
  final database = ref.watch(databaseProvider);
  return PeriodRepositoryImpl(database.periodDao);
});

final allPeriodsProvider = StreamProvider<List<AcademicPeriod>>((ref) {
  return ref.watch(periodRepositoryProvider).watchAll();
});

final activePeriodProvider = StreamProvider<AcademicPeriod?>((ref) {
  return ref.watch(periodRepositoryProvider).watchActive();
});
