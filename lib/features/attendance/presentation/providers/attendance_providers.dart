import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/database/database_provider.dart';
import '../../../periods/presentation/providers/period_providers.dart';
import '../../data/attendance_repository_impl.dart';
import '../../domain/attendance_record.dart';
import '../../domain/attendance_repository.dart';

final attendanceRepositoryProvider = Provider<AttendanceRepository>((ref) {
  return AttendanceRepositoryImpl(ref.watch(databaseProvider));
});

final attendanceProvider = StreamProvider<List<AttendanceRecord>>((ref) {
  final active = ref.watch(activePeriodProvider).value;
  if (active == null) return Stream.value(const <AttendanceRecord>[]);
  return ref.watch(attendanceRepositoryProvider).watchForPeriod(active.id);
});
