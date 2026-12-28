import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../schedule/presentation/providers/schedule_providers.dart';
import '../../../subjects/presentation/providers/subject_providers.dart';
import '../../data/openai_schedule_scanner.dart';
import '../../data/schedule_image_picker.dart';
import '../../data/schedule_importer.dart';
import '../../domain/schedule_scanner.dart';

/// Vision scanner. Tests override it with a deterministic fake.
final scheduleScannerProvider = Provider<ScheduleScanner>((ref) {
  return OpenAiScheduleScanner();
});

/// Image picker used for timetable photos/screenshots. Tests override it.
final scheduleImagePickerProvider = Provider<ScheduleImagePicker>((ref) {
  return pickScheduleImage;
});

final scheduleImporterProvider = Provider<ScheduleImporter>((ref) {
  return ScheduleImporter(
    ref.watch(subjectRepositoryProvider),
    ref.watch(scheduleRepositoryProvider),
  );
});
