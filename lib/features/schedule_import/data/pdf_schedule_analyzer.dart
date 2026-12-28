import 'package:flutter/foundation.dart';

import '../domain/pdf_schedule_parser.dart';
import 'pdf_schedule_extractor.dart';

/// Turns the bytes of a timetable PDF into parsed classes. Tests override it
/// with a deterministic fake.
abstract interface class SchedulePdfAnalyzer {
  Future<ParsedSchedule> analyze(Uint8List bytes);
}

/// Local analyzer: extracts the PDF text and runs the heuristic parser on the
/// device. Yields once so the UI can paint its progress indicator first.
class LocalSchedulePdfAnalyzer implements SchedulePdfAnalyzer {
  const LocalSchedulePdfAnalyzer();

  @override
  Future<ParsedSchedule> analyze(Uint8List bytes) async {
    // `compute` moves the parse to a background isolate on native platforms
    // (the UI keeps animating while a long faculty PDF is read) and runs it
    // in-place on the web, where isolates are unavailable.
    return compute(extractScheduleFromPdf, bytes);
  }
}
