import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/database/database_provider.dart';
import '../../../periods/presentation/providers/period_providers.dart';
import '../../data/break_repository_impl.dart';
import '../../domain/break_repository.dart';
import '../../domain/period_break.dart';

final breakRepositoryProvider = Provider<BreakRepository>((ref) {
  return BreakRepositoryImpl(ref.watch(databaseProvider));
});

final breaksProvider = StreamProvider<List<PeriodBreak>>((ref) {
  final active = ref.watch(activePeriodProvider).value;
  if (active == null) return Stream.value(const <PeriodBreak>[]);
  return ref.watch(breakRepositoryProvider).watchForPeriod(active.id);
});
