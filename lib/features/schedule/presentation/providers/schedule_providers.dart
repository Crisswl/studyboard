import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/database/database_provider.dart';
import '../../../periods/presentation/providers/period_providers.dart';
import '../../data/schedule_repository_impl.dart';
import '../../domain/class_block.dart';
import '../../domain/schedule_repository.dart';

final scheduleRepositoryProvider = Provider<ScheduleRepository>((ref) {
  return ScheduleRepositoryImpl(ref.watch(databaseProvider));
});

final classBlocksProvider = StreamProvider<List<ClassBlock>>((ref) {
  final active = ref.watch(activePeriodProvider).value;
  if (active == null) return Stream.value(const <ClassBlock>[]);
  return ref.watch(scheduleRepositoryProvider).watchForPeriod(active.id);
});
