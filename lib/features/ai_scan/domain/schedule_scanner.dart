import 'dart:typed_data';

import 'schedule_scan.dart';

/// Sends a timetable image to an AI provider configured by the user and returns
/// the detected classes. The API key never leaves the chosen endpoint.
abstract interface class ScheduleScanner {
  Future<List<ScannedClass>> scan({
    required Uint8List imageBytes,
    required String mimeType,
    required String endpoint,
    required String model,
    required String apiKey,
  });
}
