import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/pdf_schedule_analyzer.dart';
import '../../data/schedule_pdf_picker.dart';

/// File picker for timetable PDFs. Tests override it.
final schedulePdfPickerProvider = Provider<SchedulePdfPicker>((ref) {
  return pickSchedulePdf;
});

/// PDF analyzer. Tests override it with a deterministic fake.
final schedulePdfAnalyzerProvider = Provider<SchedulePdfAnalyzer>((ref) {
  return const LocalSchedulePdfAnalyzer();
});
