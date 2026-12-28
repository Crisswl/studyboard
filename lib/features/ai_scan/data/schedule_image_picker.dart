import 'dart:typed_data';

import 'package:file_selector/file_selector.dart';

/// A timetable image chosen by the user.
class PickedScheduleImage {
  const PickedScheduleImage({
    required this.fileName,
    required this.mimeType,
    required this.bytes,
  });

  final String fileName;
  final String mimeType;
  final Uint8List bytes;
}

typedef ScheduleImagePicker = Future<PickedScheduleImage?> Function();

/// Maximum image size accepted by the scanner (12 MiB).
const int maxScheduleImageBytes = 12 * 1024 * 1024;

Future<PickedScheduleImage?> pickScheduleImage() async {
  const typeGroup = XTypeGroup(
    label: 'Images',
    extensions: ['png', 'jpg', 'jpeg', 'webp', 'gif', 'bmp', 'heic'],
  );
  final file = await openFile(acceptedTypeGroups: [typeGroup]);
  if (file == null) return null;
  final bytes = await file.readAsBytes();
  return PickedScheduleImage(
    fileName: file.name,
    mimeType: _mimeTypeFor(file.name, file.mimeType),
    bytes: bytes,
  );
}

String _mimeTypeFor(String fileName, String? reported) {
  final trimmed = reported?.trim();
  if (trimmed != null && trimmed.isNotEmpty) return trimmed;
  final lower = fileName.toLowerCase();
  if (lower.endsWith('.png')) return 'image/png';
  if (lower.endsWith('.webp')) return 'image/webp';
  if (lower.endsWith('.gif')) return 'image/gif';
  if (lower.endsWith('.bmp')) return 'image/bmp';
  if (lower.endsWith('.heic')) return 'image/heic';
  return 'image/jpeg';
}
